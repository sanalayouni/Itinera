import 'package:itinera/data/models/trip.dart';

abstract class ItineraryRepository {
  /// Asks the workflow to build and send the itinerary for this trip.
  Future<void> requestItinerary(Trip trip, {required String email});
}