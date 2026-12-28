import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:itinera/core/app_colors.dart';
import 'package:itinera/core/money.dart';
import 'package:itinera/core/pill_tab_bar.dart';
import 'package:itinera/core/trip_image.dart';
import 'package:itinera/data/models/trip.dart';
import 'package:itinera/viewmodels/trip_viewmodel.dart';
import 'package:provider/provider.dart';

class TripDetailsScreen extends StatefulWidget {
  const TripDetailsScreen({super.key, required this.tripId});

  final String tripId;

  @override
  State<TripDetailsScreen> createState() => _TripDetailsScreenState();
}

class _TripDetailsScreenState extends State<TripDetailsScreen> {
  static const _tabs = ['Overview', 'Itinerary', 'Expenses'];
  int _tab = 0;

  void _comingSoon(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final trip = context.watch<TripViewModel>().tripById(widget.tripId);

    // The trip was deleted (or is not loaded): nothing to show.
    if (trip == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('This trip no longer exists.')),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          _Hero(
            trip: trip,
            onBack: () => Navigator.pop(context),
            onEdit: () => _comingSoon('Editing a trip is coming next'),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: FilledButton.icon(
                    onPressed: () => _comingSoon('Itinerary generation is coming soon'),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      shape: const StadiumBorder(),
                    ),
                    icon: const Icon(Icons.auto_awesome, size: 20),
                    label: const Text('Generate AI Itinerary'),
                  ),
                ),
                const SizedBox(height: 16),
                PillTabBar(
                  tabs: _tabs,
                  selected: _tab,
                  onSelected: (i) => setState(() => _tab = i),
                ),
                const SizedBox(height: 16),
                if (_tab == 0)
                  _Overview(trip: trip)
                else
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: Text(
                      'Coming soon',
                      style: TextStyle(color: AppColors.textGrey),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// The photo at the top with the title, the back and edit buttons.
class _Hero extends StatelessWidget {
  const _Hero({required this.trip, required this.onBack, required this.onEdit});

  final Trip trip;
  final VoidCallback onBack;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('MMMM d');
    final travelers =
        trip.travelers == 1 ? '1 traveler' : '${trip.travelers} travelers';
    final title =
        trip.country.isEmpty ? trip.city : '${trip.city}, ${trip.country}';

    return SizedBox(
      height: 260,
      child: Stack(
        fit: StackFit.expand,
        children: [
          TripImage(url: trip.imageUrl, height: 260),

          // A dark fade at the bottom so the white text stays readable.
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.transparent, Colors.black54],
                stops: [0.4, 1],
              ),
            ),
          ),

          // Back and Edit buttons
          Align(
            alignment: Alignment.topCenter,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    CircleAvatar(
                      radius: 20,
                      backgroundColor: Colors.white,
                      child: IconButton(
                        icon: const Icon(Icons.arrow_back, size: 20),
                        color: AppColors.textDark,
                        onPressed: onBack,
                      ),
                    ),
                    Material(
                      color: Colors.white,
                      shape: const StadiumBorder(),
                      child: InkWell(
                        customBorder: const StadiumBorder(),
                        onTap: onEdit,
                        child: const Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.edit_outlined, size: 16),
                              SizedBox(width: 6),
                              Text('Edit Trip', style: TextStyle(fontSize: 13)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Title and dates
          Positioned(
            left: 16,
            right: 16,
            bottom: 16,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 30,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                Text(
                  '${dateFormat.format(trip.departureDate)} – '
                  '${dateFormat.format(trip.returnDate)} · $travelers',
                  style: const TextStyle(fontSize: 13, color: Colors.white),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// The content of the Overview tab.
class _Overview extends StatelessWidget {
  const _Overview({required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context) {
    final travelers =
        trip.travelers == 1 ? '1 traveler' : '${trip.travelers} travelers';

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _StatCard(
                label: 'Total Budget',
                value: formatMoney(trip.budget, trip.currency),
              ),
            ),
            const SizedBox(width: 12),
            // Becomes the real count once the activities exist.
            const Expanded(
              child: _StatCard(label: 'Planned Activities', value: '0'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.black12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Trip Information',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 8),
              _InfoRow(label: 'Departure from', value: trip.startLocation),
              const Divider(height: 1),
              _InfoRow(label: 'Travelers', value: travelers),
              const Divider(height: 1),
              _InfoRow(label: 'Style', value: trip.preferences.join(', ')),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.black12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 13, color: AppColors.textGrey),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.playfairDisplay(
              fontSize: 26,
              fontWeight: FontWeight.w700,
              color: AppColors.textDark,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 13, color: AppColors.textGrey),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppColors.textDark,
              ),
            ),
          ),
        ],
      ),
    );
  }
}