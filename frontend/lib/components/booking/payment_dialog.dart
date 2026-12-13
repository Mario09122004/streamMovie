import 'package:flutter/material.dart';
import 'package:pointer_interceptor/pointer_interceptor.dart';

/// Pago simulado: no pide, envía ni guarda datos de tarjeta.
// shortcut: el servidor no verifica ningún pago; integrar una pasarela antes de cobrar de verdad.
class PaymentDialog extends StatelessWidget {
  const PaymentDialog({super.key, required this.seatCodes, required this.total, this.snackLines = const []});

  final List<String> seatCodes;
  final double total;
  final List<String> snackLines;

  static Future<bool> show(
    BuildContext context, {
    required List<String> seatCodes,
    required double total,
    List<String> snackLines = const [],
  }) async =>
      await showDialog<bool>(
        context: context,
        builder: (_) => PaymentDialog(seatCodes: seatCodes, total: total, snackLines: snackLines),
      ) ??
      false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final amount = '\$${total.toStringAsFixed(2)} MXN';
    return PointerInterceptor(
      child: AlertDialog(
        title: const Text('Pago'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (seatCodes.isNotEmpty) Text('Asientos: ${seatCodes.join(', ')}'),
            for (final line in snackLines) Text(line),
            Text('Total: $amount', style: theme.textTheme.titleLarge),
            const SizedBox(height: 12),
            const ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.credit_card),
              title: Text('Tarjeta de prueba •••• 4242'),
            ),
            Text('Pago simulado: no se cobra nada.', style: theme.textTheme.bodySmall),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancelar')),
          ElevatedButton(onPressed: () => Navigator.of(context).pop(true), child: Text('Pagar $amount')),
        ],
      ),
    );
  }
}
