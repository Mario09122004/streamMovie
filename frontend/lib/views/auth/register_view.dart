import 'dart:ui';

import 'package:flutter/material.dart';

import '../../components/auth/movie_poster_wall_background.dart';
import '../../components/common/app_primary_button.dart';
import '../../components/common/app_text_input.dart';
import '../../components/common/cinehub_logo.dart';
import '../../core/app_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';

class RegisterView extends StatefulWidget {
  const RegisterView({super.key, this.preloadPosters = true});

  final bool preloadPosters;

  @override
  State<RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends State<RegisterView> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _obscure = true;
  bool _wallRequested = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_wallRequested) {
      _wallRequested = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final auth = AppScope.of(context).authController;
        auth.clearError();
        if (widget.preloadPosters) {
          auth.loadLoginPosterWall();
        }
      });
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final auth = AppScope.of(context).authController;
    final ok = await auth.register(
      fullName: _nameCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      password: _passCtrl.text,
      phone: _phoneCtrl.text.trim(),
    );
    if (!mounted) return;
    if (ok) {
      if (Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }
    } else {
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(content: Text(auth.errorMessage ?? 'No se pudo registrar.')),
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
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          title: const Text('Crear cuenta'),
          backgroundColor: AppColors.scrimTransparent,
          elevation: 0,
        ),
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
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.xl,
                  AppSpacing.xl * 2.5,
                  AppSpacing.xl,
                  AppSpacing.xl,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: ClipRRect(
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
                            BoxShadow(
                              color: AppColors.scrimMid,
                              blurRadius: 24,
                              offset: Offset(0, 10),
                            ),
                          ],
                        ),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const Center(child: CineHubLogo(large: true)),
                              const SizedBox(height: AppSpacing.sm),
                              Text(
                                'Únete a CineHUB',
                                style: theme.textTheme.titleLarge,
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              Text(
                                'Crea tu cuenta para reservar tus funciones favoritas',
                                style: theme.textTheme.bodyMedium,
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: AppSpacing.lg),
                              AppTextInput(
                                controller: _nameCtrl,
                                label: 'Nombre completo',
                                prefixIcon: Icons.person_outline,
                                onChanged: (_) => auth.clearError(),
                                validator: auth.validateFullName,
                              ),
                              const SizedBox(height: AppSpacing.md),
                              AppTextInput(
                                controller: _emailCtrl,
                                label: 'Correo electrónico',
                                prefixIcon: Icons.email_outlined,
                                keyboardType: TextInputType.emailAddress,
                                onChanged: (_) => auth.clearError(),
                                validator: auth.validateEmail,
                              ),
                              const SizedBox(height: AppSpacing.md),
                              AppTextInput(
                                controller: _phoneCtrl,
                                label: 'Teléfono (opcional)',
                                prefixIcon: Icons.phone_outlined,
                                keyboardType: TextInputType.phone,
                                onChanged: (_) => auth.clearError(),
                              ),
                              const SizedBox(height: AppSpacing.md),
                              AppTextInput(
                                controller: _passCtrl,
                                label: 'Contraseña (mínimo 6 caracteres)',
                                prefixIcon: Icons.lock_outline,
                                obscureText: _obscure,
                                textInputAction: TextInputAction.done,
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    _obscure ? Icons.visibility_off : Icons.visibility,
                                    size: 18,
                                  ),
                                  onPressed: () => setState(() => _obscure = !_obscure),
                                ),
                                onChanged: (_) => auth.clearError(),
                                onSubmitted: (_) => _submit(),
                                validator: auth.validatePassword,
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              Text(
                                'Se creará automáticamente con rol Usuario CineHUB',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: AppColors.textMuted,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              if (auth.errorMessage != null) ...[
                                const SizedBox(height: AppSpacing.md),
                                Container(
                                  padding: const EdgeInsets.all(AppSpacing.sm),
                                  decoration: BoxDecoration(
                                    color: AppColors.error.withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                                    border: Border.all(color: AppColors.error),
                                  ),
                                  child: Text(
                                    auth.errorMessage!,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: AppColors.error,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ],
                              const SizedBox(height: AppSpacing.lg),
                              AppPrimaryButton(
                                label: 'Registrarme',
                                isLoading: auth.isLoading,
                                onPressed: _submit,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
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
