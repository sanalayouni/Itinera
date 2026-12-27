import 'package:flutter/material.dart';
import 'package:itinera/core/app_colors.dart';
import 'package:itinera/views/discover/discover_screen.dart';
import 'package:itinera/views/main/widgets/app_bottom_nav_bar.dart';
import 'package:itinera/views/trips/my_trips_screen.dart';
import 'package:itinera/views/profile/profile_screen.dart';
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 1; // start on Discover

  static const _pages = [
    _PlaceholderPage('Home'),
    DiscoverScreen(),
    MyTripsScreen(),
    _PlaceholderPage('Expenses'),
     ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: IndexedStack(index: _index, children: _pages),
      bottomNavigationBar: AppBottomNavBar(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
      ),
    );
  }
}

class _PlaceholderPage extends StatelessWidget {
  const _PlaceholderPage(this.title);
  final String title;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: Text(
          title,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: AppColors.textGrey,
          ),
        ),
      ),
    );
  }
}