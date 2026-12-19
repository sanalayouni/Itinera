import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:itinera/data/models/hotel.dart';

class SerpApiService {
  Future<List<Hotel>> fetchHotels({
    required String destination,
    required DateTime checkIn,
    required DateTime checkOut,
    int adults = 2,
  }) async {
    final apiKey = dotenv.env['SERPAPI_KEY'];
    if (apiKey == null || apiKey.isEmpty) {
      throw Exception('Missing SERPAPI_KEY in .env');
    }

    final uri = Uri.https('serpapi.com', '/search', {
      'engine': 'google_hotels',
      'q': 'hotels in $destination',
      'check_in_date': _formatDate(checkIn),
      'check_out_date': _formatDate(checkOut),
      'adults': '$adults',
      'currency': 'USD',
      'gl': 'us',
      'hl': 'en',
      'api_key': apiKey,
    });

    final response = await http.get(uri);
    if (response.statusCode != 200) {
      throw Exception('SerpApi error ${response.statusCode}');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    if (data['error'] != null) {
      throw Exception('SerpApi: ${data['error']}');
    }

    final properties = data['properties'] as List<dynamic>? ?? [];
    return properties
        .map((p) => Hotel.fromJson(p as Map<String, dynamic>))
        .toList();
  }

  String _formatDate(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}