import { DateTime } from 'luxon'
import type {
  ExternalMovieDetails,
  ExternalMoviePreview,
  MovieStatus,
} from '#core/domain/entities/movie_entity'
import type {
  DiscoveryPreviewItem,
  MovieCatalogProviderPort,
} from '#core/application/ports/services/movie_catalog_provider_port'

interface FallbackEntry extends ExternalMovieDetails {
  status: MovieStatus
  daysOffset: number
}

const P = 'https://image.tmdb.org/t/p/w500'
const B = 'https://image.tmdb.org/t/p/original'
const YT = 'https://www.youtube.com/watch?v='

const RAW_FALLBACK: Array<[number, string, string, string, string, string, number, number, string, number, MovieStatus, number, Array<[number, string]>]> = [
  [693134, 'Duna: Parte Dos', 'Paul Atreides se une a Chani y los Fremen por el destino de Arrakis.', `${P}/8b8R8l88Qje9dn9OE8PY05Nxl1X.jpg`, `${B}/xOMo8BRK7PfcJv9JCnx7s5hj0PX.jpg`, 'B', 166, 8.3, `${YT}Way9Dexny3w`, 2024, 'now_playing', -18, [[878, 'Ciencia ficción'], [12, 'Aventura']]],
  [1022789, 'Intensa-Mente 2', 'Nuevas emociones llegan al cuartel central de Riley.', `${P}/vpnVM9B6NMmQpWeZvzLvDESb2QY.jpg`, `${B}/stKGOm8UyhuLPR9sZLjs5AkmncA.jpg`, 'AA', 96, 7.7, `${YT}LEjhY15eCx0`, 2024, 'now_playing', -15, [[16, 'Animación'], [35, 'Comedia']]],
  [157336, 'Interestelar', 'Exploradores viajan por un agujero de gusano para salvar a la humanidad.', `${P}/gEU2QniE6E77NI6lCU6MxlNBvIx.jpg`, `${B}/rAiYTfKGqDCRIIqo664sY9XZIvQ.jpg`, 'B', 169, 8.7, `${YT}zSWdZVtXT7E`, 2014, 'now_playing', -24, [[878, 'Ciencia ficción'], [18, 'Drama']]],
  [533535, 'Deadpool y Wolverine', 'Wade Wilson se une a un reticente Wolverine en una misión multiversal.', `${P}/8cdWjvZQUExUUTzyp4t6EDMubfO.jpg`, `${B}/yDHYTfA3R0jFYba16jBB1ef8oIt.jpg`, 'C', 128, 7.8, `${YT}73_1biulkYk`, 2024, 'now_playing', -14, [[28, 'Acción'], [35, 'Comedia']]],
  [1184918, 'Robot Salvaje', 'La robot Roz aprende a sobrevivir y criar a un ganso huérfano en una isla.', `${P}/wTnV3PCVW5O92JMrFvvrRcV39RU.jpg`, `${B}/4zlOPT9CrtIX05bBIkYxNZsm5zN.jpg`, 'AA', 102, 8.5, `${YT}67vbA5ZJdKQ`, 2024, 'now_playing', -11, [[16, 'Animación'], [10751, 'Familia']]],
  [912649, 'Venom: El Último Baile', 'Eddie y Venom son perseguidos por fuerzas militares y alienígenas.', `${P}/aosm8NMQ3UyoBVpSxyimorCQykC.jpg`, `${B}/3V4kLQg0kSqPLctI5ziYWabAZYF.jpg`, 'B15', 109, 6.8, `${YT}__2bjWbetsA`, 2024, 'now_playing', -9, [[28, 'Acción'], [878, 'Ciencia ficción']]],
  [933260, 'La Sustancia', 'Una estrella en declive prueba una droga clandestina de duplicación celular.', `${P}/lqoMzCcZYEFK729d6qzt349fB4o.jpg`, `${B}/7h6TqPB3ESmjuVbxCxAeB1c9OB1.jpg`, 'C', 141, 7.3, `${YT}LNlrGhBpYjc`, 2024, 'now_playing', -20, [[27, 'Terror'], [878, 'Ciencia ficción']]],
  [414906, 'Batman', 'Bruce Wayne investiga una red de corrupción vinculada al Acertijo en Gotham.', `${P}/74xTEgt7R36Fpooo50r9T25onhq.jpg`, `${B}/b0PlSFdDwbyK0cf5RxwDpaOJQvQ.jpg`, 'B15', 176, 7.7, `${YT}mqqft2x_Aa4`, 2022, 'now_playing', -30, [[80, 'Crimen'], [9648, 'Misterio']]],
  [361743, 'Top Gun: Maverick', 'Maverick entrena a una nueva generación de pilotos para una misión imposible.', `${P}/62HCnUTziyWcpDaBO2i1DX17ljH.jpg`, `${B}/AaV1YIdWKnjAIAOe8UUKBFm327v.jpg`, 'B', 130, 8.2, `${YT}giXco2jaZ_4`, 2022, 'now_playing', -22, [[28, 'Acción'], [18, 'Drama']]],
  [569094, 'Spider-Man: A Través del Spider-Verso', 'Miles Morales atraviesa el Multiverso junto a un equipo de Spider-Héroes.', `${P}/8Vt6mWEReuy4Of61Lnj5Xj704m8.jpg`, `${B}/4HodYYKEIsGOdinkGi2Ucz6X9i0.jpg`, 'A', 140, 8.4, `${YT}cqGjhVJWtEg`, 2023, 'now_playing', -16, [[16, 'Animación'], [28, 'Acción']]],
  [872585, 'Oppenheimer', 'La historia de J. Robert Oppenheimer y el desarrollo de la bomba atómica.', `${P}/8Gxv8gSFCU0XGDykEGv7zR1n2ua.jpg`, `${B}/fm6KqXpk3M2HVveHwCrBSSBaO0V.jpg`, 'B15', 180, 8.1, `${YT}uYPbbksJxIg`, 2023, 'now_playing', -28, [[18, 'Drama'], [36, 'Historia']]],
  [346698, 'Barbie', 'Barbie y Ken emprenden un viaje al mundo real tras una crisis existencial.', `${P}/iuFNMS8U5cb6xfzi51Dbkovj7vM.jpg`, `${B}/nHf61UzkfFno5X1ofIhugCPus2R.jpg`, 'B', 114, 7.0, `${YT}pBk4NYhWNMM`, 2023, 'now_playing', -19, [[35, 'Comedia'], [12, 'Aventura']]],
  [76600, 'Avatar: El Camino del Agua', 'Jake Sully y Neytiri protegen a su familia frente a una nueva amenaza en Pandora.', `${P}/t6HIqrRAclMCA60NsSmeqe9RmNV.jpg`, `${B}/8rpDcsfLJypbO6vREc0547VKqEv.jpg`, 'B', 192, 7.6, `${YT}d9MyW72ELq0`, 2022, 'now_playing', -26, [[878, 'Ciencia ficción'], [12, 'Aventura']]],
  [603692, 'John Wick 4', 'John Wick busca la libertad enfrentando a la Alta Mesa alrededor del mundo.', `${P}/vZloFAK7NmvMGKE7VkF5UHaz0I.jpg`, `${B}/h8gHn0OzBoaefsYseUByqsmEDMY.jpg`, 'C', 169, 7.7, `${YT}qEVUtrk8_B4`, 2023, 'now_playing', -10, [[28, 'Acción'], [53, 'Suspenso']]],
  [155, 'El Caballero Oscuro', 'Batman enfrenta al caos desatado por el Joker en Gotham City.', `${P}/qJ2tW6WMUDux911r6m7haRef0WH.jpg`, `${B}/dqK9Hag1054tghRQSqLSfrkvQnA.jpg`, 'B15', 152, 8.5, `${YT}EXeTwQWrcwY`, 2008, 'now_playing', -35, [[28, 'Acción'], [80, 'Crimen']]],
  [27205, 'El Origen', 'Un ladrón especializado en infiltrarse en los sueños acepta implantar una idea.', `${P}/edv5CZvWj09upOsy2Y6IwDhK8bt.jpg`, `${B}/8ZTVqvKDQ8emSGUEMjsS4yHAwrp.jpg`, 'B', 148, 8.4, `${YT}YoHD9XEInc0`, 2010, 'now_playing', -21, [[878, 'Ciencia ficción'], [28, 'Acción']]],
  [496243, 'Parásitos', 'Una familia astuta se infiltra gradualmente en la vida de un hogar adinerado.', `${P}/7IiTTgloJzvGI1TAYymCfbfl3vT.jpg`, `${B}/TU9NIjwzjoKPwQHoHshkFcQUCG.jpg`, 'B15', 132, 8.5, `${YT}5xH0HfJHsaY`, 2019, 'now_playing', -17, [[18, 'Drama'], [53, 'Suspenso']]],
  [129, 'El Viaje de Chihiro', 'Chihiro entra en un mundo espiritual gobernado por dioses y brujas.', `${P}/39wmItIWsg5sZMyRUHLkWBcuVCM.jpg`, `${B}/Ab8mkHmkYADjU7wQiOkia9BzGvS.jpg`, 'A', 125, 8.5, `${YT}ByXuk9QqQkk`, 2001, 'now_playing', -13, [[16, 'Animación'], [14, 'Fantasía']]],
  [558449, 'Gladiador II', 'Lucio entra al Coliseo tras la conquista de su hogar por los emperadores.', `${P}/2cxhvwyEwRlysAmRH4iodkvo0z5.jpg`, `${B}/euYIwmwkmz95mnXvufEmbL6ovhZ.jpg`, 'B15', 148, 7.1, `${YT}4rgYUipGJNo`, 2026, 'upcoming', 6, [[28, 'Acción'], [18, 'Drama']]],
  [402431, 'Wicked', 'La historia de Elphaba y Glinda en la Tierra de Oz antes de Dorothy.', `${P}/xDGbZ0JJ3mYaGKy4Nzd9Kph6M9L.jpg`, `${B}/uKb22E0nlzr914bA9KyA5CVCOlV.jpg`, 'A', 160, 7.6, `${YT}6COmYeLsz4c`, 2026, 'upcoming', 9, [[14, 'Fantasía'], [18, 'Drama']]],
  [1241982, 'Moana 2', 'Moana recibe un llamado inesperado de sus ancestros navegantes en Oceanía.', `${P}/4YZpsylmjHbqeWzjKpUEF8gcLNW.jpg`, `${B}/tElnmtQ6yz1PjN1kePNl8yMSb59.jpg`, 'AA', 100, 7.0, `${YT}hDZ7y8RP5HE`, 2026, 'upcoming', 12, [[16, 'Animación'], [12, 'Aventura']]],
  [762509, 'Mufasa: El Rey León', 'El ascenso de Mufasa desde cachorro huérfano hasta rey de las Tierras del Reino.', `${P}/lurEK87kukWNaHd0zYnsi3yzJrs.jpg`, `${B}/oHPoF0Gzu8xwK4C5X7X3a5B5j2E.jpg`, 'A', 118, 7.4, `${YT}o17MF9vnabg`, 2026, 'upcoming', 16, [[12, 'Aventura'], [10751, 'Familia']]],
  [939243, 'Sonic 3: La Película', 'Sonic, Knuckles y Tails unen fuerzas contra Shadow, un misterioso adversario.', `${P}/d8Ryb8AunYAuycVKDp5HNIW9zK2.jpg`, `${B}/zOpe0eHsq0A2NvNyBbtT6sj53qV.jpg`, 'A', 110, 7.8, `${YT}qSu6i2iFMO0`, 2026, 'upcoming', 20, [[28, 'Acción'], [35, 'Comedia']]],
  [539972, 'Kraven el Cazador', 'Sergei Kravinoff emprende un camino implacable para convertirse en el mayor cazador.', `${P}/i47IUSsN126K11JUzqQIOi1Mg1M.jpg`, `${B}/v9Du2HC3hlknAvGlWhquRbeifwW.jpg`, 'B15', 127, 6.6, `${YT}rze8QndTOWg`, 2026, 'upcoming', 23, [[28, 'Acción'], [12, 'Aventura']]],
  [426063, 'Nosferatu', 'Una obsesión gótica entre una joven atormentada y un temible vampiro en Europa.', `${P}/5qGIxdEO841C0tdY8vOdLoRVrr0.jpg`, `${B}/uWOJbarUXfVf6B4o0368dhggIPb.jpg`, 'C', 132, 7.7, `${YT}nulvPACwSQ8`, 2026, 'upcoming', 27, [[27, 'Terror'], [14, 'Fantasía']]],
  [945961, 'Alien: Romulus', 'Jóvenes colonizadores espaciales enfrentan a la forma de vida más aterradora.', `${P}/b33nnKl1GSFbao4l3fZDDqsMx0F.jpg`, `${B}/9SSEUrSqhljBMzRe4aBTh17rUaC.jpg`, 'C', 119, 7.3, `${YT}OzY2r2JXsDM`, 2026, 'upcoming', 31, [[27, 'Terror'], [878, 'Ciencia ficción']]],
]

