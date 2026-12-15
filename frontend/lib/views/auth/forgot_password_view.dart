import 'package:flutter/material.dart';

import '../../components/common/app_primary_button.dart';
import '../../components/common/app_text_input.dart';
import '../../components/common/cinehub_logo.dart';
import '../../core/app_scope.dart';
import '../../core/theme/app_theme.dart';
import '../../core/network/api_client.dart';

class ForgotPasswordView extends StatefulWidget {
  const ForgotPasswordView({super.key});

  @override
  State<ForgotPasswordView> createState() => _ForgotPasswordViewState();
}

class _ForgotPasswordViewState extends State<ForgotPasswordView> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  bool _loading = false;
  bool _sent = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await AppScope.of(context).authService.requestPasswordReset(_emailController.text);
      if (mounted) setState(() => _sent = true);
    } on ApiException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Recuperar contraseña')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Form(
              key: _formKey,
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                const Center(child: CineHubLogo(large: true)),
                const SizedBox(height: AppSpacing.lg),
                Text(_sent ? 'Revisa tu correo para continuar.' : 'Escribe el correo de tu cuenta y te enviaremos instrucciones.', textAlign: TextAlign.center, style: theme.textTheme.bodyMedium),
                const SizedBox(height: AppSpacing.lg),
                if (!_sent) ...[
                  AppTextInput(controller: _emailController, label: 'Correo electrónico', prefixIcon: Icons.email_outlined, keyboardType: TextInputType.emailAddress, validator: (v) => v == null || !v.contains('@') ? 'Correo inválido' : null),
                  const SizedBox(height: AppSpacing.lg),
                  AppPrimaryButton(label: 'Enviar instrucciones', isLoading: _loading, onPressed: _submit),
                ],
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
