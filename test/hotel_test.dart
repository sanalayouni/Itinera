import 'package:flutter_test/flutter_test.dart';
import 'package:itinera/data/models/hotel.dart';

void main() {
  test('Hotel.fromJson parses a SerpApi property', () {
    final json = {
      'name': 'Aegean Horizon Suites',
      'description': 'Sea view terrace',
      'overall_rating': 4,
      'reviews': 1288,
      'rate_per_night': {'lowest': r'$280', 'extracted_lowest': 280},
      'images': [
        {'thumbnail': 'https://example.com/photo.jpg'}
      ],
    };

    final hotel = Hotel.fromJson(json);

    expect(hotel.name, 'Aegean Horizon Suites');
    expect(hotel.rating, 4.0);
    expect(hotel.priceLabel, r'$280');
    expect(hotel.imageUrl, 'https://example.com/photo.jpg');
  });

  test('Hotel.fromJson survives missing fields', () {
    final hotel = Hotel.fromJson({'name': 'Mystery Hotel'});
    expect(hotel.rating, isNull);
    expect(hotel.imageUrl, isNull);
  });
}