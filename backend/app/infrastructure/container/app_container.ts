import { LucidUserRepository } from '#infrastructure/database/lucid/repositories/lucid_user_repository'
import { LucidMovieRepository } from '#infrastructure/database/lucid/repositories/lucid_movie_repository'
import { LucidShowtimeRepository } from '#infrastructure/database/lucid/repositories/lucid_showtime_repository'
import { LucidReservationRepository } from '#infrastructure/database/lucid/repositories/lucid_reservation_repository'
import { LucidEventRepository } from '#infrastructure/database/lucid/repositories/lucid_event_repository'
import { LucidSocialRepository } from '#infrastructure/database/lucid/repositories/lucid_social_repository'
import { LucidMembershipRepository } from '#infrastructure/database/lucid/repositories/lucid_membership_repository'
import { AdonisPasswordHasher } from '#infrastructure/security/adonis_password_hasher'
import { AdonisTokenIssuer } from '#infrastructure/security/adonis_token_issuer'
import { TmdbCatalogAdapter } from '#infrastructure/external/tmdb/tmdb_catalog_adapter'
import { FallbackCatalogAdapter } from '#infrastructure/external/tmdb/fallback_catalog_adapter'
import { ResilientCatalogAdapter } from '#infrastructure/external/tmdb/resilient_catalog_adapter'
import { OperationsSeeder } from '#infrastructure/bootstrap/operations_seeder'
import { AutoBootstrapService } from '#infrastructure/bootstrap/auto_bootstrap_service'
import { RegisterUserUseCase } from '#core/application/use_cases/register_user_use_case'
import { LoginUserUseCase } from '#core/application/use_cases/login_user_use_case'
import {
  RequestPasswordResetUseCase,
  ResetPasswordUseCase,
} from '#core/application/use_cases/password_recovery_use_cases'
import { LogoutUserUseCase } from '#core/application/use_cases/logout_user_use_case'
import {
  GetProfileUseCase,
  UpdateProfileUseCase,
} from '#core/application/use_cases/user_profile_use_cases'
import {
  ListGenresUseCase,
  ListMoviesUseCase,
  ListUpcomingMoviesUseCase,
} from '#core/application/use_cases/list_movies_use_case'
import {
  GetMovieDetailsUseCase,
  ListRecommendationsUseCase,
} from '#core/application/use_cases/get_movie_details_use_case'
import {
  CancelReservationUseCase,
  CreateReservationUseCase,
  ListMyReservationsUseCase,
  ListSnacksUseCase,
  CreateSnackOrderUseCase,
} from '#core/application/use_cases/create_reservation_use_case'
import {
  AddFavoriteUseCase,
  ListFavoritesUseCase,
  RemoveFavoriteUseCase,
} from '#core/application/use_cases/toggle_favorite_use_case'
import {
  CreateReviewUseCase,
  DeleteReviewUseCase,
  ListReviewsUseCase,
  UpdateReviewUseCase,
} from '#core/application/use_cases/create_review_use_case'
import {
  CreateReminderUseCase,
  ListNotificationsUseCase,
  MarkAllNotificationsReadUseCase,
  MarkNotificationReadUseCase,
} from '#core/application/use_cases/notifications_use_cases'
import {
  CreateEventUseCase,
  DeleteEventUseCase,
  GetEventUseCase,
  ListEventsUseCase,
  UpdateEventUseCase,
} from '#core/application/use_cases/events_use_cases'
import {
  CreateCinemaUseCase,
  CreateRoomUseCase,
  CreateShowtimeUseCase,
  GetCinemaUseCase,
  GetShowtimeSeatsUseCase,
  ListCinemasUseCase,
  ListShowtimesUseCase,
} from '#core/application/use_cases/cinemas_showtimes_use_cases'
import {
  ImportTmdbMovieUseCase,
  ManageAdminCatalogUseCase,
  SearchTmdbUseCase,
} from '#core/application/use_cases/manage_admin_catalog_use_case'
import { ValidateTicketUseCase } from '#core/application/use_cases/validate_ticket_use_case'
import { LucidPlanRepository } from '#infrastructure/database/lucid/repositories/lucid_plan_repository'
import { ResendEmailSender } from '#infrastructure/external/resend/resend_email_sender'
import {
  CreatePlanUseCase,
  GetPlanUseCase,
  ListMyPlansUseCase,
  VotePlanUseCase,
} from '#core/application/use_cases/plans_use_cases'
import {
  ListMembershipsUseCase,
  ListMyMembershipsUseCase,
  SubscribeToMembershipUseCase,
  CancelMyMembershipUseCase,
  ExtendMembershipUseCase,
} from '#core/application/use_cases/membership_use_cases'

export class AppContainer {
  private readonly userRepo = new LucidUserRepository()
  private readonly movieRepo = new LucidMovieRepository()
  private readonly showtimeRepo = new LucidShowtimeRepository()
  private readonly reservationRepo = new LucidReservationRepository()
  private readonly eventRepo = new LucidEventRepository()
  private readonly socialRepo = new LucidSocialRepository()
  private readonly planRepo = new LucidPlanRepository()
  private readonly membershipRepo = new LucidMembershipRepository()
  private readonly hasher = new AdonisPasswordHasher()
  private readonly tokenIssuer = new AdonisTokenIssuer()
  private readonly catalogAdapter = new ResilientCatalogAdapter(
    new TmdbCatalogAdapter(),
    new FallbackCatalogAdapter()
  )

