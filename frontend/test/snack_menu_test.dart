import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movies_app/components/booking/snack_menu.dart';
import 'package:movies_app/models/snack_model.dart';

void main() {
  const snacks = [SnackModel(id: 7, name: 'Palomitas', description: 'Grandes', price: 95)];

  testWidgets('suma, resta y respeta el tope por producto', (tester) async {
    final order = <int, int>{};
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: StatefulBuilder(
          builder: (_, setState) => SnackMenu(snacks: snacks, order: order, onChanged: () => setState(() {})),
        ),
      ),
    ));

    for (var i = 0; i < maxSnackQuantity + 2; i++) {
      await tester.tap(find.byTooltip('Agregar Palomitas'), warnIfMissed: false);
      await tester.pump();
    }
    expect(order, {7: maxSnackQuantity});
    expect(snackTotal(snacks, order), 950);
    expect(snackLines(snacks, order), ['10 × Palomitas']);

    for (var i = 0; i < maxSnackQuantity; i++) {
      await tester.tap(find.byTooltip('Quitar Palomitas'));
      await tester.pump();
    }
    expect(order, isEmpty);
  });
}
