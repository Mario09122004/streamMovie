import 'package:flutter/material.dart';

import '../../components/common/app_primary_button.dart';
import '../../components/common/authenticated_page_scaffold.dart';
import '../../components/common/error_state_box.dart';
import '../../components/common/loading_indicator.dart';
import '../../components/common/max_width_container.dart';
import '../../controllers/membership_controller.dart';
import '../../core/app_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../models/membership_model.dart';
import '../memberships/memberships_view.dart';

/// Detalle de la membresía activa del usuario y opción de cancelarla.
class MyMembershipView extends StatefulWidget {
  const MyMembershipView({super.key});

  @override
  State<MyMembershipView> createState() => _MyMembershipViewState();
}

class _MyMembershipViewState extends State<MyMembershipView> {
  late final MembershipController _controller;
  bool _loaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _controller = AppScope.of(context).membershipController;
    if (!_loaded) {
      _loaded = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _controller.loadMyMemberships();
      });
    }
  }

  Future<void> _openExtension() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const MembershipsView(allowExtension: true),
      ),
    );
    if (!mounted) return;
    _controller.loadMyMemberships();
  }

  Future<void> _openCatalog() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const MembershipsView(),
      ),
    );
    if (!mounted) return;
    _controller.loadMyMemberships();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = AppScope.of(context).membershipController;

    return ListenableBuilder(
      listenable: c,
      builder: (context, _) => AuthenticatedPageScaffold(
        activeTab: 4,
        mobileTitle: 'Mi membresía',
        body: SingleChildScrollView(
          child: MaxWidthContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.lg, AppSpacing.xl, AppSpacing.md),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextButton.icon(
                        onPressed: () => Navigator.of(context).maybePop(),
                        icon: const Icon(Icons.arrow_back_rounded, size: 17),
                        label: const Text('Volver'),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Text('Mi membresía', style: theme.textTheme.headlineMedium),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (c.errorMessage != null)
                        ErrorStateBox(message: c.errorMessage!),
                      if (c.successMessage != null)
                        Container(
                          margin: const EdgeInsets.only(bottom: 16),
                          padding: const EdgeInsets.all(12),
                          color: Colors.green.shade50,
                          child: Text(
                            c.successMessage!,
                            style: const TextStyle(color: Colors.green),
                          ),
                        ),
                      if (c.isLoading) const LoadingIndicator(),
                      if (!c.isLoading && !c.hasActiveMembership) ...[
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(AppSpacing.xl),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.card_membership_outlined,
                                  size: 56,
                                  color: AppColors.primary,
                                ),
                                const SizedBox(height: AppSpacing.lg),
                                Text(
                                  'Sin membresía activa',
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textPrimary,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: AppSpacing.sm),
                                Text(
                                  'Consigue descuentos en boletos y dulcería suscribiéndote a un plan.',
                                  style: TextStyle(
                                    fontSize: 15,
                                    color: AppColors.textSecondary,
                                    height: 1.4,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: AppSpacing.lg),
                                AppPrimaryButton(
                                  onPressed: c.isSubscribing ? null : _openCatalog,
                                  label: 'Ver planes de membresía',
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                      if (!c.isLoading && c.hasActiveMembership) ...[
                        _MembershipDetailCard(c.activeMembership!),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: AppPrimaryButton(
                                onPressed: c.isSubscribing ? null : c.cancelMyMembership,
                                label: c.isSubscribing ? 'Procesando...' : 'Cancelar membresía',
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: c.isSubscribing ? null : _openExtension,
                                icon: const Icon(Icons.add_circle_outline, size: 16),
                                label: const Text('Ampliar'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MembershipDetailCard extends StatelessWidget {
  const _MembershipDetailCard(this.membership);

  final UserMembershipModel membership;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.card_membership, color: Colors.deepPurple),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        membership.membership.name,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        membership.membership.description,
                        style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      membership.statusLabel,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: membership.isActive ? Colors.green : Colors.grey,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            _InfoRow(label: 'Descuento', value: membership.membership.discountLabel),
            _InfoRow(label: 'Duración', value: membership.membership.durationLabel),
            _InfoRow(label: 'Inicia', value: membership.startsAt),
            _InfoRow(label: 'Vence', value: membership.expiresLabel),
            const SizedBox(height: 12),
            const Divider(),
            const SizedBox(height: 8),
            Text(
              'Beneficios:',
              style: TextStyle(fontSize: 14, color: Colors.grey[600]),
            ),
            const SizedBox(height: 4),
            Wrap(
              spacing: 6,
              children: membership.membership.benefits
                  .map(
                    (b) => Chip(
                      label: Text(
                        b.replaceAll('_', ' ').toUpperCase(),
                        style: const TextStyle(fontSize: 10),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: TextStyle(fontSize: 14, color: Colors.grey[600]),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}
