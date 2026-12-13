import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../components/common/authenticated_page_scaffold.dart';
import '../../components/common/error_state_box.dart';
import '../../components/common/loading_indicator.dart';
import '../../components/common/max_width_container.dart';
import '../../core/app_scope.dart';
import '../../core/network/api_client.dart';
import '../../core/theme/app_theme.dart';
import '../../models/plan_model.dart';
import '../../services/plans_service.dart';
import '../reservations/seat_selection_view.dart';

/// Plan con amigos: cada quien vota un horario y ve lo que paga.
class PlanView extends StatefulWidget {
  const PlanView({super.key, required this.code});

  final String code;

  @override
  State<PlanView> createState() => _PlanViewState();
}

class _PlanViewState extends State<PlanView> {
  PlansService? _service;
  PlanModel? _plan;
  String? _error;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_service != null) return;
    _service = AppScope.of(context).plansService;
    _run(() => _service!.get(widget.code));
  }

  Future<void> _run(Future<PlanModel> Function() request) async {
    setState(() => _error = null);
    try {
      final plan = await request();
      if (mounted) setState(() => _plan = plan);
    } on ApiException catch (e) {
      if (!mounted) return;
      if (_plan == null) {
        setState(() => _error = e.message);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
      }
    }
  }

  Future<void> _share(String code) async {
    // En web se comparte el enlace; en móvil, el código.
    final text = kIsWeb
        ? Uri.base.removeFragment().replace(queryParameters: {'plan': code}).toString()
        : code;
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Copiado: $text')));
  }

  String _when(DateTime date) {
    String two(int value) => value.toString().padLeft(2, '0');
    return '${two(date.day)}/${two(date.month)} ${two(date.hour)}:${two(date.minute)}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final plan = _plan;
    return AuthenticatedPageScaffold(
      activeTab: 0,
      mobileTitle: 'Plan con amigos',
      body: _error != null
          ? ErrorStateBox(message: _error!, onRetry: () => _run(() => _service!.get(widget.code)))
          : plan == null
              ? const LoadingIndicator(message: 'Cargando plan...')
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: MaxWidthContainer(
                    maxWidth: AppSpacing.maxNarrowWidth,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            TextButton.icon(
                              onPressed: () => Navigator.of(context).maybePop(),
                              icon: const Icon(Icons.arrow_back_rounded, size: 17),
                              label: const Text('Volver'),
                            ),
                            const Spacer(),
                            IconButton(
                              tooltip: 'Actualizar votos',
                              onPressed: () => _run(() => _service!.get(plan.code)),
                              icon: const Icon(Icons.refresh),
                            ),
                          ],
                        ),
                        Text(plan.movieTitle, style: theme.textTheme.headlineMedium),
                        const SizedBox(height: AppSpacing.sm),
                        OutlinedButton.icon(
                          onPressed: () => _share(plan.code),
                          icon: const Icon(Icons.share_outlined, size: 16),
                          label: Text('Invitar · código ${plan.code}'),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Text('Vota el horario que te acomode', style: theme.textTheme.titleLarge),
                        const SizedBox(height: AppSpacing.sm),
                        ...plan.options.map((option) => _buildOption(theme, plan, option)),
                      ],
                    ),
                  ),
                ),
    );
  }

  Widget _buildOption(ThemeData theme, PlanModel plan, PlanOption option) {
    final mine = plan.myShowtimeId == option.showtimeId;
    final total = option.price * option.voters.length;
    return Card(
      child: ListTile(
        selected: mine,
        leading: Icon(mine ? Icons.radio_button_checked : Icons.radio_button_off),
        title: Text('${_when(option.startsAt)} · \$${option.price.toStringAsFixed(0)} por persona'),
        subtitle: Text(
          [
            option.label,
            option.voters.isEmpty
                ? 'Sin votos'
                : '${option.voters.join(', ')} · total \$${total.toStringAsFixed(0)}',
          ].join('\n'),
        ),
        isThreeLine: true,
        onTap: () => _run(() => _service!.vote(plan.code, option.showtimeId)),
        trailing: mine
            ? TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => SeatSelectionView(showtimeId: option.showtimeId),
                  ),
                ),
                child: const Text('Reservar'),
              )
            : null,
      ),
    );
  }
}
