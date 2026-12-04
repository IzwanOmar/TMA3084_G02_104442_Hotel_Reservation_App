
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/main.dart';

void main() {
testWidgets('StayEase Hotel app loads successfully',
    (WidgetTester tester) async {
  await tester.pumpWidget(const HotelReservationApp());

  expect(find.text('StayEase'), findsOneWidget);
  expect(find.text('Find Your Perfect Stay'), findsOneWidget);
  expect(find.text('Book a Room'), findsOneWidget);
});

testWidgets('Booking form displays guest input fields',
    (WidgetTester tester) async {
  await tester.pumpWidget(const HotelReservationApp());

  expect(find.byType(TextFormField), findsNWidgets(2));
  expect(find.text('Guest name'), findsOneWidget);
  expect(find.text('Phone number'), findsOneWidget);
});

testWidgets('Booking form displays all required fields',
    (WidgetTester tester) async {
  tester.view.physicalSize = const Size(1200, 1600);
  tester.view.devicePixelRatio = 1;

  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(const HotelReservationApp());

  expect(find.byType(TextFormField), findsNWidgets(2));
  expect(find.text('Check-in date'), findsOneWidget);
  expect(find.text('Choose check-in date'), findsOneWidget);
  expect(find.text('I accept the hotel policy'), findsOneWidget);
  expect(find.text('Reserve'), findsOneWidget);
});

  testWidgets('Empty booking form displays four validation errors',
    (WidgetTester tester) async {
  tester.view.physicalSize = const Size(1200, 1600);
  tester.view.devicePixelRatio = 1;

  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(const HotelReservationApp());

  await tester.tap(find.text('Reserve'));
  await tester.pumpAndSettle();

  expect(find.text('Please enter your name'), findsOneWidget);
  expect(find.text('Please enter your phone number'), findsOneWidget);
  expect(find.text('Choose a check-in date'), findsOneWidget);
  expect(find.text('Please accept the hotel policy'), findsOneWidget);
});


testWidgets('Confirmation page displays booking details',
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
        guestName: 'Ali Hassan',
        phone: '0123456789',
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
  expect(find.text('Ali Hassan'), findsOneWidget);
  expect(find.text('0123456789'), findsOneWidget);
  expect(find.text('10/12/2026'), findsOneWidget);
  expect(find.text('12/12/2026'), findsOneWidget);
  expect(find.text('2 person(s)'), findsOneWidget);
});

}
