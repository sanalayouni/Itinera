import 'package:flutter/material.dart';
import 'package:itinera/core/theme.dart';
import 'package:itinera/data/models/stay.dart';

class StayCard extends StatelessWidget {
  final Stay stay;
  final bool selected;
  final VoidCallback onSelect;

  const StayCard({
    super.key,
    required this.stay,
    required this.selected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 240,
      margin: const EdgeInsets.only(right: 12),
      clipBehavior: Clip.antiAlias, // rounds the image corners
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Image.network(
            stay.image,
            height: 130,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) =>
                const SizedBox(height: 130, child: Icon(Icons.hotel)),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(stay.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w600)),
                Text('★ ${stay.rating}  ·  ${stay.price} / night',
                    style: const TextStyle(color: Colors.black54)),
                const SizedBox(height: 8),
                FilledButton(
                  onPressed: onSelect,
                  style: FilledButton.styleFrom(
                    backgroundColor:
                        selected ? teal : teal.withValues(alpha: 0.1),
                    foregroundColor: selected ? Colors.white : teal,
                  ),
                  child: Text(selected ? 'Selected' : 'Select'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}