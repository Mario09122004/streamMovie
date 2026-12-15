import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../components/auth/movie_poster_wall_background.dart';
import '../../components/common/app_primary_button.dart';
import '../../components/common/app_text_input.dart';
import '../../components/common/cinehub_logo.dart';
import '../../core/app_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import 'register_view.dart';
import 'forgot_password_view.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key, this.preloadPosters = true});

  final bool preloadPosters;

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _obscure = true;
  bool _wallRequested = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_wallRequested && widget.preloadPosters) {
      _wallRequested = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) AppScope.of(context).authController.loadLoginPosterWall();
      });
    }
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final auth = AppScope.of(context).authController;
    final ok = await auth.login(_emailCtrl.text.trim(), _passCtrl.text);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(auth.errorMessage ?? 'Credenciales inválidas.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final auth = AppScope.of(context).authController;

    return ListenableBuilder(
      listenable: auth,
      builder: (context, _) => Scaffold(
        body: Stack(
          fit: StackFit.expand,
          children: [
            Positioned.fill(
              child: MoviePosterWallBackground(posterUrls: auth.loginWallPosters),
            ),
            Positioned.fill(
              child: Container(
                decoration: const BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment.center,
                    radius: 1.15,
                    colors: [AppColors.wallOverlayCenter, AppColors.wallOverlayEdge],
                  ),
                ),
              ),
            ),
            Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 400),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                          child: Container(
                            padding: const EdgeInsets.all(AppSpacing.xl),
                            decoration: BoxDecoration(
                              color: AppColors.glassFill,
                              borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                              border: Border.all(color: AppColors.border),
                              boxShadow: const [
                                BoxShadow(color: AppColors.scrimMid, blurRadius: 24, offset: Offset(0, 10)),
                              ],
                            ),
                            child: Form(
                              key: _formKey,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  const Center(child: CineHubLogo(large: true)),
                                  const SizedBox(height: AppSpacing.xs),
                                  Text('Inicia sesión para explorar la cartelera', style: theme.textTheme.bodyMedium, textAlign: TextAlign.center),
                                  const SizedBox(height: AppSpacing.xl),
                                  AppTextInput(
                                    controller: _emailCtrl,
                                    label: 'Correo electrónico',
                                    prefixIcon: Icons.email_outlined,
                                    keyboardType: TextInputType.emailAddress,
                                    validator: (v) => (v == null || !v.contains('@')) ? 'Correo inválido' : null,
                                  ),
                                  const SizedBox(height: AppSpacing.md),
                                  AppTextInput(
                                    controller: _passCtrl,
                                    label: 'Contraseña',
                                    prefixIcon: Icons.lock_outline,
                                    obscureText: _obscure,
                                    suffixIcon: IconButton(
                                      icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility, size: 18),
                                      onPressed: () => setState(() => _obscure = !_obscure),
                                    ),
                                    onSubmitted: (_) => _submit(),
                                    validator: (v) => (v == null || v.isEmpty) ? 'Ingresa tu contraseña' : null,
                                  ),
                                  const SizedBox(height: AppSpacing.lg),
                                  AppPrimaryButton(label: 'Iniciar sesión', isLoading: auth.isLoading, onPressed: _submit),
                                  const SizedBox(height: AppSpacing.sm),
                                  TextButton(
                                    onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const ForgotPasswordView())),
                                    child: const Text('¿Olvidaste tu contraseña?'),
                                  ),
                                  const SizedBox(height: AppSpacing.xs),
                                  TextButton(
                                    onPressed: () => Navigator.of(context).push(
                                      MaterialPageRoute<void>(builder: (_) => const RegisterView()),
                                    ),
                                    child: const Text('¿No tienes cuenta? Regístrate'),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      // Solo en depuración: nunca en un build publicado.
                      if (kDebugMode) ...[
                        const SizedBox(height: AppSpacing.lg),
                        Text(
                          '* Cuentas de evaluación en BD: admin@moviesapp.com y usuario@moviesapp.com (Clave: Movies2026!)',
                          style: theme.textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
