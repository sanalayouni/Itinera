import 'package:itinera/data/models/hotel.dart';
import 'package:itinera/data/services/serpapi_service.dart';

class DiscoverRepository {
  DiscoverRepository(this._serpApi);
  final SerpApiService _serpApi;

  Future<List<Hotel>> getHotels(String destination) {
    final checkIn = DateTime.now().add(const Duration(days: 30));
    final checkOut = checkIn.add(const Duration(days: 3));
    return _serpApi.fetchHotels(
      destination: destination,
      checkIn: checkIn,
      checkOut: checkOut,
    );
  }
}