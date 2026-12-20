import 'package:cloud_firestore/cloud_firestore.dart';

class Trip {
  const Trip({
    required this.id,
    required this.name,
    required this.destination,
    required this.startLocation,
    required this.departureDate,
    required this.returnDate,
    required this.travelers,
    required this.budget,
    required this.currency,
    required this.preferences,
    this.imageUrl,
  });

  final String id;
  final String name;
  final String destination;
  final String startLocation;
  final DateTime departureDate;
  final DateTime returnDate;
  final int travelers;
  final double budget;
  final String currency;
  final List<String> preferences;
  final String? imageUrl;

  // Computed, not stored: it can never go out of date.
  bool get isUpcoming => returnDate.isAfter(DateTime.now());

  /// Object -> Firestore document. The id is not stored inside the map.
  Map<String, dynamic> toMap() => {
        'name': name,
        'destination': destination,
        'startLocation': startLocation,
        'departureDate': Timestamp.fromDate(departureDate),
        'returnDate': Timestamp.fromDate(returnDate),
        'travelers': travelers,
        'budget': budget,
        'currency': currency,
        'preferences': preferences,
        'imageUrl': imageUrl,
      };
        String get city => destination.split(',').first.trim();

  String get country {
    final parts = destination.split(',');
    return parts.length > 1 ? parts.skip(1).join(',').trim() : '';
  }

  /// Firestore document -> object. The id comes from the document itself.
  factory Trip.fromMap(String id, Map<String, dynamic> map) {
    return Trip(
      id: id,
      name: map['name'] as String? ?? '',
      destination: map['destination'] as String? ?? '',
      startLocation: map['startLocation'] as String? ?? '',
      departureDate: (map['departureDate'] as Timestamp).toDate(),
      returnDate: (map['returnDate'] as Timestamp).toDate(),
      travelers: (map['travelers'] as num?)?.toInt() ?? 1,
      budget: (map['budget'] as num?)?.toDouble() ?? 0,
      currency: map['currency'] as String? ?? 'USD',
      preferences: List<String>.from(map['preferences'] as List? ?? []),
      imageUrl: map['imageUrl'] as String?,
    );
  }
}