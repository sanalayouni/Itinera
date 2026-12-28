import 'package:flutter/material.dart';
import 'package:itinera/core/theme.dart';
import 'package:itinera/data/models/activity.dart';

class ActivityTile extends StatelessWidget {
  final Activity activity;
  final bool saved;
  final VoidCallback onSave;

  const ActivityTile({
    super.key,
    required this.activity,
    required this.saved,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      elevation: 0,
      child: ListTile(
        leading: const Icon(Icons.explore_outlined, color: teal),
        title: Text(activity.title),
        subtitle: Text(activity.location),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(activity.price),
            IconButton(
              onPressed: onSave,
              icon: Icon(
                saved ? Icons.bookmark : Icons.bookmark_border,
                color: teal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}