import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:itinera/data/models/trip_plan.dart';
import 'package:itinera/data/models/trip.dart';

class TripService {
  Future<TripPlan> generate(Trip trip) async {
    final url = dotenv.env['N8N_WEBHOOK_URL'] ?? '';
    final date = DateFormat('yyyy-MM-dd');
    if (url.isEmpty) throw Exception('N8N_WEBHOOK_URL is missing in .env');

    final response = await http
        .post(
          Uri.parse(url),
          headers: {
            'Content-Type': 'application/json',
            // skips the warning page of free ngrok
            'ngrok-skip-browser-warning': 'true',
          },
          body: jsonEncode({
  'origin': trip.startLocation,
  'destination': '${trip.city}, ${trip.country}',
  'departure_date': date.format(trip.departureDate),
  'return_date': date.format(trip.returnDate),
  'adults': trip.travelers,
}),
        )
        .timeout(const Duration(seconds: 90));

    if (response.statusCode != 200) {
      throw Exception('n8n error ${response.statusCode}: ${response.body}');
    }
    return TripPlan.fromJson(jsonDecode(response.body));
  }
}