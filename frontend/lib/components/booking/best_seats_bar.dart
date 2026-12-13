import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// Un toque elige las mejores butacas juntas.
class BestSeatsBar extends StatefulWidget {
  const BestSeatsBar({super.key, required this.onPick});

  final void Function(int count, bool accessible) onPick;

  @override
  State<BestSeatsBar> createState() => _BestSeatsBarState();
}

class _BestSeatsBarState extends State<BestSeatsBar> {
  bool _accessible = false;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.xs,
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text('Mejores asientos:', style: Theme.of(context).textTheme.bodyMedium),
        for (var n = 1; n <= 6; n++)
          ActionChip(
            label: Text('$n'),
            tooltip: n == 1 ? 'Elegir el mejor asiento' : 'Elegir $n asientos juntos',
            onPressed: () => widget.onPick(n, _accessible),
          ),
        FilterChip(
          avatar: const Icon(Icons.accessible, size: 16),
          label: const Text('Accesible'),
          selected: _accessible,
          onSelected: (value) => setState(() => _accessible = value),
        ),
      ],
    );
  }
}
