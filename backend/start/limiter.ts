import limiter from '@adonisjs/limiter/services/main'

/** Frena la fuerza bruta y las altas masivas: 10 intentos por minuto e IP. */
export const authThrottle = limiter.define('auth', ({ request }) =>
  limiter.allowRequests(10).every('1 minute').usingKey(`auth_${request.ip()}`)
)
