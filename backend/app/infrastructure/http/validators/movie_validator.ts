import vine from '@vinejs/vine'

export const importTmdbMovieValidator = vine.compile(
  vine.object({
    tmdbId: vine.number().positive(),
    status: vine.enum(['now_playing', 'upcoming', 'archived'] as const).optional(),
    isFeatured: vine.boolean().optional(),
    classification: vine.string().trim().minLength(1).maxLength(20).optional(),
  })
)

export const createMovieValidator = vine.compile(
  vine.object({
    tmdbId: vine.number().positive().nullable().optional(),
    title: vine.string().trim().minLength(1).maxLength(255),
    synopsis: vine.string().trim().minLength(5),
    posterUrl: vine.string().trim().url().maxLength(500).nullable().optional(),
    backdropUrl: vine.string().trim().url().maxLength(500).nullable().optional(),
    classification: vine.string().trim().minLength(1).maxLength(20).optional(),
    durationMinutes: vine.number().positive().max(600),
    releaseDate: vine.string().trim().regex(/^\d{4}-\d{2}-\d{2}$/),
    releaseYear: vine.number().min(1900).max(2100).optional(),
    trailerUrl: vine.string().trim().url().maxLength(500).nullable().optional(),
    tmdbRating: vine.number().min(0).max(10).optional(),
    status: vine.enum(['now_playing', 'upcoming', 'archived'] as const).optional(),
    isFeatured: vine.boolean().optional(),
    genreIds: vine.array(vine.number().positive()).optional(),
  })
)

export const updateMovieValidator = vine.compile(
  vine.object({
    title: vine.string().trim().minLength(1).maxLength(255).optional(),
    synopsis: vine.string().trim().minLength(5).optional(),
    posterUrl: vine.string().trim().url().maxLength(500).nullable().optional(),
    backdropUrl: vine.string().trim().url().maxLength(500).nullable().optional(),
    classification: vine.string().trim().minLength(1).maxLength(20).optional(),
    durationMinutes: vine.number().positive().max(600).optional(),
    releaseDate: vine.string().trim().regex(/^\d{4}-\d{2}-\d{2}$/).optional(),
    releaseYear: vine.number().min(1900).max(2100).optional(),
    trailerUrl: vine.string().trim().url().maxLength(500).nullable().optional(),
    tmdbRating: vine.number().min(0).max(10).optional(),
    status: vine.enum(['now_playing', 'upcoming', 'archived'] as const).optional(),
    isFeatured: vine.boolean().optional(),
    genreIds: vine.array(vine.number().positive()).optional(),
  })
)

