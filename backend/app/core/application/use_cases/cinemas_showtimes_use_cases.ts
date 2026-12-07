import type {
  CinemaEntity,
  RoomEntity,
  ShowtimeEntity,
  ShowtimeSeatsEntity,
} from '#core/domain/entities/cinema_entity'
import { ResourceNotFoundError } from '#core/domain/errors/resource_not_found_error'
import type {
  CreateCinemaInput,
  CreateRoomInput,
  CreateShowtimeInput,
  ShowtimeFilterCriteria,
  ShowtimeRepositoryPort,
} from '#core/application/ports/repositories/showtime_repository_port'
import type { ShowtimeReplenisherPort } from '#core/application/ports/services/showtime_replenisher_port'

export class ListCinemasUseCase {
  constructor(private readonly showtimes: ShowtimeRepositoryPort) {}

  async execute(): Promise<CinemaEntity[]> {
    return this.showtimes.listCinemas()
  }
}

export class GetCinemaUseCase {
  constructor(private readonly showtimes: ShowtimeRepositoryPort) {}

  async execute(cinemaId: number): Promise<CinemaEntity> {
    const cinema = await this.showtimes.findCinemaById(cinemaId)
    if (!cinema) throw new ResourceNotFoundError('Sucursal no encontrada.')
    return cinema
  }
}

export class CreateCinemaUseCase {
  constructor(private readonly showtimes: ShowtimeRepositoryPort) {}

  async execute(input: CreateCinemaInput): Promise<CinemaEntity> {
    return this.showtimes.createCinema(input)
  }
}

export class CreateRoomUseCase {
  constructor(private readonly showtimes: ShowtimeRepositoryPort) {}

  async execute(input: CreateRoomInput): Promise<RoomEntity> {
    const room = await this.showtimes.createRoomWithSeats(input)
    if (!room) throw new ResourceNotFoundError('Sucursal no encontrada.')
    return room
  }
}

export class ListShowtimesUseCase {
  constructor(
    private readonly showtimes: ShowtimeRepositoryPort,
    private readonly replenisher?: ShowtimeReplenisherPort
  ) {}

  async execute(criteria: ShowtimeFilterCriteria): Promise<ShowtimeEntity[]> {
    await this.replenisher?.ensureFreshWindow()
    return this.showtimes.listShowtimes(criteria)
  }
}

export class GetShowtimeSeatsUseCase {
  constructor(private readonly showtimes: ShowtimeRepositoryPort) {}

  async execute(showtimeId: number): Promise<ShowtimeSeatsEntity> {
    const detail = await this.showtimes.findShowtimeWithSeats(showtimeId)
    if (!detail) throw new ResourceNotFoundError('Función no encontrada.')
    return detail
  }
}

export class CreateShowtimeUseCase {
  constructor(private readonly showtimes: ShowtimeRepositoryPort) {}

  async execute(input: CreateShowtimeInput): Promise<ShowtimeEntity> {
    const created = await this.showtimes.createShowtime(input)
    if (!created) throw new ResourceNotFoundError('Película o sala no encontrada.')
    return created
  }
}

