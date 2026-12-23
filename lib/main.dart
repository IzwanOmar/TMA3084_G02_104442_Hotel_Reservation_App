
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'firebase_options.dart';
import 'package:firebase_ai/firebase_ai.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'map_page.dart';

const Color primaryColor = Color(0xFF174C45);
const Color backgroundColor = Color(0xFFF7F6F2);

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

await Firebase.initializeApp(
  options: DefaultFirebaseOptions.currentPlatform,
);

await FirebaseAppCheck.instance.activate(
  providerWeb: WebDebugProvider(),
);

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
      home: const AuthPage(),
    );
  }
}

// REQ-12: BOOKING FORM

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool isLogin = true;
  bool isLoading = false;

  Future<void> authenticate() async {
    setState(() => isLoading = true);

    try {
      if (isLogin) {
        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: emailController.text.trim(),
          password: passwordController.text.trim(),
        );
      } else {
        await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: emailController.text.trim(),
          password: passwordController.text.trim(),
        );
      }

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const BookingFormPage(),
        ),
      );
    } on FirebaseAuthException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message ?? 'Authentication failed')),
      );
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('StayEase Hotel')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.hotel, size: 70),
              const SizedBox(height: 20),
              Text(
                isLogin ? 'Welcome Back!' : 'Create Account',
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 25),
              TextField(
                controller: emailController,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 15),
              TextField(
                controller: passwordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Password',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: isLoading ? null : authenticate,
                  child: Text(
                    isLoading
                        ? 'Please wait...'
                        : isLogin ? 'Login' : 'Sign Up',
                  ),
                ),
              ),
              TextButton(
                onPressed: () {
                  setState(() => isLogin = !isLogin);
                },
                child: Text(
                  isLogin
                      ? "Don't have an account? Sign Up"
                      : 'Already have an account? Login',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class BookingFormPage extends StatefulWidget {
  const BookingFormPage({super.key});

  @override
  State<BookingFormPage> createState() => _BookingFormPageState();
}

class _BookingFormPageState extends State<BookingFormPage> {
  final _formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final phoneController = TextEditingController();

  DateTime? checkIn;
  bool policyAccepted = false;
  bool submitted = false;

  Future<void> selectDate() async {
    final now = DateTime.now();

    final selected = await showDatePicker(
      context: context,
      initialDate: checkIn ?? now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );

    if (!mounted || selected == null) return;

    setState(() {
      checkIn = selected;
    });
  }

  void reserve() {
    setState(() {
      submitted = true;
    });

    final formIsValid = _formKey.currentState!.validate();

    if (!formIsValid || checkIn == null || !policyAccepted) {
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ChooseRoomPage(
          guestName: nameController.text.trim(),
          phone: phoneController.text.trim(),
          checkIn: checkIn!,
        ),
      ),
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final showDateError = submitted && checkIn == null;
    final showPolicyError = submitted && !policyAccepted;

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: const Text(
          'StayEase',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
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
                    'Enter your details to begin your reservation.',
                    style: TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            
            ),

            const SizedBox(height: 20),

            // StayEase AI Assistant
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: primaryColor,
                  padding: const EdgeInsets.all(16),
                  side: const BorderSide(color: primaryColor),
                ),
                icon: const Icon(Icons.auto_awesome),
                label: const Text('Ask StayEase AI'),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const StayEaseAIPage(),
                    ),
                  );
                },
              ),
            ),
const SizedBox(height: 12),

SizedBox(
  width: double.infinity,
  child: ElevatedButton.icon(
    style: ElevatedButton.styleFrom(
      backgroundColor: primaryColor,
      foregroundColor: Colors.white,
      padding: const EdgeInsets.all(16),
    ),
    icon: const Icon(Icons.map),
    label: const Text('View GPS & Map'),
    onPressed: () {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const StayEaseMapPage(),
        ),
      );
    },
  ),
),
            const SizedBox(height: 28),
            const Text(
              'Book a Room',

              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),

            Form(
              key: _formKey,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextFormField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: 'Guest name',
                      prefixIcon: Icon(Icons.person),
                      border: OutlineInputBorder(),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter your name';
                      }
                      if (value.trim().length < 3) {
                        return 'Name must have at least 3 characters';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 16),

                  TextFormField(
                    controller: phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'Phone number',
                      prefixIcon: Icon(Icons.phone),
                      border: OutlineInputBorder(),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                    validator: (value) {
                      final phone = value?.trim() ?? '';

                      if (phone.isEmpty) {
                        return 'Please enter your phone number';
                      }

                      if (!RegExp(r'^\d{10,11}$').hasMatch(phone)) {
                        return 'Use 10 or 11 digits, numbers only';
                      }

                      return null;
                    },
                  ),

                  const SizedBox(height: 20),

                  const Text(
                    'Check-in date',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 8),

                  Card(
                    color: Colors.white,
                    child: ListTile(
                      leading: const Icon(
                        Icons.calendar_today,
                        color: primaryColor,
                      ),
                      title: Text(
                        checkIn == null
                            ? 'Choose check-in date'
                            : formatDate(checkIn!),
                      ),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 18),
                      onTap: selectDate,
                    ),
                  ),

                  if (showDateError)
                    const Padding(
                      padding: EdgeInsets.only(left: 12, top: 4),
                      child: Text(
                        'Choose a check-in date',
                        style: TextStyle(color: Colors.red, fontSize: 12),
                      ),
                    ),

                  const SizedBox(height: 12),

                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    title: const Text('I accept the hotel policy'),
                    value: policyAccepted,
                    activeColor: primaryColor,
                    onChanged: (value) {
                      setState(() {
                        policyAccepted = value ?? false;
                      });
                    },
                  ),

                  if (showPolicyError)
                    const Padding(
                      padding: EdgeInsets.only(left: 12),
                      child: Text(
                        'Please accept the hotel policy',
                        style: TextStyle(color: Colors.red, fontSize: 12),
                      ),
                    ),

                  const SizedBox(height: 20),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.all(16),
                      ),
                      onPressed: reserve,
                      child: const Text('Reserve'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// CHOOSE YOUR ROOM
class ChooseRoomPage extends StatelessWidget {
  final String guestName;
  final String phone;
  final DateTime checkIn;

  const ChooseRoomPage({
    super.key,
    required this.guestName,
    required this.phone,
    required this.checkIn,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: const Text('Choose Your Room'),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Welcome, $guestName!',
              style: const TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: primaryColor,
              ),
            ),
            const SizedBox(height: 8),
            Text('Check-in: ${formatDate(checkIn)}'),
            const SizedBox(height: 24),

            const Text(
              'Available Rooms',
              style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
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
    );
  }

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
                guestName: guestName,
                phone: phone,
                checkIn: checkIn,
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
                child: Icon(icon, size: 35, color: primaryColor),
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
  final String guestName;
  final String phone;
  final DateTime checkIn;

  const BookingPage({
    super.key,
    required this.roomName,
    required this.price,
    required this.guestName,
    required this.phone,
    required this.checkIn,
  });

  @override
  State<BookingPage> createState() => _BookingPageState();
}

