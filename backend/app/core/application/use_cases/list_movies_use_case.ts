import type {
  GenreEntity,
  MovieEntity,
  MovieFilterCriteria,
} from '#core/domain/entities/movie_entity'
import type {
  MovieRepositoryPort,
  PaginatedMoviesResult,
} from '#core/application/ports/repositories/movie_repository_port'
import { filterAndRankMoviesFuzzy } from '#core/application/services/fuzzy_movie_search'

export class ListMoviesUseCase {
  constructor(private readonly movies: MovieRepositoryPort) {}

  async execute(criteria: MovieFilterCriteria): Promise<PaginatedMoviesResult> {
    const query = criteria.search?.trim()
    if (!query) {
      return this.movies.findMany(criteria)
    }

    const pool = await this.movies.findMany({
      ...criteria,
      search: undefined,
      page: 1,
      limit: 100,
    })

    const ranked = filterAndRankMoviesFuzzy(pool.data, query)
    const page = Math.max(1, criteria.page || 1)
    const perPage = Math.min(100, Math.max(1, criteria.limit || 40))
    const total = ranked.length
    const lastPage = Math.max(1, Math.ceil(total / perPage))
    const offset = (page - 1) * perPage

    return {
      data: ranked.slice(offset, offset + perPage),
      meta: {
        total,
        perPage,
        currentPage: page,
        lastPage,
      },
    }
  }
}

export class ListUpcomingMoviesUseCase {
  constructor(private readonly movies: MovieRepositoryPort) {}

  async execute(): Promise<MovieEntity[]> {
    return this.movies.findUpcoming()
  }
}

export class ListGenresUseCase {
  constructor(private readonly movies: MovieRepositoryPort) {}

  async execute(): Promise<GenreEntity[]> {
    return this.movies.listGenres()
  }
}

