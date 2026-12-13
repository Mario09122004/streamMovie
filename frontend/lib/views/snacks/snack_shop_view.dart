import 'package:flutter/material.dart';

import '../../components/booking/payment_dialog.dart';
import '../../components/booking/snack_menu.dart';
import '../../components/common/app_primary_button.dart';
import '../../components/common/error_state_box.dart';
import '../../components/common/loading_indicator.dart';
import '../../components/common/max_width_container.dart';
import '../../components/reservations/ticket_pass_dialogs.dart';
import '../../core/app_scope.dart';
import '../../core/network/api_client.dart';
import '../../core/theme/app_theme.dart';
import '../../models/cinema_model.dart';
import '../../models/snack_model.dart';
import '../reservations/my_reservations_view.dart';

/// Sección Dulcería: comprar para llevar, sin boleto.
class SnackShopView extends StatefulWidget {
  const SnackShopView({super.key});

  @override
  State<SnackShopView> createState() => _SnackShopViewState();
}

class _SnackShopViewState extends State<SnackShopView> {
  final Map<int, int> _order = {};
  List<SnackModel>? _snacks;
  List<CinemaModel> _cinemas = const [];
  int? _cinemaId;
  String? _error;
  bool _loaded = false;
  bool _isBuying = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loaded) return;
    _loaded = true;
    _load();
  }

  Future<void> _load() async {
    final deps = AppScope.of(context);
    setState(() => _error = null);
    try {
      final (snacks, cinemas) =
          await (deps.bookingsService.getSnacks(), deps.eventsService.getCinemas()).wait;
      if (!mounted) return;
      setState(() {
        _snacks = snacks;
        _cinemas = cinemas;
      });
    } catch (_) {
      if (mounted) setState(() => _error = 'No se pudo cargar la dulcería.');
    }
  }

  Future<void> _buy() async {
    if (_isBuying) return;
    setState(() => _isBuying = true);
    final deps = AppScope.of(context);
    try {
      final paid = await PaymentDialog.show(
        context,
        seatCodes: const [],
        snackLines: snackLines(_snacks!, _order),
        total: snackTotal(_snacks!, _order),
      );
      if (!paid || !mounted) return;
      final created = await deps.bookingsService.createSnackOrder(_cinemaId!, _order);
      if (!mounted) return;
      setState(_order.clear);
      deps.notificationsController.loadNotifications();
      final action = await ReservationConfirmedDialog.show(context, created);
      if (!mounted || action != 'tickets') return;
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const MyReservationsView()));
    } on ApiException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    } finally {
      if (mounted) setState(() => _isBuying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final snacks = _snacks;
    if (_error != null) return ErrorStateBox(message: _error!, onRetry: _load);
    if (snacks == null) return const LoadingIndicator(message: 'Cargando dulcería...');
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: MaxWidthContainer(
        maxWidth: AppSpacing.maxNarrowWidth,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Dulcería', style: theme.textTheme.headlineMedium),
            Text('Compra para llevar y recoge en tu sucursal. No necesitas boleto.', style: theme.textTheme.bodyMedium),
            const SizedBox(height: AppSpacing.md),
            DropdownButtonFormField<int>(
              initialValue: _cinemaId,
              isExpanded: true,
              decoration: const InputDecoration(labelText: '¿Dónde lo recoges?'),
              items: [
                for (final cinema in _cinemas) DropdownMenuItem(value: cinema.id, child: Text(cinema.name)),
              ],
              onChanged: (id) => setState(() => _cinemaId = id),
            ),
            const SizedBox(height: AppSpacing.md),
            SnackMenu(snacks: snacks, order: _order, onChanged: () => setState(() {})),
            const SizedBox(height: AppSpacing.lg),
            Text('Total: \$${snackTotal(snacks, _order).toStringAsFixed(2)} MXN', style: theme.textTheme.titleLarge, textAlign: TextAlign.end),
            const SizedBox(height: AppSpacing.sm),
            AppPrimaryButton(
              label: _cinemaId == null ? 'Elige una sucursal' : 'Continuar al pago',
              icon: Icons.payment,
              isLoading: _isBuying,
              onPressed: _order.isEmpty || _cinemaId == null ? null : _buy,
            ),
          ],
        ),
      ),
    );
  }
}
