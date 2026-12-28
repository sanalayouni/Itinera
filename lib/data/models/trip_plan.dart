import 'package:itinera/data/models/activity.dart';
import 'package:itinera/data/models/stay.dart';
import 'package:itinera/data/models/ticket.dart';

class TripPlan {
  final String from, to;
  final List<Ticket> tickets;
  final List<Stay> stays;
  final List<Activity> activities;

  TripPlan.fromJson(Map<String, dynamic> json)
      : from = json['route']?['from'] ?? '',
        to = json['route']?['to'] ?? '',
        tickets = (json['tickets'] as List? ?? [])
            .map((e) => Ticket.fromJson(e))
            .toList(),
        stays = (json['stays'] as List? ?? [])
            .map((e) => Stay.fromJson(e))
            .toList(),
        activities = (json['activities'] as List? ?? [])
            .map((e) => Activity.fromJson(e))
            .toList();
}