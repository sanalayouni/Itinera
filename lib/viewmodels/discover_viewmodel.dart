import 'package:flutter/foundation.dart';
import 'package:itinera/data/models/hotel.dart';
import 'package:itinera/data/repositories/discover_repository.dart';

enum LoadStatus { idle, loading, success, error }

class DiscoverViewModel extends ChangeNotifier {
  DiscoverViewModel(this._repository);
  final DiscoverRepository _repository;

  LoadStatus _hotelsStatus = LoadStatus.idle;
  List<Hotel> _hotels = [];
  final Set<String> _savedHotelIds = {};

  // The View can read these, but cannot modify them
  LoadStatus get hotelsStatus => _hotelsStatus;
  List<Hotel> get hotels => _hotels;

  bool isHotelSaved(Hotel hotel) => _savedHotelIds.contains(hotel.id);

  Future<void> loadHotels({String destination = 'Santorini'}) async {
    _hotelsStatus = LoadStatus.loading;
    notifyListeners();

    try {
      final result = await _repository.getHotels(destination);
      _hotels = result.take(5).toList();
      _hotelsStatus = LoadStatus.success;
    } catch (e) {
      debugPrint('loadHotels error: $e');
      _hotelsStatus = LoadStatus.error;
    }
    notifyListeners();
  }

  void toggleSaveHotel(Hotel hotel) {
    if (!_savedHotelIds.remove(hotel.id)) {
      _savedHotelIds.add(hotel.id);
    }
    notifyListeners();
  }
}