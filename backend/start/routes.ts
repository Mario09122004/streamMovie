/*
|--------------------------------------------------------------------------
| Routes file
|--------------------------------------------------------------------------
|
| The routes file is used for defining the HTTP routes.
|
*/

import router from '@adonisjs/core/services/router'
import { middleware } from '#start/kernel'
import { authThrottle } from '#start/limiter'

const AuthController = () => import('#controllers/auth_controller')
const UsersController = () => import('#controllers/users_controller')
const MoviesController = () => import('#controllers/movies_controller')
const EventsController = () => import('#controllers/events_controller')
const CinemasController = () => import('#controllers/cinemas_controller')
const ShowtimesController = () => import('#controllers/showtimes_controller')
const FavoritesController = () => import('#controllers/favorites_controller')
const ReviewsController = () => import('#controllers/reviews_controller')
const ReservationsController = () => import('#controllers/reservations_controller')
const NotificationsController = () => import('#controllers/notifications_controller')
const AdminController = () => import('#controllers/admin_controller')
const PlansController = () => import('#controllers/plans_controller')
const MembershipsController = () => import('#controllers/memberships_controller')

router
  .group(() => {
    router.get('/health', async () => {
      return {
        status: 'ok',
        service: 'cinehub-api',
        timestamp: new Date().toISOString(),
      }
    })

    /*
    |--------------------------------------------------------------------------
    | Auth (/api/v1/auth)
    |--------------------------------------------------------------------------
    */
    router
      .group(() => {
        router.post('/register', [AuthController, 'register']).use(authThrottle)
        router.post('/login', [AuthController, 'login']).use(authThrottle)
        router.post('/forgot-password', [AuthController, 'requestPasswordReset']).use(authThrottle)
        router.post('/reset-password', [AuthController, 'resetPassword']).use(authThrottle)
        router.post('/logout', [AuthController, 'logout']).use(middleware.auth())
      })
      .prefix('/auth')

    /*
    |--------------------------------------------------------------------------
    | Users (/api/v1/users)
    |--------------------------------------------------------------------------
    */
    router
      .group(() => {
        router.get('/me', [UsersController, 'me'])
        router.patch('/me', [UsersController, 'updateMe'])
        router.put('/me', [UsersController, 'updateMe'])
      })
      .prefix('/users')
      .use(middleware.auth())

    /*
    |--------------------------------------------------------------------------
    | Movies & Genres (/api/v1/movies, /api/v1/genres, /api/v1/recommendations)
    |--------------------------------------------------------------------------
    */
    router.get('/genres', [MoviesController, 'genres'])
    router.get('/recommendations', [MoviesController, 'recommendations'])

    router
      .group(() => {
        router.get('/', [MoviesController, 'index'])
        router.get('/upcoming', [MoviesController, 'upcoming'])
        router.get('/search', [MoviesController, 'search'])
        router.get('/:id', [MoviesController, 'show'])
      })
      .prefix('/movies')

    /*
    |--------------------------------------------------------------------------
    | Events (/api/v1/events)
    |--------------------------------------------------------------------------
    */
    router
      .group(() => {
        router.get('/', [EventsController, 'index'])
        router.get('/:id', [EventsController, 'show'])
        router.post('/', [EventsController, 'store']).use([middleware.auth(), middleware.admin()])
      })
      .prefix('/events')

    /*
    |--------------------------------------------------------------------------
    | Cinemas & Showtimes (/api/v1/cinemas, /api/v1/showtimes)
    |--------------------------------------------------------------------------
    */
    router
      .group(() => {
        router.get('/', [CinemasController, 'index'])
        router.get('/:id', [CinemasController, 'show'])
      })
      .prefix('/cinemas')

    router
      .group(() => {
        router.get('/', [ShowtimesController, 'index'])
        router.get('/:id', [ShowtimesController, 'show'])
      })
      .prefix('/showtimes')

    /*
    |--------------------------------------------------------------------------
    | Favorites (/api/v1/favorites)
    |--------------------------------------------------------------------------
    */
    router
      .group(() => {
        router.get('/', [FavoritesController, 'index'])
        router.post('/', [FavoritesController, 'store'])
        router.delete('/:id', [FavoritesController, 'destroy'])
      })
      .prefix('/favorites')
      .use(middleware.auth())

    /*
    |--------------------------------------------------------------------------
    | Reviews (/api/v1/reviews)
    |--------------------------------------------------------------------------
    */
    router
      .group(() => {
        router.get('/', [ReviewsController, 'index'])
        router.post('/', [ReviewsController, 'store']).use(middleware.auth())
        router.put('/:id', [ReviewsController, 'update']).use(middleware.auth())
        router.patch('/:id', [ReviewsController, 'update']).use(middleware.auth())
        router.delete('/:id', [ReviewsController, 'destroy']).use(middleware.auth())
      })
      .prefix('/reviews')

    /*
    |--------------------------------------------------------------------------
    | Reservations (/api/v1/reservations)
    |--------------------------------------------------------------------------
    */
    router
      .group(() => {
        router.post('/', [ReservationsController, 'store'])
        router.post('/snacks', [ReservationsController, 'storeSnackOrder'])
        router.get('/me', [ReservationsController, 'myReservations'])
        router.patch('/:id/cancel', [ReservationsController, 'cancel'])
      })
      .prefix('/reservations')
      .use(middleware.auth())

    router.get('/snacks', [ReservationsController, 'snacks']).use(middleware.auth())

    /*
    |--------------------------------------------------------------------------
    | Notifications (/api/v1/notifications)
    |--------------------------------------------------------------------------
    */
    router
      .group(() => {
        router.get('/', [NotificationsController, 'index'])
        router.patch('/read-all', [NotificationsController, 'markAllRead'])
        router.patch('/:id/read', [NotificationsController, 'markAsRead'])
        router.post('/reminders', [NotificationsController, 'createReminder'])
      })
      .prefix('/notifications')
      .use(middleware.auth())

    /*
    |--------------------------------------------------------------------------
    | Plans (/api/v1/plans): plan con amigos
    |--------------------------------------------------------------------------
    */
    router
      .group(() => {
        router.get('/', [PlansController, 'index'])
        router.post('/', [PlansController, 'store'])
        router.get('/:code', [PlansController, 'show'])
        router.put('/:code/vote', [PlansController, 'vote'])
      })
      .prefix('/plans')
      .use(middleware.auth())

    /*
    |--------------------------------------------------------------------------
    | Memberships (/api/v1/memberships)
    |--------------------------------------------------------------------------
    */
    router
      .group(() => {
        router.get('/', [MembershipsController, 'index'])
        router.get('/me', [MembershipsController, 'me'])
        router.post('/subscribe', [MembershipsController, 'subscribe'])
        router.post('/extend', [MembershipsController, 'extend'])
        router.patch('/me/cancel', [MembershipsController, 'cancel'])
      })
      .prefix('/memberships')
      .use(middleware.auth())

    /*
    |--------------------------------------------------------------------------
    | Admin (/api/v1/admin)
    |--------------------------------------------------------------------------
    */
    router
      .group(() => {
        router.get('/stats', [AdminController, 'stats'])
        router.get('/tmdb/search', [AdminController, 'searchTmdb'])
        router.post('/movies/import-tmdb', [AdminController, 'importTmdbMovie'])
        router.post('/movies', [AdminController, 'storeMovie'])
        router.put('/movies/:id', [AdminController, 'updateMovie'])
        router.delete('/movies/:id', [AdminController, 'destroyMovie'])
        router.post('/events', [EventsController, 'store'])
        router.put('/events/:id', [EventsController, 'update'])
        router.delete('/events/:id', [EventsController, 'destroy'])
        router.post('/cinemas', [CinemasController, 'store'])
        router.post('/rooms', [CinemasController, 'storeRoom'])
        router.post('/showtimes', [ShowtimesController, 'store'])
        router.post('/tickets/validate', [AdminController, 'validateTicket'])
        router.post('/catalog/sync', [AdminController, 'syncCatalog'])
        router.get('/coupons', [AdminController, 'coupons'])
        router.post('/coupons', [AdminController, 'storeCoupon'])
        router.put('/coupons/:id', [AdminController, 'updateCoupon'])
        router.delete('/coupons/:id', [AdminController, 'destroyCoupon'])
      })
      .prefix('/admin')
      .use([middleware.auth(), middleware.admin()])
  })
  .prefix('/api/v1')
