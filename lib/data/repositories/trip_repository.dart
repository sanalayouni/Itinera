import 'package:itinera/data/models/trip.dart';

abstract class TripRepository {
  Stream<List<Trip>> watchTrips();
  Future<void> addTrip(Trip trip);
  Future<void> updateTrip(Trip trip);
  Future<void> deleteTrip(String tripId);
}