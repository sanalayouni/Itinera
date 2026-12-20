import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:itinera/data/models/trip.dart';
import 'package:itinera/data/repositories/trip_repository.dart';

class FirestoreTripRepository implements TripRepository {
  FirestoreTripRepository({required this.userId, FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final String userId;
  final FirebaseFirestore _db;

  // Points to: users/{userId}/trips
  CollectionReference<Map<String, dynamic>> get _trips =>
      _db.collection('users').doc(userId).collection('trips');

  @override
  Stream<List<Trip>> watchTrips() {
    return _trips.orderBy('departureDate').snapshots().map(
          (snapshot) => snapshot.docs
              .map((doc) => Trip.fromMap(doc.id, doc.data()))
              .toList(),
        );
  }

  @override
  Future<void> addTrip(Trip trip) => _trips.add(trip.toMap());

  @override
  Future<void> updateTrip(Trip trip) =>
      _trips.doc(trip.id).update(trip.toMap());

  @override
  Future<void> deleteTrip(String tripId) => _trips.doc(tripId).delete();
}