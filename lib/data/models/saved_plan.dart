import 'package:itinera/data/models/activity.dart';
import 'package:itinera/data/models/stay.dart';
import 'package:itinera/data/models/ticket.dart';

class SavedPlan {
  final Ticket ticket;
  final Stay stay;
  final List<Activity> activities;

  SavedPlan({
    required this.ticket,
    required this.stay,
    required this.activities,
  });
}