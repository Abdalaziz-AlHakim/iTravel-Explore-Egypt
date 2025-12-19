// services/places_search_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;

class PlacesSearchService {
  static const String _apiKey = 'AIzaSyBPpqNhync7vmDsG3BLi4dgL29gSMUDmLQ'; // استخدم API Key بتاعك
  static const String _baseUrl = 'https://maps.googleapis.com/maps/api/place';

  // البحث عن أي مكان في مصر
  static Future<List<Map<String, dynamic>>> searchPlaces(String query) async {
    final url = Uri.parse(
      '$_baseUrl/textsearch/json?query=$query+in+Egypt&key=$_apiKey&language=ar',
    );

    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final results = data['results'] as List?;

        if (results != null && results.isNotEmpty) {
          return results.map((place) {
            return {
              'name': place['name'] ?? '',
              'arabicName': place['name'] ?? '',
              'address': place['formatted_address'] ?? '',
              'latitude': place['geometry']['location']['lat'],
              'longitude': place['geometry']['location']['lng'],
              'rating': (place['rating'] as num?)?.toDouble() ?? 0.0,
              'type': 'google_place', // علشان نفرق بينها وبين أماكن Firebase
              'icon': place['icon'] ?? '',
            };
          }).toList();
        }
      }
      return [];
    } catch (e) {
      print('Places API Error: $e');
      return [];
    }
  }

  // بحث بالموقع الحالي للمستخدم
  static Future<List<Map<String, dynamic>>> searchNearby(
      double lat, double lng, String type) async {
    final url = Uri.parse(
      '$_baseUrl/nearbysearch/json?location=$lat,$lng&radius=5000&type=$type&key=$_apiKey&language=ar',
    );

    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final results = data['results'] as List?;

        if (results != null && results.isNotEmpty) {
          return results.map((place) {
            return {
              'name': place['name'] ?? '',
              'address': place['vicinity'] ?? '',
              'latitude': place['geometry']['location']['lat'],
              'longitude': place['geometry']['location']['lng'],
              'rating': (place['rating'] as num?)?.toDouble() ?? 0.0,
              'type': place['types']?.first ?? '',
            };
          }).toList();
        }
      }
      return [];
    } catch (e) {
      print('Nearby Search Error: $e');
      return [];
    }
  }
}
