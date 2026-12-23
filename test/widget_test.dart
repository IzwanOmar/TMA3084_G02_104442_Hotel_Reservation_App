
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/main.dart';
import 'package:hotel_reservation_app/map_page.dart';

void setLargeScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(1200, 1600);
  tester.view.devicePixelRatio = 1;

  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void main() {
  testWidgets('StayEase app displays login page',
      (WidgetTester tester) async {
    await tester.pumpWidget(const HotelReservationApp());

    expect(find.text('StayEase Hotel'), findsOneWidget);
    expect(find.text('Welcome Back!'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
  });

  testWidgets('User can switch to Sign Up page',
      (WidgetTester tester) async {
    await tester.pumpWidget(const HotelReservationApp());

    await tester.tap(
      find.text("Don't have an account? Sign Up"),
    );
    await tester.pumpAndSettle();

    expect(find.text('Create Account'), findsOneWidget);
    expect(find.text('Sign Up'), findsOneWidget);
    expect(
      find.text('Already have an account? Login'),
      findsOneWidget,
    );
  });

  testWidgets('Booking form displays required fields',
      (WidgetTester tester) async {
    setLargeScreen(tester);

    await tester.pumpWidget(
      const MaterialApp(home: BookingFormPage()),
    );

    expect(find.text('Find Your Perfect Stay'), findsOneWidget);
    expect(find.text('Book a Room'), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(2));
    expect(find.text('Guest name'), findsOneWidget);
    expect(find.text('Phone number'), findsOneWidget);
    expect(find.text('Choose check-in date'), findsOneWidget);
    expect(find.text('I accept the hotel policy'), findsOneWidget);
    expect(find.text('Reserve'), findsOneWidget);
  });

  testWidgets('Empty booking form displays validation errors',
      (WidgetTester tester) async {
    setLargeScreen(tester);

    await tester.pumpWidget(
      const MaterialApp(home: BookingFormPage()),
    );

    await tester.tap(find.text('Reserve'));
    await tester.pumpAndSettle();

    expect(find.text('Please enter your name'), findsOneWidget);
    expect(find.text('Please enter your phone number'), findsOneWidget);
    expect(find.text('Choose a check-in date'), findsOneWidget);
    expect(find.text('Please accept the hotel policy'), findsOneWidget);
  });

  testWidgets('Choose room page displays available rooms',
      (WidgetTester tester) async {
    setLargeScreen(tester);

    await tester.pumpWidget(
      MaterialApp(
        home: ChooseRoomPage(
          guestName: 'Ali Hassan',
          phone: '0123456789',
          checkIn: DateTime(2026, 12, 10),
        ),
      ),
    );

    expect(find.text('Welcome, Ali Hassan!'), findsOneWidget);
    expect(find.text('Available Rooms'), findsOneWidget);
    expect(find.text('Standard Room'), findsOneWidget);
    expect(find.text('Deluxe Room'), findsOneWidget);
    expect(find.text('Suite Room'), findsOneWidget);
  });

  testWidgets('Selecting a room opens reservation page',
      (WidgetTester tester) async {
    setLargeScreen(tester);

    await tester.pumpWidget(
      MaterialApp(
        home: ChooseRoomPage(
          guestName: 'Ali Hassan',
          phone: '0123456789',
          checkIn: DateTime(2026, 12, 10),
        ),
      ),
    );

    await tester.tap(find.text('Standard Room'));
    await tester.pumpAndSettle();

    expect(find.text('Room Reservation'), findsOneWidget);
    expect(find.text('Standard Room'), findsOneWidget);
    expect(find.text('RM180 / night'), findsOneWidget);
    expect(find.text('1 guest(s)'), findsOneWidget);
  });

  testWidgets('Guest count can be increased',
      (WidgetTester tester) async {
    setLargeScreen(tester);

    await tester.pumpWidget(
      MaterialApp(
        home: BookingPage(
          roomName: 'Standard Room',
          price: 'RM180 / night',
          guestName: 'Ali Hassan',
          phone: '0123456789',
          checkIn: DateTime(2026, 12, 10),
        ),
      ),
    );

    await tester.tap(find.byIcon(Icons.add_circle_outline));
    await tester.pumpAndSettle();

    expect(find.text('2 guest(s)'), findsOneWidget);
  });

  testWidgets('Continue reservation requires check-out date',
      (WidgetTester tester) async {
    setLargeScreen(tester);

    await tester.pumpWidget(
      MaterialApp(
        home: BookingPage(
          roomName: 'Standard Room',
          price: 'RM180 / night',
          guestName: 'Ali Hassan',
          phone: '0123456789',
          checkIn: DateTime(2026, 12, 10),
        ),
      ),
    );

    await tester.tap(find.text('Continue Reservation'));
    await tester.pumpAndSettle();

    expect(
      find.text('Please select a check-out date.'),
      findsOneWidget,
    );
  });

  testWidgets('Confirmation page displays booking details',
      (WidgetTester tester) async {
    setLargeScreen(tester);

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
    expect(find.text('Ali Hassan'), findsOneWidget);
    expect(find.text('Standard Room'), findsOneWidget);
    expect(find.text('RM180 / night'), findsOneWidget);
    expect(find.text('2 person(s)'), findsOneWidget);
    expect(find.text('10/12/2026'), findsOneWidget);
    expect(find.text('12/12/2026'), findsOneWidget);
  });

  testWidgets('AI Assistant displays question input',
      (WidgetTester tester) async {
    setLargeScreen(tester);

    await tester.pumpWidget(
      const MaterialApp(home: StayEaseAIPage()),
    );

    expect(find.text('StayEase AI Assistant'), findsOneWidget);
    expect(find.text('How can I help you?'), findsOneWidget);
    expect(find.text('Ask Gemini'), findsOneWidget);
  });

  testWidgets('GPS map displays map and Locate Me button',
      (WidgetTester tester) async {
    setLargeScreen(tester);

    await tester.pumpWidget(
      const MaterialApp(home: StayEaseMapPage()),
    );

    expect(find.text('StayEase GPS & Map'), findsOneWidget);
    expect(find.byTooltip('Locate Me'), findsOneWidget);
  });
}
