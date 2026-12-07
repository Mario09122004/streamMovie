import type {
  MovieDetailEntity,
  MovieEntity,
  RecommendedMovieEntity,
} from '#core/domain/entities/movie_entity'
import { ResourceNotFoundError } from '#core/domain/errors/resource_not_found_error'
import type { MovieRepositoryPort } from '#core/application/ports/repositories/movie_repository_port'
import type { ShowtimeReplenisherPort } from '#core/application/ports/services/showtime_replenisher_port'
import type { SocialRepositoryPort } from '#core/application/ports/repositories/social_repository_port'
import type { UserRepositoryPort } from '#core/application/ports/repositories/user_repository_port'

export class GetMovieDetailsUseCase {
  constructor(
    private readonly movies: MovieRepositoryPort,
    private readonly replenisher?: ShowtimeReplenisherPort
  ) {}

  async execute(movieId: number, userId?: number | null): Promise<MovieDetailEntity> {
    await this.replenisher?.ensureFreshWindow()
    const movie = await this.movies.findById(movieId, userId)
    if (!movie) {
      throw new ResourceNotFoundError('Película no encontrada.')
    }
    return movie
  }
}

type SignalSource = 'favorite' | 'review' | 'preferred'

export class ListRecommendationsUseCase {
  constructor(
    private readonly movies: MovieRepositoryPort,
    private readonly users: UserRepositoryPort,
    private readonly social: SocialRepositoryPort
  ) {}

  async execute(userId?: number | null): Promise<RecommendedMovieEntity[]> {
    const all = await this.movies.findMany({ limit: 50, sort: 'rating' })
    const candidates = all.data.filter((m) => m.status !== 'archived')
    const movieById = new Map(all.data.map((m) => [m.id, m]))

    const genreWeights = new Map<number, number>()
    const genreSources = new Map<number, SignalSource>()
    const excludedIds = new Set<number>()
    let hasFavoritesOrReviews = false

    if (userId) {
      const [user, favorites, userReviews] = await Promise.all([
        this.users.findById(userId),
        this.social.listFavorites(userId),
        this.social.listUserReviews(userId),
      ])

      for (const id of user?.preferredGenres ?? []) {
        genreWeights.set(id, (genreWeights.get(id) ?? 0) + 2.5)
        if (!genreSources.has(id)) genreSources.set(id, 'preferred')
      }

      for (const fav of favorites) {
        hasFavoritesOrReviews = true
        excludedIds.add(fav.movieId)
        for (const g of fav.movie?.genres ?? []) {
          genreWeights.set(g.id, (genreWeights.get(g.id) ?? 0) + 3)
          genreSources.set(g.id, 'favorite')
        }
      }

      for (const rev of userReviews) {
        if (rev.rating < 4) continue
        hasFavoritesOrReviews = true
        const reviewed = movieById.get(rev.movieId)
        for (const g of reviewed?.genres ?? []) {
          genreWeights.set(g.id, (genreWeights.get(g.id) ?? 0) + 2)
          if (!genreSources.has(g.id)) genreSources.set(g.id, 'review')
        }
      }
    }

    if (genreWeights.size === 0) {
      return this.coldStartFallback(candidates)
    }

    const pool = candidates.filter((m) => !excludedIds.has(m.id))
    const scored = pool.map((movie) => {
      const matched = movie.genres
        .filter((g) => genreWeights.has(g.id))
        .sort((a, b) => (genreWeights.get(b.id) ?? 0) - (genreWeights.get(a.id) ?? 0))
      const genreScore = matched.reduce((acc, g) => acc + (genreWeights.get(g.id) ?? 0), 0)
      const ratingBonus = Math.max(0, movie.tmdbRating) * 0.6
      const matchScore = Number((genreScore + ratingBonus).toFixed(2))
      return { movie, matched, genreScore, matchScore }
    })

    const maxScore = Math.max(...scored.map((s) => s.matchScore), 1)

    return scored
      .sort((a, b) => b.matchScore - a.matchScore || b.movie.tmdbRating - a.movie.tmdbRating)
      .slice(0, 5)
      .map((item) => {
        const pct = this.computePercentage(item.genreScore, item.matchScore, maxScore, item.matched.length, item.movie.tmdbRating)
        const reason = this.buildReason(pct, item.matched, genreSources, item.movie)
        return {
          ...item.movie,
          matchScore: item.matchScore,
          matchPercentage: pct,
          recommendationReason: reason,
          isColdStart: !hasFavoritesOrReviews,
        }
      })
  }

  private coldStartFallback(candidates: MovieEntity[]): RecommendedMovieEntity[] {
    return [...candidates]
      .sort((a, b) => b.tmdbRating - a.tmdbRating)
      .slice(0, 4)
      .map((movie) => ({
        ...movie,
        matchScore: Number(movie.tmdbRating.toFixed(2)),
        matchPercentage: Math.min(88, Math.max(65, Math.round(62 + movie.tmdbRating * 2.6))),
        recommendationReason: 'Popular en cartelera · Agrega favoritos para personalizar',
        isColdStart: true,
      }))
  }

  private computePercentage(
    genreScore: number,
    matchScore: number,
    maxScore: number,
    matchedCount: number,
    rating: number
  ): number {
    if (genreScore <= 0) {
      return Math.min(76, Math.max(65, Math.round(64 + rating * 1.1)))
    }
    const ratio = matchScore / maxScore
    const raw = Math.round(72 + ratio * 25 + Math.min(2, Math.max(0, matchedCount - 1)))
    return Math.min(99, Math.max(65, raw))
  }

  private buildReason(
    pct: number,
    matched: MovieEntity['genres'],
    sources: Map<number, SignalSource>,
    movie: MovieEntity
  ): string {
    if (matched.length === 0) {
      return `${pct}% de afinidad · Alta calificación (${movie.tmdbRating.toFixed(1)}★) en cartelera`
    }
    const topNames = matched.slice(0, 2).map((g) => g.name).join(' y ')
    const primarySource = sources.get(matched[0].id)
    if (primarySource === 'favorite') {
      return `${pct}% de afinidad · Coincide con tus favoritos de ${topNames}`
    }
    if (primarySource === 'review') {
      return `${pct}% de afinidad · Similar a reseñas positivas de ${topNames}`
    }
    return `${pct}% de afinidad · Coincide con tu interés en ${topNames}`
  }
}

export { ListRecommendationsUseCase as GetSmartRecommendationsUseCase }
