import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:itinera/login/sign_up.dart';

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  static const _teal = Color(0xFF0D5C7A);
  static const _ink = Color(0xFF14212B);

  void _openAuth(BuildContext context, {required bool signUp}) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => SignUpPage(initialSignIn: !signUp),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5FAFC),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _header(),
                const SizedBox(height: 40),
                _photo((constraints.maxHeight * 0.42).clamp(220.0, 380.0)),
                const SizedBox(height: 20),
                Text(
                  'Every journey\nstarts with a plan.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.playfairDisplay(
                      fontSize: 28,
                      height: 1.2,
                      fontWeight: FontWeight.w600,
                      color: _ink),
                ),
                const SizedBox(height: 10),
                Text(
                  'Organize your trips, discover new places and '
                  'make every moment count.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.raleway(
                      fontSize: 14, height: 1.5, color: Colors.blueGrey),
                ),
                const SizedBox(height: 40),
                FilledButton(
                  style: FilledButton.styleFrom(
                      backgroundColor: _teal,
                      minimumSize: const Size.fromHeight(48)),
                  onPressed: () => _openAuth(context, signUp: true),
                  child: const Text('Get Started'),
                ),
                const SizedBox(height: 10),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: _ink,
                      side: const BorderSide(color: Color(0xFFE1EBF0)),
                      minimumSize: const Size.fromHeight(48)),
                  onPressed: () => _openAuth(context, signUp: false),
                  child: const Text('I already have an account'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _header() {
    return Row(
      children: [
        const CircleAvatar(
          radius: 16,
          backgroundColor: _teal,
          child: Icon(Icons.water, size: 18, color: Colors.white),
        ),
        const SizedBox(width: 8),
        Text('TripMate',
            style: GoogleFonts.playfairDisplay(
                fontSize: 18, fontWeight: FontWeight.w700, color: _ink)),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
              color: const Color(0xFFE3F3FA),
              borderRadius: BorderRadius.circular(20)),
          child: const Text('Travel Journal',
              style: TextStyle(fontSize: 11, color: _teal)),
        ),
      ],
    );
  }

  Widget _photo(double height) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: SizedBox(
        height: height,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              'assets/images/santorini.jpg',
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) =>
                  const ColoredBox(color: Color(0xFFB8D4E0)),
            ),
            Positioned(
              left: 12,
              right: 12,
              bottom: 12,
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.85),
                    borderRadius: BorderRadius.circular(16)),
                child: const Row(
                  children: [
                    CircleAvatar(
                      radius: 14,
                      backgroundColor: Color(0xFFE3F3FA),
                      child: Icon(Icons.sailing, size: 16, color: _teal),
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Santorini, Greece',
                              style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: _ink)),
                          Text('5-day coastal itinerary',
                              style: TextStyle(
                                  fontSize: 11, color: Colors.blueGrey)),
                        ],
                      ),
                    ),
                    Text('Jun 12–17',
                        style: TextStyle(fontSize: 11, color: _teal)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}