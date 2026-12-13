import app from '@adonisjs/core/services/app'
import { DateTime } from 'luxon'
import logger from '@adonisjs/core/services/logger'
import type { MovieEntity } from '#core/domain/entities/movie_entity'
import type { UserRepositoryPort } from '#core/application/ports/repositories/user_repository_port'
import type { MovieRepositoryPort } from '#core/application/ports/repositories/movie_repository_port'
import type { MovieCatalogProviderPort } from '#core/application/ports/services/movie_catalog_provider_port'
import type { PasswordHasherPort } from '#core/application/ports/services/password_hasher_port'
import type { OperationsSeeder } from '#infrastructure/bootstrap/operations_seeder'

export interface CatalogSyncResult {
  added: number
  totalMovies: number
  showtimesCreated: number
}

export class AutoBootstrapService {
  private static running = false
  private static replenishInFlight: Promise<number> | null = null
  private static lastCheckedDate: string | null = null
  private static lastCheckedAtMs = 0
  private schedulerTimer: ReturnType<typeof setInterval> | null = null

  constructor(
    private readonly users: UserRepositoryPort,
    private readonly movies: MovieRepositoryPort,
    private readonly catalog: MovieCatalogProviderPort,
    private readonly hasher: PasswordHasherPort,
    private readonly operationsSeeder: OperationsSeeder
  ) {}

  async run(): Promise<void> {
    if (AutoBootstrapService.running) return
    AutoBootstrapService.running = true

    try {
      const userCount = await this.users.countAll()
      const movieCount = await this.movies.countAll()

      const demoUserId = await this.ensureDemoUsers(userCount)
      let seededMovies: MovieEntity[] = []

      if (movieCount < 25) {
        logger.info(`[Auto-Bootstrap] Sincronizando catálogo incremental (actual: ${movieCount})...`)
        await this.syncExpandedCatalog(28)
      }
      seededMovies = (await this.movies.findMany({ limit: 50 })).data

      await this.operationsSeeder.seedIfEmpty(seededMovies, demoUserId)
      await this.operationsSeeder.ensureDefaultEvents()
      await this.ensureShowtimeWindow(true)
    } catch (error) {
      logger.error({ err: error }, '[Auto-Bootstrap] Error durante la inicialización')
    } finally {
      AutoBootstrapService.running = false
    }
  }

  async ensureShowtimeWindow(force = false): Promise<number> {
    const todayKey = DateTime.now().toISODate()!
    const elapsedMs = Date.now() - AutoBootstrapService.lastCheckedAtMs
    const isFresh =
      !force &&
      AutoBootstrapService.lastCheckedDate === todayKey &&
      elapsedMs < 15 * 60_000
    if (isFresh) return 0

    if (AutoBootstrapService.replenishInFlight) {
      return AutoBootstrapService.replenishInFlight
    }

    AutoBootstrapService.replenishInFlight = (async () => {
      try {
        const added = await this.operationsSeeder.ensureShowtimesForActiveMovies(5)
        AutoBootstrapService.lastCheckedDate = todayKey
        AutoBootstrapService.lastCheckedAtMs = Date.now()
        if (added > 0) {
          logger.info(`[Auto-Bootstrap] Ventana deslizante (5 días): +${added} funciones generadas`)
        }
        return added
      } finally {
        AutoBootstrapService.replenishInFlight = null
      }
    })()

    return AutoBootstrapService.replenishInFlight
  }

  startShowtimeScheduler(): void {
    if (this.schedulerTimer) return
    this.schedulerTimer = setInterval(() => {
      this.ensureShowtimeWindow(false).catch((err) =>
        logger.error({ err }, '[ShowtimeScheduler] Error al reponer funciones')
      )
    }, 60 * 60 * 1000)
    this.schedulerTimer.unref()
  }

  stopShowtimeScheduler(): void {
    if (!this.schedulerTimer) return
    clearInterval(this.schedulerTimer)
    this.schedulerTimer = null
  }

  async syncExpandedCatalog(targetTotal = 28): Promise<CatalogSyncResult> {
    const existingKeys = await this.movies.findExistingKeys()
    const currentTotal = await this.movies.countAll()
    if (currentTotal >= targetTotal) {
      const showtimesCreated = await this.operationsSeeder.ensureShowtimesForActiveMovies()
      return { added: 0, totalMovies: currentTotal, showtimesCreated }
    }

    const pool = await this.catalog.getDiscoveryPool()
    const needed = Math.max(0, targetTotal - currentTotal)
    let added = 0
    let upcomingIdx = 0

    for (const candidate of pool) {
      if (added >= needed) break
      const normalizedTitle = candidate.title.trim().toLowerCase()
      if (existingKeys.tmdbIds.has(candidate.tmdbId) || existingKeys.titles.has(normalizedTitle)) {
        continue
      }
      const details = await this.catalog.getMovieFullDetails(candidate.tmdbId)
      if (!details || !details.posterUrl || !details.backdropUrl) continue

      const status = candidate.suggestedStatus
      let releaseDate = details.releaseDate
      let releaseYear = details.releaseYear
      if (status === 'upcoming') {
        const parsed = DateTime.fromISO(details.releaseDate)
        const safe = parsed.isValid && parsed > DateTime.now()
          ? parsed
          : DateTime.now().plus({ days: 5 + upcomingIdx * 4 })
        releaseDate = safe.toISODate()!
        releaseYear = safe.year
        upcomingIdx++
      }

      await this.movies.create({
        ...details,
        releaseDate,
        releaseYear,
        status,
        isFeatured: status === 'now_playing' && added < 3,
      })
      existingKeys.tmdbIds.add(candidate.tmdbId)
      existingKeys.titles.add(normalizedTitle)
      added++
    }

    const totalMovies = await this.movies.countAll()
    const showtimesCreated = await this.operationsSeeder.ensureShowtimesForActiveMovies()
    logger.info(`[CatalogSync] Agregadas: ${added}, Total en BD: ${totalMovies}, Funciones nuevas: ${showtimesCreated}`)
    return { added, totalMovies, showtimesCreated }
  }

  private async ensureDemoUsers(existingCount: number): Promise<number | null> {
    // Tienen contraseña pública: nunca se crean en producción.
    if (app.inProduction) return null
    const existingDemo = await this.users.findByEmailWithPassword('usuario@moviesapp.com')
    const existingAdmin = await this.users.findByEmailWithPassword('admin@moviesapp.com')
    if (existingDemo && existingAdmin) return existingDemo.id

    const passwordHash = await this.hasher.hash('Movies2026!')
    if (!existingAdmin) {
      await this.users.create({
        fullName: 'Administrador CineHUB',
        email: 'admin@moviesapp.com',
        passwordHash,
        role: 'admin',
        phone: '618-100-0001',
      })
    }
    const demoUser =
      existingDemo ??
      (await this.users.create({
        fullName: 'Usuario CineHUB',
        email: 'usuario@moviesapp.com',
        passwordHash,
        role: 'user',
        phone: '618-100-0002',
      }))

    if (existingCount === 0) {
      logger.info('[Auto-Bootstrap] Cuentas creadas: admin@moviesapp.com (admin), usuario@moviesapp.com (user)')
    }
    return demoUser.id
  }
}
