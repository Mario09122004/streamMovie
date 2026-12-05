import type {
  GenreEntity,
  MovieEntity,
  MovieFilterCriteria,
} from '#core/domain/entities/movie_entity'
import type {
  MovieRepositoryPort,
  PaginatedMoviesResult,
} from '#core/application/ports/repositories/movie_repository_port'

export class ListMoviesUseCase {
  constructor(private readonly movies: MovieRepositoryPort) {}

  async execute(criteria: MovieFilterCriteria): Promise<PaginatedMoviesResult> {
    return this.movies.findMany(criteria)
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

