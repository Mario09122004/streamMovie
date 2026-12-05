import 'package:flutter_test/flutter_test.dart';

import 'package:movies_app/main.dart';

void main() {
  testWidgets('MoviesApp renders initial home screen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MoviesApp());

    expect(find.text('Movies App'), findsWidgets);
  });
}
