import 'package:flutter/material.dart';

import 'components/common/error_state_box.dart';
import 'components/common/loading_indicator.dart';
import 'core/app_scope.dart';
import 'core/theme/app_theme.dart';
import 'views/auth/login_view.dart';
import 'views/auth/reset_password_view.dart';
import 'views/home/main_shell_view.dart';
import 'views/movies/movie_detail_view.dart';
import 'views/plans/plan_view.dart';

void main() {
  runApp(const MoviesApp());
}

class MoviesApp extends StatefulWidget {
  const MoviesApp({super.key, this.skipSessionRestore = false});

  final bool skipSessionRestore;

  @override
  State<MoviesApp> createState() => _MoviesAppState();
}

class _MoviesAppState extends State<MoviesApp> {
  late final AppDependencies _deps;
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();
  final GlobalKey<ScaffoldMessengerState> _messengerKey =
      GlobalKey<ScaffoldMessengerState>();
  bool _wasAuthenticated = false;
  // Enlace de invitación (?plan=CÓDIGO): se abre al haber sesión.
  String? _pendingPlan = Uri.base.queryParameters['plan'];
  int? _pendingMovie = int.tryParse(Uri.base.queryParameters['movie'] ?? '');
  final String? _resetToken = Uri.base.queryParameters['resetToken'];

  @override
  void initState() {
    super.initState();
    _deps = AppDependencies();
    _deps.authController.addListener(_onAuthStateChanged);
    _deps.favoritesController.onError = (message) => _messengerKey.currentState
        ?.showSnackBar(SnackBar(content: Text(message)));
    if (!widget.skipSessionRestore) {
      _deps.authController.restoreSession();
    }
  }

  void _onAuthStateChanged() {
    final isAuth = _deps.authController.isAuthenticated;
    if (_wasAuthenticated != isAuth) {
      _messengerKey.currentState?.clearSnackBars();
      _navigatorKey.currentState?.popUntil((route) => route.isFirst);
    }
    if (_wasAuthenticated && !isAuth) {
      _deps.favoritesController.clear();
      _deps.notificationsController.clear();
      _deps.navigationController.reset();
      _deps.resetSession();
    }
    _wasAuthenticated = isAuth;

    final code = _pendingPlan;
    if (isAuth && code != null) {
      _pendingPlan = null;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _navigatorKey.currentState?.push(
          MaterialPageRoute<void>(builder: (_) => PlanView(code: code)),
        );
      });
    }
    final movieId = _pendingMovie;
    if (isAuth && movieId != null) {
      _pendingMovie = null;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _navigatorKey.currentState?.push(
          MaterialPageRoute<void>(builder: (_) => MovieDetailView(movieId: movieId)),
        );
      });
    }
  }

  @override
  void dispose() {
    _deps.authController.removeListener(_onAuthStateChanged);
    _deps.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      deps: _deps,
      child: MaterialApp(
        navigatorKey: _navigatorKey,
        scaffoldMessengerKey: _messengerKey,
        title: 'CineHUB',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.dark,
        home: ListenableBuilder(
          listenable: _deps.authController,
          builder: (context, _) {
            if (!widget.skipSessionRestore &&
                _deps.authController.isInitializing) {
              return const Scaffold(
                body: LoadingIndicator(message: 'Iniciando CineHUB...'),
              );
            }
            if (_deps.authController.restoreFailed) {
              return Scaffold(
                body: ErrorStateBox(
                  message: 'No se pudo conectar. Tu sesión sigue guardada.',
                  onRetry: _deps.authController.restoreSession,
                ),
              );
            }
            return _deps.authController.isAuthenticated
                ? const MainShellView()
                : _resetToken != null && _resetToken.isNotEmpty
                    ? ResetPasswordView(token: _resetToken)
                : LoginView(preloadPosters: !widget.skipSessionRestore);
          },
        ),
      ),
    );
  }
}
