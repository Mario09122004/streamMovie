import type { ReviewEntity } from '#core/domain/entities/social_entity'
import { ConflictError } from '#core/domain/errors/conflict_error'
import { ResourceNotFoundError } from '#core/domain/errors/resource_not_found_error'
import { UnauthorizedActionError } from '#core/domain/errors/unauthorized_action_error'
import type { SocialRepositoryPort } from '#core/application/ports/repositories/social_repository_port'

export class ListReviewsUseCase {
  constructor(private readonly social: SocialRepositoryPort) {}

  async execute(movieId?: number): Promise<ReviewEntity[]> {
    return this.social.listReviews(movieId)
  }
}

export class CreateReviewUseCase {
  constructor(private readonly social: SocialRepositoryPort) {}

  async execute(
    userId: number,
    movieId: number,
    rating: number,
    comment: string
  ): Promise<ReviewEntity> {
    const existing = await this.social.findUserMovieReview(userId, movieId)
    if (existing) {
      throw new ConflictError('Ya has publicado una reseña para esta película')
    }

    try {
      const review = await this.social.createReview(userId, movieId, rating, comment.trim())
      if (!review) {
        throw new ResourceNotFoundError('Película no encontrada.')
      }
      return review
    } catch (error) {
      if ((error as { code?: string })?.code === 'ER_DUP_ENTRY') {
        throw new ConflictError('Ya has publicado una reseña para esta película')
      }
      throw error
    }
  }
}

export class UpdateReviewUseCase {
  constructor(private readonly social: SocialRepositoryPort) {}

  async execute(
    reviewId: number,
    requesterId: number,
    rating: number,
    comment: string
  ): Promise<ReviewEntity> {
    const result = await this.social.updateReview(reviewId, requesterId, rating, comment.trim())
    if (result.status === 'not_found') {
      throw new ResourceNotFoundError('Reseña no encontrada.')
    }
    if (result.status === 'forbidden') {
      throw new UnauthorizedActionError('No tienes permiso para editar esta reseña.', 403)
    }
    if (result.status !== 'ok') {
      throw new ResourceNotFoundError('Reseña no encontrada.')
    }
    return result.review
  }
}

export class DeleteReviewUseCase {
  constructor(private readonly social: SocialRepositoryPort) {}

  async execute(reviewId: number, requesterId: number, isAdmin: boolean): Promise<void> {
    const result = await this.social.deleteReview(reviewId, requesterId, isAdmin)
    if (result === 'not_found') {
      throw new ResourceNotFoundError('Reseña no encontrada.')
    }
    if (result === 'forbidden') {
      throw new UnauthorizedActionError('No tienes permiso para eliminar esta reseña.', 403)
    }
  }
}