  readonly registerUser = new RegisterUserUseCase(this.userRepo, this.hasher, this.tokenIssuer)
  readonly loginUser = new LoginUserUseCase(this.userRepo, this.hasher, this.tokenIssuer)
  readonly requestPasswordReset = new RequestPasswordResetUseCase(this.userRepo, new ResendEmailSender())
  readonly resetPassword = new ResetPasswordUseCase(this.userRepo, this.hasher)
  readonly logoutUser = new LogoutUserUseCase(this.tokenIssuer)
  readonly getProfile = new GetProfileUseCase(this.userRepo)
  readonly updateProfile = new UpdateProfileUseCase(this.userRepo)
  readonly listMovies = new ListMoviesUseCase(this.movieRepo)
  readonly listUpcomingMovies = new ListUpcomingMoviesUseCase(this.movieRepo)
  readonly listGenres = new ListGenresUseCase(this.movieRepo)
  readonly getMovieDetails = new GetMovieDetailsUseCase(this.movieRepo, {
    ensureFreshWindow: (force) => this.ensureShowtimeWindow(force),
  })
  readonly listRecommendations = new ListRecommendationsUseCase(
    this.movieRepo,
    this.userRepo,
    this.socialRepo
  )
  readonly createReservation = new CreateReservationUseCase(
    this.reservationRepo,
    this.membershipRepo
  )
  readonly createSnackOrder = new CreateSnackOrderUseCase(
    this.reservationRepo,
    this.membershipRepo
  )
  readonly listSnacks = new ListSnacksUseCase(this.reservationRepo)
  readonly listMyReservations = new ListMyReservationsUseCase(this.reservationRepo)
  readonly cancelReservation = new CancelReservationUseCase(this.reservationRepo)
  readonly listFavorites = new ListFavoritesUseCase(this.socialRepo)
  readonly addFavorite = new AddFavoriteUseCase(this.socialRepo)
  readonly removeFavorite = new RemoveFavoriteUseCase(this.socialRepo)
  readonly listReviews = new ListReviewsUseCase(this.socialRepo)
  readonly createReview = new CreateReviewUseCase(this.socialRepo)
  readonly updateReview = new UpdateReviewUseCase(this.socialRepo)
  readonly deleteReview = new DeleteReviewUseCase(this.socialRepo)
  readonly listNotifications = new ListNotificationsUseCase(this.socialRepo)
  readonly markNotificationRead = new MarkNotificationReadUseCase(this.socialRepo)
  readonly markAllNotificationsRead = new MarkAllNotificationsReadUseCase(this.socialRepo)
  readonly createReminder = new CreateReminderUseCase(this.socialRepo)
  readonly listEvents = new ListEventsUseCase(this.eventRepo)
  readonly getEvent = new GetEventUseCase(this.eventRepo)
  readonly createEvent = new CreateEventUseCase(this.eventRepo, this.socialRepo)
  readonly updateEvent = new UpdateEventUseCase(this.eventRepo)
  readonly deleteEvent = new DeleteEventUseCase(this.eventRepo)
  readonly listCinemas = new ListCinemasUseCase(this.showtimeRepo)
  readonly getCinema = new GetCinemaUseCase(this.showtimeRepo)
  readonly createCinema = new CreateCinemaUseCase(this.showtimeRepo)
  readonly createRoom = new CreateRoomUseCase(this.showtimeRepo)
  readonly listShowtimes = new ListShowtimesUseCase(this.showtimeRepo, {
    ensureFreshWindow: (force) => this.ensureShowtimeWindow(force),
  })
  readonly getShowtimeSeats = new GetShowtimeSeatsUseCase(this.showtimeRepo)
  readonly createShowtime = new CreateShowtimeUseCase(this.showtimeRepo)
  readonly searchTmdb = new SearchTmdbUseCase(this.catalogAdapter)
  readonly importTmdbMovie = new ImportTmdbMovieUseCase(
    this.movieRepo,
    this.catalogAdapter,
    this.socialRepo,
    { ensureFreshWindow: (force) => this.ensureShowtimeWindow(force) }
  )
  readonly adminCatalog = new ManageAdminCatalogUseCase(this.movieRepo, this.socialRepo, {
    ensureFreshWindow: (force) => this.ensureShowtimeWindow(force),
  })
  readonly validateTicket = new ValidateTicketUseCase(this.reservationRepo)
  readonly listMyPlans = new ListMyPlansUseCase(this.planRepo)
  readonly createPlan = new CreatePlanUseCase(this.planRepo)
  readonly getPlan = new GetPlanUseCase(this.planRepo)
  readonly votePlan = new VotePlanUseCase(this.planRepo, this.socialRepo)
  readonly listMemberships = new ListMembershipsUseCase(this.membershipRepo)
  readonly listMyMemberships = new ListMyMembershipsUseCase(this.membershipRepo)
  readonly subscribeToMembership = new SubscribeToMembershipUseCase(
    this.membershipRepo
  )
  readonly cancelMyMembership = new CancelMyMembershipUseCase(this.membershipRepo)
  readonly extendMembership = new ExtendMembershipUseCase(this.membershipRepo)

  readonly bootstrapService = new AutoBootstrapService(
    this.userRepo,
    this.movieRepo,
    this.catalogAdapter,
    this.hasher,
    new OperationsSeeder(this.showtimeRepo, this.eventRepo, this.socialRepo)
  )

  private async ensureShowtimeWindow(force = false): Promise<void> {
    await this.bootstrapService.ensureShowtimeWindow(force)
  }
}

export const appContainer = new AppContainer()
