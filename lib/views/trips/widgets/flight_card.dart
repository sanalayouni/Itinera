import 'package:flutter/material.dart';
import 'package:itinera/core/theme.dart';
import 'package:itinera/data/models/ticket.dart';

class FlightCard extends StatelessWidget {
  final Ticket ticket;
  final bool selected;
  final VoidCallback onTap;

  const FlightCard({
    super.key,
    required this.ticket,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? teal : Colors.transparent,
            width: 2,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(ticket.airline),
                if (selected) const Icon(Icons.check_circle, color: teal),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('${ticket.departure} → ${ticket.arrival}',
                    style: const TextStyle(
                        fontSize: 22, fontWeight: FontWeight.w600)),
                Text(ticket.price,
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '${ticket.duration} · '
              '${ticket.stops == 0 ? 'Nonstop' : '${ticket.stops} stop(s)'}',
              style: const TextStyle(color: Colors.black54),
            ),
          ],
        ),
      ),
    );
  }
}