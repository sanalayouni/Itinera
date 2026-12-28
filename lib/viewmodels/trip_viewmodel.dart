import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:itinera/data/models/trip.dart';
import 'package:itinera/data/repositories/trip_repository.dart';
import 'package:itinera/viewmodels/discover_viewmodel.dart'; // for LoadStatus

class TripViewModel extends ChangeNotifier {
  TripViewModel(this._repository);

  final TripRepository _repository; // the interface, not Firestore

  StreamSubscription<List<Trip>>? _subscription;
  List<Trip> _trips = [];
  LoadStatus _status = LoadStatus.idle;
  String? _errorMessage;

  List<Trip> get trips => _trips;
  LoadStatus get status => _status;
  String? get errorMessage => _errorMessage;

  // The "Upcoming" and "Completed" tabs of the My Trips design.
  List<Trip> get upcomingTrips => _trips.where((t) => t.isUpcoming).toList();
  List<Trip> get completedTrips => _trips.where((t) => !t.isUpcoming).toList();

  /// Starts listening to the trips. Every change in Firestore re-emits the list.
  void start() {
    _status = LoadStatus.loading;
    notifyListeners();

    _subscription?.cancel(); // never listen twice
    _subscription = _repository.watchTrips().listen(
      (trips) {
        _trips = trips;
        _status = LoadStatus.success;
        notifyListeners();
      },
      onError: (_) {
        _status = LoadStatus.error;
        _errorMessage = 'Could not load your trips. Please try again.';
        notifyListeners();
      },
    );
  }

  Future<bool> addTrip(Trip trip) => _run(() => _repository.addTrip(trip));
  Future<bool> updateTrip(Trip trip) =>
      _run(() => _repository.updateTrip(trip));
  Future<bool> deleteTrip(String id) => _run(() => _repository.deleteTrip(id));

  // One place for the try/catch. Returns true on success, false on failure.
  Future<bool> _run(Future<void> Function() action) async {
    try {
      await action();
      _errorMessage = null;
      return true;
    } catch (_) {
      _errorMessage = 'Something went wrong. Please try again.';
      notifyListeners();
      return false;
    }
  }

  @override
  void dispose() {
    _subscription?.cancel(); // stop listening when the ViewModel is destroyed
    super.dispose();
  }
    /// Returns the trip with this id, or null if it does not exist (anymore).
  Trip? tripById(String id) {
    for (final trip in _trips) {
      if (trip.id == id) return trip;
    }
    return null;
  }
}