const FALLBACK_CATALOG: FallbackEntry[] = RAW_FALLBACK.map((r) => ({
  tmdbId: r[0],
  title: r[1],
  synopsis: r[2],
  posterUrl: r[3],
  backdropUrl: r[4],
  classification: r[5],
  durationMinutes: r[6],
  releaseDate: '',
  releaseYear: r[9],
  trailerUrl: r[8],
  tmdbRating: r[7],
  status: r[10],
  daysOffset: r[11],
  genres: r[12].map(([tmdbId, name]) => ({ tmdbId, name })),
}))

export class FallbackCatalogAdapter implements MovieCatalogProviderPort {
  isConfigured(): boolean {
    return true
  }

  private resolveDate(entry: FallbackEntry): ExternalMovieDetails & { status: MovieStatus } {
    const dt = DateTime.now().plus({ days: entry.daysOffset })
    return { ...entry, releaseDate: dt.toISODate()!, releaseYear: dt.year }
  }

  async getPopularMovies(): Promise<ExternalMoviePreview[]> {
    return FALLBACK_CATALOG.filter((m) => m.status === 'now_playing').map((m) => this.resolveDate(m))
  }

  async getUpcomingMovies(): Promise<ExternalMoviePreview[]> {
    return FALLBACK_CATALOG.filter((m) => m.status === 'upcoming').map((m) => this.resolveDate(m))
  }

  async getDiscoveryPool(): Promise<DiscoveryPreviewItem[]> {
    return FALLBACK_CATALOG.map((m) => {
      const resolved = this.resolveDate(m)
      return { ...resolved, suggestedStatus: m.status }
    })
  }

  async searchMovies(query: string): Promise<ExternalMoviePreview[]> {
    const q = query.trim().toLowerCase()
    return FALLBACK_CATALOG.filter((m) => m.title.toLowerCase().includes(q)).map((m) =>
      this.resolveDate(m)
    )
  }

  async getMovieFullDetails(tmdbId: number): Promise<ExternalMovieDetails | null> {
    const found = FALLBACK_CATALOG.find((m) => m.tmdbId === tmdbId)
    return found ? this.resolveDate(found) : null
  }
}
