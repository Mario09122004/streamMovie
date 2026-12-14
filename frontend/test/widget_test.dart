import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movies_app/components/common/cinehub_logo.dart';
import 'package:movies_app/components/reservations/digital_ticket_card.dart';
import 'package:movies_app/core/theme/app_theme.dart';
import 'package:movies_app/main.dart';
import 'package:movies_app/models/reservation_model.dart';

void main() {
  testWidgets('CineHUB renders login view when unauthenticated', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MoviesApp(skipSessionRestore: true));

    expect(find.byType(CineHubLogo), findsOneWidget);
    expect(find.text('Cine'), findsOneWidget);
    expect(find.text('HUB'), findsOneWidget);
    expect(find.text('Iniciar sesión'), findsOneWidget);
  });

  testWidgets('DigitalTicketCard renders in desktop IntrinsicHeight and mobile without layout error', (
    WidgetTester tester,
  ) async {
    const sample = ReservationModel(
      id: 1,
      reservationCode: 'MOV-C764F7',
      totalAmount: 185,
      discountPercentage: 0,
      discountAmount: 0,
      status: 'confirmed',
      movieTitle: 'Duna: Parte Tres',
      cinemaName: 'CineHUB Paseo Durango',
      roomName: 'Sala 2 VIP',
      format: 'VIP',
      classification: 'B',
      duration: '2h 15m',
      showtimeDate: 'Sáb 5 Dic',
      showtimeTime: '17:15 hrs',
      seatCodes: ['F8'],
    );

    tester.view.physicalSize = const Size(1100, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: DigitalTicketCard(
              reservation: sample,
              onEnlargePass: () {},
              onCancel: () {},
            ),
          ),
        ),
      ),
    );
    expect(find.text('MOV-C764F7'), findsOneWidget);
    expect(find.text('F8'), findsOneWidget);

    tester.view.physicalSize = const Size(420, 800);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        home: Scaffold(
          body: SingleChildScrollView(
            child: DigitalTicketCard(
              reservation: sample,
              onEnlargePass: () {},
              onCancel: () {},
            ),
          ),
        ),
      ),
    );
    expect(find.text('Ampliar Pase'), findsOneWidget);
  });
}
