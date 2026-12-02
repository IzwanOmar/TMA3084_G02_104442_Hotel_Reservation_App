
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/main.dart';

void main() {
  testWidgets('StayEase Hotel app loads successfully',
      (WidgetTester tester) async {
    await tester.pumpWidget(const HotelReservationApp());

    expect(find.text('StayEase'), findsOneWidget);
    expect(find.text('Find Your Perfect Stay'), findsOneWidget);
    expect(find.text('Available Rooms'), findsOneWidget);
  });

  testWidgets('Room list displays all available rooms',
      (WidgetTester tester) async {
    await tester.pumpWidget(const HotelReservationApp());

    expect(find.text('Standard Room'), findsOneWidget);
    expect(find.text('Deluxe Room'), findsOneWidget);
    expect(find.text('Suite Room'), findsOneWidget);
  });

  testWidgets('Standard room reservation page opens',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1;

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const HotelReservationApp());

    await tester.tap(find.text('Standard Room'));
    await tester.pumpAndSettle();

    expect(find.text('Room Reservation'), findsOneWidget);
    expect(find.text('Select Your Stay Dates'), findsOneWidget);
    expect(find.text('Number of Guests'), findsOneWidget);
  });

  testWidgets('Empty reservation form displays four validation errors',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1;

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const HotelReservationApp());

    await tester.tap(find.text('Standard Room'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Continue Reservation'));
    await tester.pumpAndSettle();

    expect(find.text('Please select a check-in date.'), findsOneWidget);
    expect(find.text('Please select a check-out date.'), findsOneWidget);
    expect(
      find.text(
        'Please choose a valid stay period. Check-out must be after check-in.',
      ),
      findsOneWidget,
    );
    expect(find.text('Please select at least one guest.'), findsOneWidget);
  });


  testWidgets('Confirmation page displays booking details and formatted dates',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1;

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: ConfirmationPage(
          roomName: 'Standard Room',
          price: 'RM180 / night',
          checkIn: DateTime(2026, 12, 10),
          checkOut: DateTime(2026, 12, 12),
          guests: 2,
        ),
      ),
    );

    expect(find.text('Booking Confirmation'), findsOneWidget);
    expect(find.text('Reservation Details'), findsOneWidget);

    expect(find.text('Standard Room'), findsOneWidget);
    expect(find.text('RM180 / night'), findsOneWidget);
    expect(find.text('10/12/2026'), findsOneWidget);
    expect(find.text('12/12/2026'), findsOneWidget);
    expect(find.text('2 person(s)'), findsOneWidget);
  });

}
