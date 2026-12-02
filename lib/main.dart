
import 'package:flutter/material.dart';

const Color primaryColor = Color(0xFF174C45);
const Color backgroundColor = Color(0xFFF7F6F2);

// MAIN
void main() {
  runApp(const HotelReservationApp());
}

class HotelReservationApp extends StatelessWidget {
  const HotelReservationApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'StayEase Hotel',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: primaryColor),
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      home: const HotelHomePage(),
    );
  }
}

// HOME PAGE
class HotelHomePage extends StatelessWidget {
  const HotelHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        title: const Text(
          'StayEase',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('No new notifications'),
                ),
              );
            },
            icon: const Icon(Icons.notifications_none),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Find Your Perfect Stay',
                style: TextStyle(
                  fontSize: 27,
                  fontWeight: FontWeight.bold,
                  color: primaryColor,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Comfort, relaxation and memorable experiences.',
                style: TextStyle(color: Colors.black54),
              ),
              const SizedBox(height: 24),

              // Welcome banner
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: primaryColor,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.hotel, color: Colors.white, size: 35),
                    SizedBox(height: 12),
                    Text(
                      'Your next getaway starts here.',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Explore our rooms and choose your ideal stay.',
                      style: TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),
              const Text(
                'Available Rooms',
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),

              roomCard(
                context,
                'Standard Room',
                'RM180 / night',
                Icons.bed,
                'A cosy room for a relaxing stay.',
              ),
              const SizedBox(height: 14),

              roomCard(
                context,
                'Deluxe Room',
                'RM280 / night',
                Icons.king_bed,
                'More space and extra comfort.',
              ),
              const SizedBox(height: 14),

              roomCard(
                context,
                'Suite Room',
                'RM450 / night',
                Icons.apartment,
                'A spacious room for a premium experience.',
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ROOM CARD
  Widget roomCard(
    BuildContext context,
    String name,
    String price,
    IconData icon,
    String description,
  ) {
    return Card(
      elevation: 2,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => BookingPage(
                roomName: name,
                price: price,
              ),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: const Color(0xFFE5EFEB),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  size: 35,
                  color: primaryColor,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: const TextStyle(
                        color: Colors.black54,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      price,
                      style: const TextStyle(
                        color: primaryColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios, size: 18),
            ],
          ),
        ),
      ),
    );
  }
}

// BOOKING PAGE
class BookingPage extends StatefulWidget {
  final String roomName;
  final String price;

  const BookingPage({
    super.key,
    required this.roomName,
    required this.price,
  });

  @override
  State<BookingPage> createState() => _BookingPageState();
}

class _BookingPageState extends State<BookingPage> {
  DateTime? checkIn;
  DateTime? checkOut;
  int guests = 0;
  bool submitted = false;

  bool get hasValidDates =>
      checkIn != null &&
      checkOut != null &&
      checkOut!.isAfter(checkIn!);

  Future<void> selectDate(bool isCheckIn) async {
    final now = DateTime.now();

    final selected = await showDatePicker(
      context: context,
      initialDate: isCheckIn
          ? (checkIn ?? now)
          : (checkOut ?? checkIn ?? now),
      firstDate: isCheckIn ? now : (checkIn ?? now),
      lastDate: now.add(const Duration(days: 365)),
    );

    if (selected != null) {
      setState(() {
        if (isCheckIn) {
          checkIn = selected;

          if (checkOut != null &&
              !checkOut!.isAfter(checkIn!)) {
            checkOut = null;
          }
        } else {
          checkOut = selected;
        }
      });
    }
  }

  Widget validationText(String message) {
    return Padding(
      padding: const EdgeInsets.only(left: 16, bottom: 8),
      child: Text(
        message,
        style: const TextStyle(
          color: Colors.red,
          fontSize: 12,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final showCheckInError = submitted && checkIn == null;
    final showCheckOutError = submitted && checkOut == null;
    final showDateRangeError = submitted && !hasValidDates;
    final showGuestsError = submitted && guests < 1;

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: const Text('Room Reservation'),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.roomName,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              widget.price,
              style: const TextStyle(
                color: primaryColor,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 28),

            const Text(
              'Select Your Stay Dates',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),

            ListTile(
              leading: const Icon(Icons.calendar_today),
              title: const Text('Check-in'),
              subtitle: Text(
                checkIn == null
                    ? 'Choose check-in date'
                    : formatDate(checkIn!),
              ),
              onTap: () => selectDate(true),
            ),
            if (showCheckInError)
              validationText('Please select a check-in date.'),

            ListTile(
              leading: const Icon(Icons.calendar_month),
              title: const Text('Check-out'),
              subtitle: Text(
                checkOut == null
                    ? 'Choose check-out date'
                    : formatDate(checkOut!),
              ),
              onTap: checkIn == null
                  ? null
                  : () => selectDate(false),
            ),
            if (showCheckOutError)
              validationText('Please select a check-out date.'),
            if (showDateRangeError)
              validationText(
                'Please choose a valid stay period. Check-out must be after check-in.',
              ),

            const SizedBox(height: 12),
            const Text(
              'Number of Guests',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            Row(
              children: [
                IconButton(
                  onPressed: guests > 0
                      ? () => setState(() => guests--)
                      : null,
                  icon: const Icon(Icons.remove_circle_outline),
                ),
                Text('$guests guest(s)'),
                IconButton(
                  onPressed: () => setState(() => guests++),
                  icon: const Icon(Icons.add_circle_outline),
                ),
              ],
            ),
            if (showGuestsError)
              validationText('Please select at least one guest.'),

            const Spacer(),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.all(16),
                ),
                onPressed: () {
                  setState(() {
                    submitted = true;
                  });

                  if (!hasValidDates || guests < 1) {
                    return;
                  }

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ConfirmationPage(
                        roomName: widget.roomName,
                        price: widget.price,
                        checkIn: checkIn!,
                        checkOut: checkOut!,
                        guests: guests,
                      ),
                    ),
                  );
                },
                child: const Text('Continue Reservation'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// CONFIRMATION PAGE
class ConfirmationPage extends StatelessWidget {
  final String roomName;
  final String price;
  final DateTime checkIn;
  final DateTime checkOut;
  final int guests;

  const ConfirmationPage({
    super.key,
    required this.roomName,
    required this.price,
    required this.checkIn,
    required this.checkOut,
    required this.guests,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: const Text('Booking Confirmation'),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 30),
            const Icon(
              Icons.check_circle,
              color: primaryColor,
              size: 85,
            ),
            const SizedBox(height: 16),
            const Text(
              'Reservation Details',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
                color: primaryColor,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Please review your booking information.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 30),

            Card(
              color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    detailRow('Room', roomName),
                    const Divider(height: 28),
                    detailRow('Price', price),
                    const Divider(height: 28),
                    detailRow('Check-in', formatDate(checkIn)),
                    const Divider(height: 28),
                    detailRow('Check-out', formatDate(checkOut)),
                    const Divider(height: 28),
                    detailRow('Guests', '$guests person(s)'),
                  ],
                ),
              ),
            ),

            const Spacer(),

            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.all(16),
              ),
              onPressed: () {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const HotelHomePage(),
                  ),
                  (route) => false,
                );
              },
              child: const Text('Back to Home'),
            ),
          ],
        ),
      ),
    );
  }

  Widget detailRow(String title, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(color: Colors.black54),
        ),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }
}

// DATE FORMAT
String formatDate(DateTime date) {
  return '${date.day}/${date.month}/${date.year}';
}
