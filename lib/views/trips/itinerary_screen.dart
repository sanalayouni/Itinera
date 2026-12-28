import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:itinera/core/theme.dart';
import 'package:itinera/data/models/activity.dart';
import 'package:itinera/data/models/saved_plan.dart';
import 'package:itinera/data/models/stay.dart';
import 'package:itinera/data/models/ticket.dart';
import 'package:itinera/data/models/trip.dart';
import 'package:itinera/data/services/trip_service.dart';
import 'package:itinera/views/trips/widgets/activity_tile.dart';
import 'package:itinera/views/trips/widgets/flight_card.dart';
import 'package:itinera/views/trips/widgets/stay_card.dart';

class ItineraryScreen extends StatefulWidget {
  const ItineraryScreen({super.key, required this.trip});

  final Trip trip;

  @override
  State<ItineraryScreen> createState() => _ItineraryScreenState();
}

class _ItineraryScreenState extends State<ItineraryScreen> {
  int selectedChip = 0;
  int selectedFlight = 0;
  int selectedStay = 0;
  final Set<int> savedActivities = {};

  String from = '', to = '';
  List<Ticket> tickets = [];
  List<Stay> stays = [];
  List<Activity> activities = [];
  bool isLoading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    _loadPlan();
  }

  Future<void> _loadPlan() async {
    setState(() {
      isLoading = true;
      error = null;
    });

    try {
      final plan = await TripService().generate(widget.trip);
      if (!mounted) return;
      setState(() {
        from = plan.from;
        to = plan.to;
        tickets = plan.tickets;
        stays = plan.stays;
        activities = plan.activities;
        selectedFlight = 0;
        selectedStay = 0;
        savedActivities.clear();
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        error = '$e';
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final ready = !isLoading &&
        error == null &&
        tickets.isNotEmpty &&
        stays.isNotEmpty;

    return Scaffold(
      backgroundColor: background,
      bottomNavigationBar: ready ? _totalBar() : null,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _header(context),
            const SizedBox(height: 16),
            if (isLoading)
              const Center(child: CircularProgressIndicator())
            else if (error != null)
              Text('Something went wrong: $error')
            else ...[
              _routeCard(),
              const SizedBox(height: 16),
              _chips(),
              const SizedBox(height: 20),
              _title('Flights'),
              if (tickets.isEmpty) const Text('No flights found.'),
              for (int i = 0; i < tickets.length; i++)
                FlightCard(
                  ticket: tickets[i],
                  selected: selectedFlight == i,
                  onTap: () => setState(() => selectedFlight = i),
                ),
              const SizedBox(height: 12),
              _title('Where to stay'),
              if (stays.isEmpty)
                const Text('No hotels found.')
              else
                _staysList(),
              const SizedBox(height: 20),
              _title('Things to do'),
              for (int i = 0; i < activities.length; i++)
                ActivityTile(
                  activity: activities[i],
                  saved: savedActivities.contains(i),
                  onSave: () => setState(() {
                    if (!savedActivities.remove(i)) savedActivities.add(i);
                  }),
                ),
            ],
          ],
        ),
      ),
    );
  }

  // turns '$1,280' into 1280
  double _toNumber(String price) {
    return double.tryParse(price.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0;
  }

  Widget _totalBar() {
    final nights =
        widget.trip.returnDate.difference(widget.trip.departureDate).inDays;
    final total = _toNumber(tickets[selectedFlight].price) +
        _toNumber(stays[selectedStay].price) * nights;

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(16),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Estimated total',
                      style: TextStyle(color: Colors.black54)),
                  Text('\$${total.toStringAsFixed(0)}',
                      style: GoogleFonts.playfairDisplay(
                          fontSize: 26, fontWeight: FontWeight.w600)),
                  Text('Flights + $nights nights',
                      style: const TextStyle(
                          color: Colors.black54, fontSize: 12)),
                ],
              ),
            ),
            FilledButton(
              onPressed: () {
                final plan = SavedPlan(
                  ticket: tickets[selectedFlight],
                  stay: stays[selectedStay],
                  activities: [
                    for (final i in savedActivities) activities[i],
                  ],
                );
                Navigator.pop(context, plan);
              },
              style: FilledButton.styleFrom(backgroundColor: teal),
              child: const Text('Save trip'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _title(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(text,
          style: GoogleFonts.playfairDisplay(
              fontSize: 22, fontWeight: FontWeight.w600)),
    );
  }

  Widget _staysList() {
    return SizedBox(
      height: 270,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          for (int i = 0; i < stays.length; i++)
            StayCard(
              stay: stays[i],
              selected: selectedStay == i,
              onSelect: () => setState(() => selectedStay = i),
            ),
        ],
      ),
    );
  }

  Widget _header(BuildContext context) {
    final trip = widget.trip;
    final date = DateFormat('MMM d');

    return Row(
      children: [
        IconButton.filled(
          style: IconButton.styleFrom(
              backgroundColor: Colors.white, foregroundColor: teal),
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.maybePop(context),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(trip.city,
                  style: GoogleFonts.playfairDisplay(
                      fontSize: 26, fontWeight: FontWeight.w600)),
              Text(
                  '${date.format(trip.departureDate)} – '
                  '${date.format(trip.returnDate)} · '
                  '${trip.travelers} travelers',
                  style: const TextStyle(color: Colors.black54)),
            ],
          ),
        ),
        TextButton.icon(
          onPressed: isLoading ? null : _loadPlan,
          icon: const Icon(Icons.auto_awesome, size: 16),
          label: const Text('Regenerate'),
          style: TextButton.styleFrom(foregroundColor: teal),
        ),
      ],
    );
  }

  Widget _routeCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          _airport(from, widget.trip.startLocation, CrossAxisAlignment.start),
          const Expanded(child: Divider(indent: 12, endIndent: 8)),
          Transform.rotate(
            angle: 1.57,
            child: const Icon(Icons.flight, color: teal),
          ),
          const Expanded(child: Divider(indent: 8, endIndent: 12)),
          _airport(to, widget.trip.city, CrossAxisAlignment.end),
        ],
      ),
    );
  }

  Widget _airport(String code, String city, CrossAxisAlignment align) {
    return Column(
      crossAxisAlignment: align,
      children: [
        Text(code,
            style: GoogleFonts.playfairDisplay(
                fontSize: 24, fontWeight: FontWeight.w600)),
        Text(city, style: const TextStyle(color: Colors.black54)),
      ],
    );
  }

  Widget _chips() {
    const labels = ['Flights', 'Stays', 'Activities'];
    return Wrap(
      spacing: 8,
      children: [
        for (int i = 0; i < labels.length; i++)
          ChoiceChip(
            label: Text(labels[i]),
            selected: selectedChip == i,
            showCheckmark: false,
            selectedColor: teal,
            labelStyle: TextStyle(
                color: selectedChip == i ? Colors.white : Colors.black87),
            onSelected: (_) => setState(() => selectedChip = i),
          ),
      ],
    );
  }
}