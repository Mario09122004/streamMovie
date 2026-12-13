import 'package:flutter/material.dart';

import '../../components/booking/booking_stepper_header.dart';
import '../../components/booking/snack_menu.dart';
import '../../components/common/app_primary_button.dart';
import '../../components/common/authenticated_page_scaffold.dart';
import '../../components/common/max_width_container.dart';
import '../../core/theme/app_theme.dart';
import '../../models/snack_model.dart';

/// Paso 2 de la compra de boletos. Devuelve `{id: cantidad}`, o null al regresar a los asientos.
class SnackStepView extends StatefulWidget {
  const SnackStepView({super.key, required this.snacks, required this.seatsTotal});

  final List<SnackModel> snacks;
  final double seatsTotal;

  @override
  State<SnackStepView> createState() => _SnackStepViewState();
}

class _SnackStepViewState extends State<SnackStepView> {
  final Map<int, int> _order = {};

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final total = widget.seatsTotal + snackTotal(widget.snacks, _order);
    return AuthenticatedPageScaffold(
      activeTab: 0,
      mobileTitle: 'Dulcería',
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: MaxWidthContainer(
          maxWidth: AppSpacing.maxNarrowWidth,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              BookingStepperHeader(
                currentStep: 2,
                backLabel: 'Cambiar asientos',
                onBack: () => Navigator.of(context).pop(),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text('¿Algo para la función?', style: theme.textTheme.headlineMedium),
              const SizedBox(height: AppSpacing.md),
              SnackMenu(snacks: widget.snacks, order: _order, onChanged: () => setState(() {})),
              const SizedBox(height: AppSpacing.lg),
              Text('Total: \$${total.toStringAsFixed(2)} MXN', style: theme.textTheme.titleLarge, textAlign: TextAlign.end),
              const SizedBox(height: AppSpacing.sm),
              AppPrimaryButton(
                label: _order.isEmpty ? 'Continuar sin dulcería' : 'Continuar al pago',
                icon: Icons.payment,
                onPressed: () => Navigator.of(context).pop(Map<int, int>.of(_order)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
