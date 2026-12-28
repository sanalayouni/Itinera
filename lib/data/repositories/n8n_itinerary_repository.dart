import 'dart:convert';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:itinera/data/models/trip.dart';
import 'package:itinera/data/repositories/itinerary_repository.dart';

class N8nItineraryRepository implements ItineraryRepository {
  N8nItineraryRepository({http.Client? client})
      : _client = client ?? http.Client();

  final http.Client _client;

  @override
  Future<void> requestItinerary(Trip trip, {required String email}) async {
    final url = dotenv.env['N8N_WEBHOOK_URL'];
    if (url == null || url.isEmpty) {
      throw Exception('N8N_WEBHOOK_URL is missing in .env');
    }

    final dateFormat = DateFormat('yyyy-MM-dd');

    final response = await _client
        .post(
          Uri.parse(url),
          headers: {
            'Content-Type': 'application/json',
            // Harmless header that skips the ngrok warning page.
            'ngrok-skip-browser-warning': 'true',
          },
          body: jsonEncode({
            'tripId': trip.id,
            'email': email,
            'destination': trip.destination,
            'startLocation': trip.startLocation,
            'departureDate': dateFormat.format(trip.departureDate),
            'returnDate': dateFormat.format(trip.returnDate),
            'travelers': trip.travelers,
            'budget': trip.budget,
            'currency': trip.currency,
            'preferences': trip.preferences,
          }),
        )
        .timeout(const Duration(seconds: 30));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Workflow error ${response.statusCode}');
    }
  }
}