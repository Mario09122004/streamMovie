/*
|--------------------------------------------------------------------------
| Routes file
|--------------------------------------------------------------------------
|
| The routes file is used for defining the HTTP routes.
|
*/

import router from '@adonisjs/core/services/router'
// import { middleware } from '#start/kernel'

// const AuthController = () => import('#controllers/auth_controller')
// const UsersController = () => import('#controllers/users_controller')
// const MoviesController = () => import('#controllers/movies_controller')
// const EventsController = () => import('#controllers/events_controller')
// const CinemasController = () => import('#controllers/cinemas_controller')
// const ShowtimesController = () => import('#controllers/showtimes_controller')
// const FavoritesController = () => import('#controllers/favorites_controller')
// const ReviewsController = () => import('#controllers/reviews_controller')
// const ReservationsController = () => import('#controllers/reservations_controller')

router
  .group(() => {
    router.get('/health', async () => {
      return {
        status: 'ok',
        service: 'movies-app-api',
        timestamp: new Date().toISOString(),
      }
    })

    /*
    |--------------------------------------------------------------------------
    | Auth (/api/v1/auth)
    |--------------------------------------------------------------------------
    | router.group(() => {
    |   router.post('/register', [AuthController, 'register'])
    |   router.post('/login', [AuthController, 'login'])
    |   router.post('/logout', [AuthController, 'logout']).use(middleware.auth())
    | }).prefix('/auth')
    */

    /*
    |--------------------------------------------------------------------------
    | Users (/api/v1/users)
    |--------------------------------------------------------------------------
    | router.group(() => {
    |   router.get('/me', [UsersController, 'me'])
    |   router.put('/me', [UsersController, 'updateMe'])
    | }).prefix('/users').use(middleware.auth())
    */

    /*
    |--------------------------------------------------------------------------
    | Movies (/api/v1/movies)
    |--------------------------------------------------------------------------
    | router.group(() => {
    |   router.get('/', [MoviesController, 'index'])
    |   router.get('/upcoming', [MoviesController, 'upcoming'])
    |   router.get('/search', [MoviesController, 'search'])
    |   router.get('/:id', [MoviesController, 'show'])
    | }).prefix('/movies')
    */

    /*
    |--------------------------------------------------------------------------
    | Genres (/api/v1/genres)
    |--------------------------------------------------------------------------
    | router.group(() => {
    |   router.get('/', [MoviesController, 'genres'])
    | }).prefix('/genres')
    */

    /*
    |--------------------------------------------------------------------------
    | Events (/api/v1/events)
    |--------------------------------------------------------------------------
    | router.group(() => {
    |   router.get('/', [EventsController, 'index'])
    |   router.get('/:id', [EventsController, 'show'])
    | }).prefix('/events')
    */

    /*
    |--------------------------------------------------------------------------
    | Cinemas (/api/v1/cinemas)
    |--------------------------------------------------------------------------
    | router.group(() => {
    |   router.get('/', [CinemasController, 'index'])
    |   router.get('/:id', [CinemasController, 'show'])
    | }).prefix('/cinemas')
    */

    /*
    |--------------------------------------------------------------------------
    | Showtimes (/api/v1/showtimes)
    |--------------------------------------------------------------------------
    | router.group(() => {
    |   router.get('/', [ShowtimesController, 'index'])
    |   router.get('/:id', [ShowtimesController, 'show'])
    | }).prefix('/showtimes')
    */

    /*
    |--------------------------------------------------------------------------
    | Favorites (/api/v1/favorites)
    |--------------------------------------------------------------------------
    | router.group(() => {
    |   router.get('/', [FavoritesController, 'index'])
    |   router.post('/', [FavoritesController, 'store'])
    |   router.delete('/:movieId', [FavoritesController, 'destroy'])
    | }).prefix('/favorites').use(middleware.auth())
    */

    /*
    |--------------------------------------------------------------------------
    | Reviews (/api/v1/reviews)
    |--------------------------------------------------------------------------
    | router.group(() => {
    |   router.get('/', [ReviewsController, 'index'])
    |   router.post('/', [ReviewsController, 'store']).use(middleware.auth())
    |   router.delete('/:id', [ReviewsController, 'destroy']).use(middleware.auth())
    | }).prefix('/reviews')
    */

    /*
    |--------------------------------------------------------------------------
    | Reservations (/api/v1/reservations)
    |--------------------------------------------------------------------------
    | router.group(() => {
    |   router.post('/', [ReservationsController, 'store'])
    |   router.get('/me', [ReservationsController, 'myReservations'])
    | }).prefix('/reservations').use(middleware.auth())
    */
  })
  .prefix('/api/v1')
