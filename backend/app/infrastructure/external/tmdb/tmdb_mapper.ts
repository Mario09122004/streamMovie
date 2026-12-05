import type {
  ExternalMovieDetails,
  ExternalMoviePreview,
} from '#core/domain/entities/movie_entity'

export interface TmdbListPayload {
  results?: Array<{
    id: number
    title?: string
    original_title?: string
    overview?: string
    poster_path?: string | null
    backdrop_path?: string | null
    release_date?: string
    vote_average?: number
  }>
}

export interface TmdbDetailPayload {
  id: number
  title?: string
  original_title?: string
  overview?: string
  poster_path?: string | null
  backdrop_path?: string | null
  release_date?: string
  runtime?: number | null
  vote_average?: number
  genres?: Array<{ id: number; name: string }>
  videos?: { results?: Array<{ key: string; site: string; type: string; official?: boolean }> }
  release_dates?: {
    results?: Array<{ iso_3166_1: string; release_dates?: Array<{ certification?: string }> }>
  }
}

const POSTER_BASE = 'https://image.tmdb.org/t/p/w500'
const BACKDROP_BASE = 'https://image.tmdb.org/t/p/original'

export function mapTmdbPreviewList(payload: TmdbListPayload | null): ExternalMoviePreview[] {
  if (!payload?.results) return []
  return payload.results
    .filter((item) => Boolean(item.id && (item.title || item.original_title)))
    .map((item) => {
      const releaseDate =
        item.release_date && item.release_date.length >= 10 ? item.release_date : '2026-01-01'
      return {
        tmdbId: item.id,
        title: item.title || item.original_title || 'Sin título',
        synopsis: item.overview?.trim() || 'Sinopsis disponible próximamente.',
        posterUrl: item.poster_path ? `${POSTER_BASE}${item.poster_path}` : null,
        backdropUrl: item.backdrop_path ? `${BACKDROP_BASE}${item.backdrop_path}` : null,
        releaseDate,
        releaseYear: Number.parseInt(releaseDate.slice(0, 4), 10) || 2026,
        tmdbRating: Number((item.vote_average ?? 0).toFixed(1)),
      }
    })
}

export function mapTmdbDetail(detail: TmdbDetailPayload): ExternalMovieDetails {
  const releaseDate =
    detail.release_date && detail.release_date.length >= 10
      ? detail.release_date
      : new Date().toISOString().slice(0, 10)
  return {
    tmdbId: detail.id,
    title: detail.title || detail.original_title || 'Sin título',
    synopsis: detail.overview?.trim() || 'Sinopsis disponible próximamente.',
    posterUrl: detail.poster_path ? `${POSTER_BASE}${detail.poster_path}` : null,
    backdropUrl: detail.backdrop_path ? `${BACKDROP_BASE}${detail.backdrop_path}` : null,
    classification: pickClassification(detail.release_dates?.results),
    durationMinutes: detail.runtime && detail.runtime > 0 ? detail.runtime : 118,
    releaseDate,
    releaseYear: Number.parseInt(releaseDate.slice(0, 4), 10) || new Date().getFullYear(),
    trailerUrl: pickYoutubeTrailer(detail.videos?.results),
    tmdbRating: Number((detail.vote_average ?? 0).toFixed(1)),
    genres: (detail.genres ?? []).map((g) => ({ tmdbId: g.id, name: g.name })),
  }
}

function pickYoutubeTrailer(
  videos?: Array<{ key: string; site: string; type: string; official?: boolean }>
): string | null {
  const yt = (videos ?? []).filter((v) => v.site === 'YouTube' && Boolean(v.key))
  const match =
    yt.find((v) => v.type === 'Trailer' && v.official) ||
    yt.find((v) => v.type === 'Trailer') ||
    yt[0]
  return match ? `https://www.youtube.com/watch?v=${match.key}` : null
}

function pickClassification(
  countries?: Array<{ iso_3166_1: string; release_dates?: Array<{ certification?: string }> }>
): string {
  for (const iso of ['MX', 'US']) {
    const entry = (countries ?? []).find((c) => c.iso_3166_1 === iso)
    const cert = entry?.release_dates?.find((r) => r.certification && r.certification.trim())
    if (cert?.certification) return cert.certification.trim().slice(0, 20)
  }
  return 'B'
}

