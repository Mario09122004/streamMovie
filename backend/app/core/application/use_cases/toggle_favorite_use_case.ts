import type { FavoriteEntity } from '#core/domain/entities/social_entity'
import { ResourceNotFoundError } from '#core/domain/errors/resource_not_found_error'
import type { SocialRepositoryPort } from '#core/application/ports/repositories/social_repository_port'

export class ListFavoritesUseCase {
  constructor(private readonly social: SocialRepositoryPort) {}

  async execute(userId: number): Promise<FavoriteEntity[]> {
    return this.social.listFavorites(userId)
  }
}

export class AddFavoriteUseCase {
  constructor(private readonly social: SocialRepositoryPort) {}

  async execute(userId: number, movieId: number): Promise<FavoriteEntity> {
    const favorite = await this.social.addFavorite(userId, movieId)
    if (!favorite) {
      throw new ResourceNotFoundError('Película no encontrada.')
    }
    return favorite
  }
}

export class RemoveFavoriteUseCase {
  constructor(private readonly social: SocialRepositoryPort) {}

  async execute(userId: number, targetId: number): Promise<void> {
    const deleted = await this.social.removeFavorite(userId, targetId)
    if (!deleted) {
      throw new ResourceNotFoundError('Favorito no encontrado.')
    }
  }
}

