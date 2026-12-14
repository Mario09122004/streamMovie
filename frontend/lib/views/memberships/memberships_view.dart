import 'package:flutter/material.dart';

import '../../components/booking/payment_dialog.dart';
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

/// Catálogo de membresías disponibles para suscribirse.
/// Cuando [allowExtension] es true, se permite suscribirse a un nuevo plan
/// aunque ya exista una membresía activa (para ampliar/renovar).
class MembershipsView extends StatefulWidget {
  final bool allowExtension;

  const MembershipsView({super.key, this.allowExtension = false});

  @override
  State<MembershipsView> createState() => _MembershipsViewState();
}

class _MembershipsViewState extends State<MembershipsView> {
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
        _controller.loadMemberships();
        _controller.loadMyMemberships();
      });
    }
  }

  /// Muestra el pago simulado y, si se acepta, suscribe o extiende la membresía.
  Future<bool> _payThenAction(int membershipId, bool isExtension) async {
    final plan = _controller.memberships.firstWhere((m) => m.id == membershipId);
    final paid = await PaymentDialog.show(
      context,
      seatCodes: const [],
      total: plan.price,
      snackLines: [
        isExtension ? 'Ampliación de membresía' : 'Nueva membresía',
        plan.name,
      ],
    );
    if (!paid || !mounted) return false;
    final ok = isExtension
        ? await _controller.extendMembership(membershipId)
        : await _controller.subscribe(membershipId);
    if (ok && !isExtension && mounted) {
      Navigator.of(context).pop();
    }
    return ok;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = _controller;

    return ListenableBuilder(
      listenable: c,
      builder: (context, _) => AuthenticatedPageScaffold(
        activeTab: 4,
        mobileTitle: widget.allowExtension ? 'Ampliar membresía' : 'Membresías',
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
                      Text(
                        widget.allowExtension ? 'Ampliar membresía' : 'Membresías CineHUB',
                        style: theme.textTheme.headlineMedium,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 8),
                      Text(
                        'Elige el plan que mejor se adapte a ti y obtén descuentos en boletos y dulcería.',
                        style: TextStyle(fontSize: 16, color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: 24),
                      if (c.errorMessage != null) ErrorStateBox(message: c.errorMessage!),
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
                      if (!c.isLoading && c.memberships.isEmpty)
                        const ErrorStateBox(message: 'No hay membresías disponibles.'),
                      if (!c.isLoading && c.memberships.isNotEmpty) ...[
                        const Text(
                          'Planes disponibles',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 12),
                        ...c.memberships.map(
                          (m) => _MembershipCard(
                            membership: m,
                            controller: c,
                            allowExtension: widget.allowExtension,
                            onPay: (id, isExtension) => _payThenAction(id, isExtension),
                          ),
                        ),
                        const SizedBox(height: 24),
                        const Text(
                          'Tu membresía actual',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 12),
                        if (c.hasActiveMembership) _ActiveMembershipCard(c.activeMembership!),
                        if (!c.hasActiveMembership && c.myMemberships.isNotEmpty)
                          ...c.myMemberships.map((m) => _InactiveMembershipCard(m)),
                        if (!c.hasActiveMembership && c.myMemberships.isEmpty)
                          const Text('No tienes una membresía activa.'),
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

class _MembershipCard extends StatelessWidget {
  const _MembershipCard({
    required this.membership,
    required this.controller,
    this.allowExtension = false,
    required this.onPay,
  });

  final MembershipModel membership;
  final MembershipController controller;
  final bool allowExtension;
  final Future<bool> Function(int membershipId, bool isExtension) onPay;

  @override
  Widget build(BuildContext context) {
    final alreadyHasActive = controller.hasActiveMembership;
    final currentPlanId = alreadyHasActive ? controller.activeMembership!.membership.id : null;
    final isSamePlan = alreadyHasActive && currentPlanId == membership.id;
    final canPress =
        (allowExtension || controller.canSubscribe) &&
        !controller.isSubscribing &&
        !isSamePlan;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        membership.name,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        membership.description,
                        style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      membership.priceLabel,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.deepPurple,
                      ),
                    ),
                    Text(
                      membership.durationLabel,
                      style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 6,
              children: membership.benefits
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
            const SizedBox(height: 16),
            Row(
              children: [
                Text(
                  '${membership.discountLabel} en boletos y dulcería',
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                ),
                const Spacer(),
                AppPrimaryButton(
                  onPressed: canPress
                      ? () async {
                          await onPay(membership.id, allowExtension);
                        }
                      : null,
                  label: isSamePlan
                      ? 'Ya tienes este plan'
                      : alreadyHasActive
                          ? (allowExtension ? 'Ampliar a este plan' : 'Ya tienes membresía activa')
                          : (controller.isSubscribing ? 'Procesando...' : 'Suscribirme'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ActiveMembershipCard extends StatelessWidget {
  const _ActiveMembershipCard(this.membership);

  final UserMembershipModel membership;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.green.shade50,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.green),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    membership.membership.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Vigente hasta ${membership.expiresLabel}',
                    style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
            Text(
              membership.membership.discountLabel,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InactiveMembershipCard extends StatelessWidget {
  const _InactiveMembershipCard(this.membership);

  final UserMembershipModel membership;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const Icon(Icons.event_busy, color: Colors.orange),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    membership.membership.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Estado: ${membership.statusLabel}',
                    style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
