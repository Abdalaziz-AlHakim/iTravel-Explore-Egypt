import 'package:flutter/material.dart';

class MapScreen extends StatelessWidget {
  final double latitude;
  final double longitude;
  final String placeName;

  const MapScreen({
    super.key,
    required this.latitude,
    required this.longitude,
    required this.placeName,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('خريطة: $placeName'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.map, size: 80, color: Colors.blue),
            const SizedBox(height: 20),
            Text(
              'إحداثيات الموقع:',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            Text(
              'Latitude: $latitude',
              style: const TextStyle(fontSize: 18),
            ),
            Text(
              'Longitude: $longitude',
              style: const TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: () {
                // رابط Google Maps
                final url = 'https://www.google.com/maps?q=$latitude,$longitude';
                // TODO: استخدم url_launcher لفتح الرابط
                print('فتح الخريطة: $url');
              },
              child: const Text('فتح في Google Maps'),
            ),
          ],
        ),
      ),
    );
  }
}
