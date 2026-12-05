import { DateTime } from 'luxon'
import Movie from '#models/movie'
import User from '#models/user'
import Reservation from '#models/reservation'
import Event from '#models/event'
import Cinema from '#models/cinema'
import Genre from '#models/genre'
import Review from '#models/review'
import Favorite from '#models/favorite'
import Showtime from '#models/showtime'
import type { MovieDetailEntity } from '#core/domain/entities/movie_entity'
import type { AdminStatsEntity } from '#core/domain/entities/booking_entity'
import { toMovieEntity, toReviewEntity } from '#infrastructure/database/lucid/repositories/lucid_mappers'
import { toShowtimeEntity } from '#infrastructure/database/lucid/repositories/lucid_booking_mappers'

export async function resolveAndSyncGenres(
  movie: Movie,
  genres?: Array<{ tmdbId: number | null; name: string }>,
  genreIds?: number[]
): Promise<void> {
  const ids = [...(genreIds ?? [])]
  for (const item of genres ?? []) {
    let genre = item.tmdbId ? await Genre.findBy('tmdbId', item.tmdbId) : null
    if (!genre) genre = await Genre.findBy('name', item.name)
    if (!genre) genre = await Genre.create({ tmdbId: item.tmdbId, name: item.name })
    ids.push(genre.id)
  }
  if (ids.length > 0) {
    await movie.related('genres').sync([...new Set(ids)], false)
  }
}

export async function fetchAdminStatsFromDb(): Promise<AdminStatsEntity> {
  const [movies, nowPlaying, upcoming, users, reservations, events, cinemas] = await Promise.all([
    Movie.query().count('* as total').first(),
    Movie.query().where('status', 'now_playing').count('* as total').first(),
    Movie.query().where('status', 'upcoming').count('* as total').first(),
    User.query().count('* as total').first(),
    Reservation.query().where('status', 'confirmed').count('* as total').first(),
    Event.query().where('isActive', true).count('* as total').first(),
    Cinema.query().where('isActive', true).count('* as total').first(),
  ])
  return {
    movies: Number(movies?.$extras.total ?? 0),
    nowPlaying: Number(nowPlaying?.$extras.total ?? 0),
    upcoming: Number(upcoming?.$extras.total ?? 0),
    users: Number(users?.$extras.total ?? 0),
    reservations: Number(reservations?.$extras.total ?? 0),
    events: Number(events?.$extras.total ?? 0),
    cinemas: Number(cinemas?.$extras.total ?? 0),
  }
}

export async function fetchMovieDetailFromDb(
  movieId: number,
  userId?: number | null
): Promise<MovieDetailEntity | null> {
  const movie = await Movie.query()
    .where('id', movieId)
    .preload('genres')
    .preload('reviews', (rq) =>
      rq.preload('user', (uq) => uq.select('id', 'fullName')).orderBy('createdAt', 'desc')
    )
    .first()
  if (!movie) return null

  const stats = await Review.query().where('movieId', movie.id).avg('rating as avgRating').count('* as reviewsCount').first()
  const showtimes = await Showtime.query()
    .where('movieId', movie.id)
    .where('isActive', true)
    .where('startsAt', '>=', DateTime.now().minus({ hours: 2 }).toSQL()!)
    .preload('room', (rq) => rq.preload('cinema'))
    .orderBy('startsAt', 'asc')
  const isFavorite = userId
    ? Boolean(await Favorite.query().where('userId', userId).where('movieId', movie.id).first())
    : false

  return {
    ...toMovieEntity(movie),
    avgRating: Number(Number(stats?.$extras.avgRating ?? 0).toFixed(1)),
    reviewsCount: Number(stats?.$extras.reviewsCount ?? 0),
    isFavorite,
    reviews: movie.reviews.map(toReviewEntity),
    showtimes: showtimes.map(toShowtimeEntity),
  }
}
