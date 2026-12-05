import env from '#start/env'
import logger from '@adonisjs/core/services/logger'
import type {
  ExternalMovieDetails,
  ExternalMoviePreview,
} from '#core/domain/entities/movie_entity'
import type {
  DiscoveryPreviewItem,
  MovieCatalogProviderPort,
} from '#core/application/ports/services/movie_catalog_provider_port'
import {
  mapTmdbDetail,
  mapTmdbPreviewList,
  type TmdbDetailPayload,
  type TmdbListPayload,
} from '#infrastructure/external/tmdb/tmdb_mapper'

export class TmdbCatalogAdapter implements MovieCatalogProviderPort {
  private readonly baseUrl = 'https://api.themoviedb.org/3'

  isConfigured(): boolean {
    const key = env.get('TMDB_API_KEY')
    return Boolean(key && key.trim().length > 0 && key !== 'your_tmdb_api_key_here')
  }

  async getPopularMovies(): Promise<ExternalMoviePreview[]> {
    const data = await this.get<TmdbListPayload>('/movie/now_playing', { region: 'MX', page: '1' })
    const list = mapTmdbPreviewList(data)
    if (list.length > 0) return list
    return mapTmdbPreviewList(await this.get<TmdbListPayload>('/trending/movie/week', { page: '1' }))
  }

  async getUpcomingMovies(): Promise<ExternalMoviePreview[]> {
    const list = mapTmdbPreviewList(
      await this.get<TmdbListPayload>('/movie/upcoming', { region: 'MX', page: '1' })
    )
    const today = new Date().toISOString().slice(0, 10)
    const future = list.filter((m) => m.releaseDate > today)
    return future.length > 0 ? future : list
  }

  async getDiscoveryPool(): Promise<DiscoveryPreviewItem[]> {
    if (!this.isConfigured()) return []
    const today = new Date().toISOString().slice(0, 10)

    const [np1, np2, up1, up2, pop1, pop2] = await Promise.all([
      this.get<TmdbListPayload>('/movie/now_playing', { region: 'MX', page: '1' }),
      this.get<TmdbListPayload>('/movie/now_playing', { region: 'MX', page: '2' }),
      this.get<TmdbListPayload>('/movie/upcoming', { region: 'MX', page: '1' }),
      this.get<TmdbListPayload>('/movie/upcoming', { region: 'MX', page: '2' }),
      this.get<TmdbListPayload>('/movie/popular', { region: 'MX', page: '1' }),
      this.get<TmdbListPayload>('/movie/popular', { region: 'MX', page: '2' }),
    ])

    const tagged: DiscoveryPreviewItem[] = [
      ...mapTmdbPreviewList(np1).map((m) => ({ ...m, suggestedStatus: 'now_playing' as const })),
      ...mapTmdbPreviewList(np2).map((m) => ({ ...m, suggestedStatus: 'now_playing' as const })),
      ...mapTmdbPreviewList(up1).map((m) => ({ ...m, suggestedStatus: 'upcoming' as const })),
      ...mapTmdbPreviewList(up2).map((m) => ({ ...m, suggestedStatus: 'upcoming' as const })),
      ...mapTmdbPreviewList(pop1).map((m) => ({
        ...m,
        suggestedStatus: (m.releaseDate > today ? 'upcoming' : 'now_playing') as 'upcoming' | 'now_playing',
      })),
      ...mapTmdbPreviewList(pop2).map((m) => ({
        ...m,
        suggestedStatus: (m.releaseDate > today ? 'upcoming' : 'now_playing') as 'upcoming' | 'now_playing',
      })),
    ]

    const seen = new Set<number>()
    return tagged.filter((m) => {
      if (!m.posterUrl || !m.backdropUrl) return false
      if (seen.has(m.tmdbId)) return false
      seen.add(m.tmdbId)
      return true
    })
  }

  async searchMovies(query: string): Promise<ExternalMoviePreview[]> {
    const data = await this.get<TmdbListPayload>('/search/movie', {
      query: query.trim(),
      include_adult: 'false',
      page: '1',
    })
    return mapTmdbPreviewList(data)
  }

  async getMovieFullDetails(tmdbId: number): Promise<ExternalMovieDetails | null> {
    const detail = await this.get<TmdbDetailPayload>(`/movie/${tmdbId}`, {
      append_to_response: 'videos,release_dates',
      include_video_language: 'es-MX,es,en',
    })
    return detail ? mapTmdbDetail(detail) : null
  }

  private async get<T>(path: string, params: Record<string, string>): Promise<T | null> {
    if (!this.isConfigured()) return null
    const url = new URL(`${this.baseUrl}${path}`)
    url.searchParams.set('api_key', env.get('TMDB_API_KEY')!)
    url.searchParams.set('language', 'es-MX')
    for (const [k, v] of Object.entries(params)) url.searchParams.set(k, v)

    try {
      const res = await fetch(url.toString(), {
        headers: { Accept: 'application/json' },
        signal: AbortSignal.timeout(10000),
      })
      return res.ok ? ((await res.json()) as T) : null
    } catch (error) {
      logger.warn({ err: error }, `[TmdbCatalogAdapter] Error consultando ${path}`)
      return null
    }
  }
}
