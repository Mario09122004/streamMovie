import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movies_app/components/booking/payment_dialog.dart';

void main() {
  testWidgets('solo el botón Pagar aprueba el pago', (tester) async {
    bool? result;
    await tester.pumpWidget(MaterialApp(
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () async => result = await PaymentDialog.show(context, seatCodes: ['D3', 'D4'], total: 230),
          child: const Text('abrir'),
        ),
      ),
    ));

    for (final (button, expected) in [('Cancelar', false), ('Pagar \$230.00 MXN', true)]) {
      await tester.tap(find.text('abrir'));
      await tester.pumpAndSettle();
      expect(find.text('Asientos: D3, D4'), findsOneWidget);
      expect(find.text('Pago simulado: no se cobra nada.'), findsOneWidget);
      await tester.tap(find.text(button));
      await tester.pumpAndSettle();
      expect(result, expected);
    }
  });
}
