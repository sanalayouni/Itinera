import 'package:flutter/foundation.dart';
import 'package:itinera/data/models/trip.dart';
import 'package:itinera/data/repositories/itinerary_repository.dart';

class ItineraryViewModel extends ChangeNotifier {
  ItineraryViewModel(this._repository);

  final ItineraryRepository _repository;

  bool _isGenerating = false;
  bool _disposed = false;
  String? _errorMessage;

  bool get isGenerating => _isGenerating;
  String? get errorMessage => _errorMessage;

  /// Returns true if the workflow accepted the request.
  Future<bool> generate(Trip trip, {required String email}) async {
    _isGenerating = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.requestItinerary(trip, email: email);
      _isGenerating = false;
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('ITINERARY REQUEST FAILED: $e');
      _isGenerating = false;
      _errorMessage =
          'Could not reach the planner. Check your connection and try again.';
      notifyListeners();
      return false;
    }
  }

  // The user may leave the screen while the request runs.
  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}