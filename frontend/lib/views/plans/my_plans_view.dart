import 'package:flutter/material.dart';

import '../../components/common/authenticated_page_scaffold.dart';
import '../../components/common/empty_state_box.dart';
import '../../components/common/error_state_box.dart';
import '../../components/common/loading_indicator.dart';
import '../../components/common/max_width_container.dart';
import '../../core/app_scope.dart';
import '../../core/network/api_client.dart';
import '../../core/theme/app_theme.dart';
import '../../models/plan_model.dart';
import 'plan_view.dart';

class MyPlansView extends StatefulWidget {
  const MyPlansView({super.key});

  @override
  State<MyPlansView> createState() => _MyPlansViewState();
}

class _MyPlansViewState extends State<MyPlansView> {
  List<PlanModel>? _plans;
  String? _error;
  bool _loaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loaded) return;
    _loaded = true;
    _load();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final plans = await AppScope.of(context).plansService.mine();
      if (mounted) setState(() => _plans = plans);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
  }

  Future<void> _open(PlanModel plan) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => PlanView(code: plan.code)),
    );
    if (mounted) await _load(); // Los votos pudieron cambiar.
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final plans = _plans;
    return AuthenticatedPageScaffold(
      activeTab: 4,
      mobileTitle: 'Mis planes',
      body: _error != null
          ? ErrorStateBox(message: _error!, onRetry: _load)
          : plans == null
              ? const LoadingIndicator(message: 'Cargando planes...')
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: MaxWidthContainer(
                    maxWidth: AppSpacing.maxNarrowWidth,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: TextButton.icon(
                            onPressed: () => Navigator.of(context).maybePop(),
                            icon: const Icon(Icons.arrow_back_rounded, size: 17),
                            label: const Text('Volver'),
                          ),
                        ),
                        Text('Mis planes', style: theme.textTheme.headlineMedium),
                        const SizedBox(height: AppSpacing.md),
                        if (plans.isEmpty)
                          const EmptyStateBox(
                            title: 'Aún no tienes planes',
                            message: 'Arma uno desde la ficha de una película.',
                            icon: Icons.group_outlined,
                          ),
                        ...plans.map(
                          (plan) => Card(
                            child: ListTile(
                              title: Text(plan.movieTitle),
                              subtitle: Text('${plan.summary(DateTime.now())}\nCódigo ${plan.code}'),
                              isThreeLine: true,
                              trailing: const Icon(Icons.chevron_right),
                              onTap: () => _open(plan),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
    );
  }
}
