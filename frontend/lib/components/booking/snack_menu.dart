import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../models/snack_model.dart';

/// El mismo tope por producto que valida el servidor.
const int maxSnackQuantity = 10;

double snackTotal(List<SnackModel> snacks, Map<int, int> order) =>
    snacks.fold(0, (sum, s) => sum + s.price * (order[s.id] ?? 0));

List<String> snackLines(List<SnackModel> snacks, Map<int, int> order) => [
      for (final s in snacks)
        if (order.containsKey(s.id)) '${order[s.id]} × ${s.name}',
    ];

/// Catálogo con botones de cantidad. Modifica `order` (`{id: cantidad}`) y avisa.
class SnackMenu extends StatelessWidget {
  const SnackMenu({super.key, required this.snacks, required this.order, required this.onChanged});

  final List<SnackModel> snacks;
  final Map<int, int> order;
  final VoidCallback onChanged;

  void _change(int id, int delta) {
    final next = (order[id] ?? 0) + delta;
    if (next <= 0) {
      order.remove(id);
    } else if (next <= maxSnackQuantity) {
      order[id] = next;
    }
    onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final snack in snacks)
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
              child: Row(
                children: [
                  const Icon(Icons.fastfood_outlined, color: AppColors.accentWarm),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(snack.name, style: theme.textTheme.titleMedium),
                        Text('${snack.description} · \$${snack.price.toStringAsFixed(0)}', style: theme.textTheme.bodySmall),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Quitar ${snack.name}',
                    onPressed: order.containsKey(snack.id) ? () => _change(snack.id, -1) : null,
                    icon: const Icon(Icons.remove_circle_outline),
                  ),
                  Text('${order[snack.id] ?? 0}', style: theme.textTheme.titleMedium),
                  IconButton(
                    tooltip: 'Agregar ${snack.name}',
                    onPressed: (order[snack.id] ?? 0) < maxSnackQuantity ? () => _change(snack.id, 1) : null,
                    icon: const Icon(Icons.add_circle_outline),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
