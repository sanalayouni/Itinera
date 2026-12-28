import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:itinera/core/app_colors.dart';
import 'package:itinera/core/pill_tab_bar.dart';
import 'package:itinera/data/models/trip.dart';
import 'package:itinera/viewmodels/discover_viewmodel.dart'; // LoadStatus
import 'package:itinera/viewmodels/trip_viewmodel.dart';
import 'package:itinera/views/trips/widgets/trip_card.dart';
import 'package:provider/provider.dart';
import 'package:itinera/views/trips/trip_form_screen.dart';
import 'package:itinera/views/trips/trip_details_screen.dart';
class MyTripsScreen extends StatefulWidget {
  const MyTripsScreen({super.key});

  @override
  State<MyTripsScreen> createState() => _MyTripsScreenState();
}

class _MyTripsScreenState extends State<MyTripsScreen> {
  static const _tabs = ['All', 'Upcoming', 'Completed'];
  int _tab = 0;

  Future<void> _confirmDelete(Trip trip) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete trip?'),
        content: Text('"${trip.name}" will be permanently deleted.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final vm = context.read<TripViewModel>();
    final ok = await vm.deleteTrip(trip.id);
    if (!mounted || ok) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(vm.errorMessage ?? 'Could not delete the trip.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<TripViewModel>();
    final trips = switch (_tab) {
      1 => vm.upcomingTrips,
      2 => vm.completedTrips,
      _ => vm.trips,
    };

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'My Trips',
                      style: GoogleFonts.playfairDisplay(
                        fontSize: 34,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark,
                      ),
                    ),
                    const Text(
                      'All your adventures in one place.',
                      style: TextStyle(fontSize: 13, color: AppColors.textGrey),
                    ),
                  ],
                ),
              ),
              FilledButton.icon(
                onPressed: () {
                  Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => const TripFormScreen()),
  );
                  
                },
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Add Trip'),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: const StadiumBorder(),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          PillTabBar(
            tabs: _tabs,
            selected: _tab,
            onSelected: (i) => setState(() => _tab = i),
          ),
          const SizedBox(height: 20),
          _body(vm, trips),
        ],
      ),
    );
  }

  Widget _body(TripViewModel vm, List<Trip> trips) {
    switch (vm.status) {
      case LoadStatus.idle:
      case LoadStatus.loading:
        return const Padding(
          padding: EdgeInsets.symmetric(vertical: 40),
          child: Center(child: CircularProgressIndicator()),
        );

      case LoadStatus.error:
        return Column(
          children: [
            Text(vm.errorMessage ?? 'Could not load your trips.'),
            TextButton(
              onPressed: () => context.read<TripViewModel>().start(),
              child: const Text('Try again'),
            ),
          ],
        );

      case LoadStatus.success:
        if (trips.isEmpty) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 40),
            child: Center(
              child: Text(
                'No trips here yet.\nTap "Add Trip" to plan your next adventure.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textGrey),
              ),
            ),
          );
        }
        return Column(
          children: [
            for (final trip in trips)
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                                child: GestureDetector(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => TripDetailsScreen(tripId: trip.id),
                    ),
                  ),
                  child: TripCard(
                    trip: trip,
                    onEdit: () {
                      // TODO: open the form in edit mode
                    },
                    onDelete: () => _confirmDelete(trip),
                  ),
                ),
              ),
          ],
        );
    }
  }
}