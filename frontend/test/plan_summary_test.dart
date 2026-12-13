import 'package:flutter_test/flutter_test.dart';
import 'package:movies_app/models/plan_model.dart';

void main() {
  test('el resumen dice quién lo creó, la próxima función y los votos', () {
    final plan = PlanModel.fromJson({
      'isOwner': true,
      'options': [
        {'startsAt': '2026-01-01T12:00:00', 'voters': ['Ana']},
        {'startsAt': '2026-03-05T12:00:00', 'voters': <String>[]},
      ],
    });
    expect(plan.summary(DateTime(2026, 2, 1)), 'Tú lo creaste · Próximo: 05/03/2026 · 1 voto');
    expect(plan.summary(DateTime(2026, 4, 1)), 'Tú lo creaste · Ya pasó · 1 voto');
  });
}
