import { DateTime } from 'luxon'
import db from '@adonisjs/lucid/services/db'
import Reservation from '#models/reservation'
import Showtime from '#models/showtime'
import Movie from '#models/movie'
import Genre from '#models/genre'
import type {
  GenreEntity,
  MovieDetailEntity,
  MovieEntity,
  MovieFilterCriteria,
} from '#core/domain/entities/movie_entity'
import type { AdminStatsEntity } from '#core/domain/entities/booking_entity'
import type {
  MovieRepositoryPort,
  PaginatedMoviesResult,
  SaveMovieInput,
  UpdateMovieInput,
} from '#core/application/ports/repositories/movie_repository_port'
import { toGenreEntity, toMovieEntity } from '#infrastructure/database/lucid/repositories/lucid_mappers'
import {
  fetchAdminStatsFromDb,
  fetchMovieDetailFromDb,
  resolveAndSyncGenres,
} from '#infrastructure/database/lucid/repositories/lucid_movie_helpers'

export class LucidMovieRepository implements MovieRepositoryPort {
  async listGenres(): Promise<GenreEntity[]> {
    const genres = await Genre.query().orderBy('name', 'asc')
    return genres.map(toGenreEntity)
  }

  async findMany(criteria: MovieFilterCriteria): Promise<PaginatedMoviesResult> {
    const page = Math.max(1, criteria.page || 1)
    const limit = Math.min(100, Math.max(1, criteria.limit || 40))
    const query = Movie.query().preload('genres')

    if (criteria.search) query.where('title', 'like', `%${criteria.search}%`)
    if (criteria.year) query.where('releaseYear', criteria.year)
    if (criteria.genreId) query.whereHas('genres', (g) => g.where('genres.id', criteria.genreId!))
    if (criteria.status) query.where('status', criteria.status)
    else query.whereNot('status', 'archived')
    if (criteria.featured) query.where('isFeatured', true)

    if (criteria.sort === 'rating' || criteria.sort === 'popularity') {
      query.orderBy('tmdbRating', 'desc').orderBy('releaseDate', 'desc')
    } else if (criteria.status === 'upcoming') {
      query.orderBy('releaseDate', 'asc')
    } else {
      query.orderBy('isFeatured', 'desc').orderBy('releaseDate', 'desc')
    }

    const paginator = await query.paginate(page, limit)
    return {
      data: paginator.all().map(toMovieEntity),
      meta: {
        total: paginator.total,
        perPage: paginator.perPage,
        currentPage: paginator.currentPage,
        lastPage: paginator.lastPage,
      },
    }
  }

  async findUpcoming(): Promise<MovieEntity[]> {
    const rows = await Movie.query().where('status', 'upcoming').preload('genres').orderBy('releaseDate', 'asc')
    return rows.map(toMovieEntity)
  }

  async findById(movieId: number, userId?: number | null): Promise<MovieDetailEntity | null> {
    return fetchMovieDetailFromDb(movieId, userId)
  }

  async findByTmdbId(tmdbId: number): Promise<MovieEntity | null> {
    const movie = await Movie.query().where('tmdbId', tmdbId).preload('genres').first()
    return movie ? toMovieEntity(movie) : null
  }

  async findExistingKeys(): Promise<{ tmdbIds: Set<number>; titles: Set<string> }> {
    const rows = await Movie.query().select('tmdbId', 'title')
    const tmdbIds = new Set<number>()
    const titles = new Set<string>()
    for (const row of rows) {
      if (row.tmdbId) tmdbIds.add(row.tmdbId)
      titles.add(row.title.trim().toLowerCase())
    }
    return { tmdbIds, titles }
  }

  async create(input: SaveMovieInput): Promise<MovieEntity> {
    const parsedDate = DateTime.fromISO(input.releaseDate)
    return db.transaction(async (trx) => {
      const movie = await Movie.create(
        {
      tmdbId: input.tmdbId ?? null,
      title: input.title,
      synopsis: input.synopsis,
      posterUrl: input.posterUrl ?? null,
      backdropUrl: input.backdropUrl ?? null,
      classification: input.classification,
      durationMinutes: input.durationMinutes,
      releaseDate: parsedDate.isValid ? parsedDate : DateTime.now(),
      releaseYear: input.releaseYear,
      trailerUrl: input.trailerUrl ?? null,
      tmdbRating: input.tmdbRating,
      status: input.status,
      isFeatured: input.isFeatured,
        },
        { client: trx }
      )
      await resolveAndSyncGenres(movie, input.genres, input.genreIds)
      await movie.load('genres')
      return toMovieEntity(movie)
    })
  }

  async update(movieId: number, input: UpdateMovieInput): Promise<MovieEntity | null> {
    const movie = await Movie.find(movieId)
    if (!movie) return null
    const { genreIds, releaseDate, ...scalarFields } = input
    movie.merge(scalarFields)
    if (releaseDate !== undefined) {
      const parsed = DateTime.fromISO(releaseDate)
      if (parsed.isValid) {
        movie.releaseDate = parsed
        movie.releaseYear = input.releaseYear ?? parsed.year
      }
    }
    await db.transaction(async (trx) => {
      await movie.useTransaction(trx).save()
      if (genreIds !== undefined) await movie.related('genres').sync(genreIds)
    })
    await movie.load('genres')
    return toMovieEntity(movie)
  }

  async delete(movieId: number): Promise<'deleted' | 'archived' | null> {
    return db.transaction(async (trx) => {
      const movie = await Movie.query({ client: trx }).where('id', movieId).first()
      if (!movie) return null

      // Mismo bloqueo que al reservar: nadie compra mientras decidimos.
      const showtimes = await Showtime.query({ client: trx })
        .where('movieId', movie.id)
        .forUpdate()
      const reserved = await Reservation.query({ client: trx })
        .whereIn(
          'showtimeId',
          showtimes.map((s) => s.id)
        )
        .first()

      movie.useTransaction(trx)
      if (!reserved) {
        await movie.delete()
        return 'deleted'
      }
      await movie.merge({ status: 'archived', isFeatured: false }).save()
      await Showtime.query({ client: trx }).where('movieId', movie.id).update({ isActive: false })
      return 'archived'
    })
  }

  async countAll(): Promise<number> {
    const row = await Movie.query().count('* as total').first()
    return Number(row?.$extras.total ?? 0)
  }

  async getAdminStats(): Promise<AdminStatsEntity> {
    return fetchAdminStatsFromDb()
  }
}
