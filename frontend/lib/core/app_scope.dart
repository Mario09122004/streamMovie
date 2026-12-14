import 'package:flutter/material.dart';

import '../controllers/admin_controller.dart';
import '../controllers/auth_controller.dart';
import '../controllers/booking_controller.dart';
import '../controllers/events_controller.dart';
import '../controllers/favorites_controller.dart';
import '../controllers/membership_controller.dart';
import '../controllers/movie_detail_controller.dart';
import '../controllers/movies_controller.dart';
import '../controllers/navigation_controller.dart';
import '../controllers/notifications_controller.dart';
import '../controllers/profile_controller.dart';
import '../services/admin_service.dart';
import '../services/auth_service.dart';
import '../services/bookings_service.dart';
import '../services/events_service.dart';
import '../services/membership_service.dart';
import '../services/movies_service.dart';
import '../services/plans_service.dart';
import 'network/api_client.dart';

class AppDependencies {
  AppDependencies() {
    apiClient = ApiClient();
    authService = AuthService(apiClient);
    moviesService = MoviesService(apiClient);
    eventsService = EventsService(apiClient);
    bookingsService = BookingsService(apiClient);
    adminService = AdminService(apiClient);
    plansService = PlansService(apiClient);
    membershipService = MembershipService(apiClient);

    authController = AuthController(authService, moviesService);
    moviesController = MoviesController(moviesService);
    favoritesController = FavoritesController(
      bookingsService,
      moviesService,
      onFavoritesChanged: () => moviesController.fetchRecommendations(),
    );
    bookingController = BookingController(bookingsService);
    eventsController = EventsController(eventsService);
    profileController = ProfileController(bookingsService);
    notificationsController = NotificationsController(bookingsService);
    adminController = AdminController(adminService, moviesService);
    membershipController = MembershipController(membershipService);
    navigationController = NavigationController();
    apiClient.onSessionExpired = authController.expireSession;
  }

  late final ApiClient apiClient;
  late final AuthService authService;
  late final MoviesService moviesService;
  late final EventsService eventsService;
  late final BookingsService bookingsService;
  late final AdminService adminService;
  late final PlansService plansService;
  late final MembershipService membershipService;

  late final AuthController authController;
  late MoviesController moviesController;
  late final FavoritesController favoritesController;
  late BookingController bookingController;
  late EventsController eventsController;
  late ProfileController profileController;
  late final NotificationsController notificationsController;
  late AdminController adminController;
  late final MembershipController membershipController;
  late final NavigationController navigationController;

  /// Controladores con datos del usuario: se recrean al cerrar sesión.
  void resetSession() {
    moviesController = MoviesController(moviesService);
    bookingController = BookingController(bookingsService);
    eventsController = EventsController(eventsService);
    profileController = ProfileController(bookingsService);
    adminController = AdminController(adminService, moviesService);
  }

  MovieDetailController createMovieDetailController() =>
      MovieDetailController(moviesService, authController.user?.id);

  void navigateToSection(
    BuildContext context,
    int index, {
    bool focusSearch = false,
  }) {
    navigationController.selectTab(index, focusSearch: focusSearch);
    Navigator.of(context).popUntil((route) => route.isFirst);
    if (index == 4) {
      profileController.loadProfileData();
      notificationsController.loadNotifications();
      favoritesController.loadFavorites();
    } else if (index == 3) {
      moviesController.fetchRecommendations();
    }
  }

  void dispose() {
    authController.dispose();
    moviesController.dispose();
    favoritesController.dispose();
    bookingController.dispose();
    eventsController.dispose();
    profileController.dispose();
    notificationsController.dispose();
    adminController.dispose();
    membershipController.dispose();
    navigationController.dispose();
  }
}

class AppScope extends InheritedWidget {
  const AppScope({
    super.key,
    required this.deps,
    required super.child,
  });

  final AppDependencies deps;

  static AppDependencies of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope not found in widget tree');
    return scope!.deps;
  }

  @override
  bool updateShouldNotify(AppScope oldWidget) => deps != oldWidget.deps;
}

