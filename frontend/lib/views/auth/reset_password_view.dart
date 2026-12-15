import 'package:flutter/material.dart';

import '../../components/common/app_primary_button.dart';
import '../../components/common/app_text_input.dart';
import '../../core/app_scope.dart';
import '../../core/network/api_client.dart';
import '../../core/theme/app_theme.dart';
import 'login_view.dart';

class ResetPasswordView extends StatefulWidget {
  const ResetPasswordView({super.key, this.token});

  final String? token;

  @override
  State<ResetPasswordView> createState() => _ResetPasswordViewState();
}

class _ResetPasswordViewState extends State<ResetPasswordView> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _tokenController;
  final _passwordController = TextEditingController();
  final _confirmationController = TextEditingController();
  bool _loading = false;
  bool _obscure = true;

  @override
  void initState() {
    super.initState();
    _tokenController = TextEditingController(text: widget.token ?? '');
  }

  @override
  void dispose() {
    _tokenController.dispose();
    _passwordController.dispose();
    _confirmationController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await AppScope.of(context).authService.resetPassword(token: _tokenController.text, password: _passwordController.text);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Contraseña actualizada correctamente.')));
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(builder: (_) => const LoginView()),
        (route) => false,
      );
    } on ApiException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nueva contraseña')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Form(
              key: _formKey,
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                AppTextInput(controller: _tokenController, label: 'Token de recuperación', prefixIcon: Icons.key_outlined, validator: (v) => v == null || v.trim().length < 32 ? 'Token inválido' : null),
                const SizedBox(height: AppSpacing.md),
                AppTextInput(controller: _passwordController, label: 'Nueva contraseña', prefixIcon: Icons.lock_outline, obscureText: _obscure, suffixIcon: IconButton(icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility), onPressed: () => setState(() => _obscure = !_obscure)), validator: (v) => v == null || v.length < 6 ? 'Mínimo 6 caracteres' : null),
                const SizedBox(height: AppSpacing.md),
                AppTextInput(controller: _confirmationController, label: 'Confirmar contraseña', prefixIcon: Icons.lock_outline, obscureText: true, validator: (v) => v != _passwordController.text ? 'Las contraseñas no coinciden' : null),
                const SizedBox(height: AppSpacing.lg),
                AppPrimaryButton(label: 'Guardar contraseña', isLoading: _loading, onPressed: _submit),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
