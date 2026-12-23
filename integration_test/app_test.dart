
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:hotel_reservation_app/main.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('StayEase app launches successfully',
          (WidgetTester tester) async {
        await tester.pumpWidget(const HotelReservationApp());
        await tester.pumpAndSettle();

        expect(find.text('StayEase Hotel'), findsOneWidget);
        expect(find.text('Welcome Back!'), findsOneWidget);
        expect(find.text('Login'), findsOneWidget);
      });

  testWidgets('User can navigate to Sign Up page',
          (WidgetTester tester) async {
        await tester.pumpWidget(const HotelReservationApp());
        await tester.pumpAndSettle();

        await tester.tap(
          find.text("Don't have an account? Sign Up"),
        );
        await tester.pumpAndSettle();

        expect(find.text('Create Account'), findsOneWidget);
        expect(find.text('Sign Up'), findsOneWidget);
      });
}