class _BookingPageState extends State<BookingPage> {
  DateTime? checkOut;
  int guests = 1;

  Future<void> selectCheckOut() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: checkOut ?? widget.checkIn.add(const Duration(days: 1)),
      firstDate: widget.checkIn.add(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (!mounted || selected == null) return;

    setState(() {
      checkOut = selected;
    });
  }

  @override
  Widget build(BuildContext context) {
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
            const SizedBox(height: 24),

            Text('Guest: ${widget.guestName}'),
            Text('Phone: ${widget.phone}'),
            const SizedBox(height: 20),

            const Text(
              'Check-in',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            ListTile(
              leading: const Icon(Icons.calendar_today),
              title: Text(formatDate(widget.checkIn)),
            ),

            const Text(
              'Check-out',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            ListTile(
              leading: const Icon(Icons.calendar_month),
              title: Text(
                checkOut == null
                    ? 'Choose check-out date'
                    : formatDate(checkOut!),
              ),
              onTap: selectCheckOut,
            ),

            const SizedBox(height: 20),
            const Text(
              'Number of Guests',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),

            Row(
              children: [
                IconButton(
                  onPressed: guests > 1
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
                  if (checkOut == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Please select a check-out date.'),
                      ),
                    );
                    return;
                  }

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ConfirmationPage(
                        roomName: widget.roomName,
                        price: widget.price,
                        guestName: widget.guestName,
                        phone: widget.phone,
                        checkIn: widget.checkIn,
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
  final String guestName;
  final String phone;
  final DateTime checkIn;
  final DateTime checkOut;
  final int guests;

  const ConfirmationPage({
    super.key,
    required this.roomName,
    required this.price,
    required this.guestName,
    required this.phone,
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
            const Icon(Icons.check_circle, color: primaryColor, size: 85),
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
                    detailRow('Guest', guestName),
                    const Divider(height: 28),
                    detailRow('Phone', phone),
                    const Divider(height: 28),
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
                    builder: (context) => const BookingFormPage(),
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

class StayEaseAIPage extends StatefulWidget {
  const StayEaseAIPage({super.key});

  @override
  State<StayEaseAIPage> createState() => _StayEaseAIPageState();
}

class _StayEaseAIPageState extends State<StayEaseAIPage> {
  final questionController = TextEditingController();

  String answer = '';
  bool isLoading = false;

  Future<void> askGemini() async {
    final question = questionController.text.trim();

    if (question.isEmpty) return;

    setState(() {
      isLoading = true;
      answer = '';
    });

    try {
      final model = FirebaseAI.googleAI().generativeModel(
        model: 'gemini-3.5-flash-lite',
      );

      final response = await model.generateContent([
        Content.text(
          'You are StayEase Hotel AI Assistant. '
          'Answer the following hotel-related question clearly and politely: '
          '$question',
        ),
      ]);

      if (!mounted) return;

      setState(() {
        answer = response.text ?? 'No response received.';
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        answer = 'Sorry, something went wrong. Please try again.\n$e';
      });
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  @override
  void dispose() {
    questionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('StayEase AI Assistant'),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'How can I help you?',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: questionController,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: 'Ask something about hotels...',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: isLoading ? null : askGemini,
                icon: const Icon(Icons.auto_awesome),
                label: Text(isLoading ? 'Asking...' : 'Ask Gemini'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.all(16),
                ),
              ),
            ),
            const SizedBox(height: 24),
            if (isLoading)
              const Center(child: CircularProgressIndicator()),
            if (answer.isNotEmpty)
              Expanded(
                child: SingleChildScrollView(
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: MarkdownBody(
  data: answer,
  styleSheet: MarkdownStyleSheet(
    p: const TextStyle(fontSize: 16, height: 1.5),
    h1: const TextStyle(
      fontSize: 24,
      fontWeight: FontWeight.bold,
    ),
    h2: const TextStyle(
      fontSize: 20,
      fontWeight: FontWeight.bold,
    ),
    strong: const TextStyle(
      fontWeight: FontWeight.bold,
    ),
  ),
),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
