import type { MovieEntity } from '#core/domain/entities/movie_entity'

export function normalizeSearchText(value: string): string {
  return value
    .normalize('NFD')
    .replace(/[\u0300-\u036f]/g, '')
    .toLowerCase()
    .replace(/[^a-z0-9]+/g, ' ')
    .trim()
}

function collapseText(normalized: string): string {
  return normalized.replace(/\s+/g, '')
}

function levenshteinDistance(a: string, b: string): number {
  const m = a.length
  const n = b.length
  if (m === 0) return n
  if (n === 0) return m

  const dp = Array.from({ length: n + 1 }, (_, i) => i)
  for (let i = 1; i <= m; i++) {
    let prev = dp[0]
    dp[0] = i
    for (let j = 1; j <= n; j++) {
      const temp = dp[j]
      const cost = a[i - 1] === b[j - 1] ? 0 : 1
      dp[j] = Math.min(dp[j] + 1, dp[j - 1] + 1, prev + cost)
      prev = temp
    }
  }
  return dp[n]
}

function isSubsequence(needle: string, haystack: string): boolean {
  if (needle.length < 3) return false
  let i = 0
  for (let j = 0; j < haystack.length && i < needle.length; j++) {
    if (needle[i] === haystack[j]) i++
  }
  return i === needle.length
}

function maxAllowedTypos(len: number): number {
  if (len <= 2) return 0
  if (len <= 5) return 1
  if (len <= 8) return 2
  return 3
}

function bestWordMatchScore(token: string, words: string[]): number {
  let best = 0
  const maxTypos = maxAllowedTypos(token.length)

  for (const word of words) {
    if (word === token) return 1.0
    if (word.startsWith(token) || (token.length >= 3 && word.includes(token))) {
      best = Math.max(best, 0.9)
      continue
    }
    if (maxTypos === 0) continue

    const lenDiff = Math.abs(word.length - token.length)
    if (lenDiff <= maxTypos) {
      const dist = levenshteinDistance(token, word)
      if (dist <= maxTypos) {
        const sim = 1 - dist / Math.max(token.length, word.length)
        best = Math.max(best, 0.55 + sim * 0.35)
      }
    }

    if (word.length > token.length + 1 && token.length >= 4) {
      const prefix = word.slice(0, token.length)
      const dist = levenshteinDistance(token, prefix)
      if (dist <= 1) {
        best = Math.max(best, 0.7)
      }
    }
  }

  return best
}

export function scoreFuzzyMovieMatch(movie: MovieEntity, rawQuery: string): number {
  const normQuery = normalizeSearchText(rawQuery)
  if (!normQuery) return 1

  const normTitle = normalizeSearchText(movie.title)
  const collapsedQuery = collapseText(normQuery)
  const collapsedTitle = collapseText(normTitle)

  if (normTitle === normQuery) return 100
  if (collapsedTitle.includes(collapsedQuery)) {
    return normTitle.startsWith(normQuery) ? 95 : 90
  }

  const queryTokens = normQuery.split(' ').filter(Boolean)
  const titleWords = normTitle.split(' ').filter(Boolean)
  const genreWords = movie.genres.flatMap((g) => normalizeSearchText(g.name).split(' ').filter(Boolean))

  let matchedTokens = 0
  let totalTokenScore = 0

  for (const token of queryTokens) {
    let score = bestWordMatchScore(token, titleWords)
    if (score === 0 && isSubsequence(token, collapsedTitle)) {
      score = 0.58
    }
    if (score === 0) {
      const genreScore = bestWordMatchScore(token, genreWords)
      if (genreScore > 0) score = genreScore * 0.65
    }
    if (score >= 0.52) {
      matchedTokens++
      totalTokenScore += score
    }
  }

  const requiredMatches = queryTokens.length <= 2
    ? queryTokens.length
    : Math.ceil(queryTokens.length * 0.6)

  if (matchedTokens >= requiredMatches) {
    const avgScore = totalTokenScore / queryTokens.length
    return Math.round(avgScore * 80)
  }

  if (collapsedQuery.length >= 4 && isSubsequence(collapsedQuery, collapsedTitle)) {
    return 60
  }

  return 0
}

export function filterAndRankMoviesFuzzy(movies: MovieEntity[], rawQuery: string): MovieEntity[] {
  const trimmed = rawQuery.trim()
  if (!trimmed) return movies

  return movies
    .map((movie) => ({ movie, score: scoreFuzzyMovieMatch(movie, trimmed) }))
    .filter((entry) => entry.score > 0)
    .sort((a, b) => {
      if (b.score !== a.score) return b.score - a.score
      if (a.movie.isFeatured !== b.movie.isFeatured) return a.movie.isFeatured ? -1 : 1
      return b.movie.tmdbRating - a.movie.tmdbRating
    })
    .map((entry) => entry.movie)
}
