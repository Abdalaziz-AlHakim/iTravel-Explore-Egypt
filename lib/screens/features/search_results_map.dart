import 'package:flutter/material.dart';
import 'package:itravel/screens/features/single_place_map.dart';
import 'package:url_launcher/url_launcher.dart';

class SearchResultsMapScreen extends StatelessWidget {
  final List<Map<String, dynamic>> places;
  final String searchQuery;

  const SearchResultsMapScreen({
    super.key,
    required this.places,
    required this.searchQuery,
  });

  @override
  Widget build(BuildContext context) {
    // فلترة الأماكن اللي عندها إحداثيات
    final placesWithCoords = places.where((place) {
      final coords = place['coordinates'];
      return coords != null &&
          coords['latitude'] != 0.0 &&
          coords['longitude'] != 0.0;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              searchQuery,
              style: const TextStyle(fontSize: 16),
            ),
            Text(
              '${placesWithCoords.length} مكان',
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
      ),
      body: placesWithCoords.isEmpty
          ? const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.map_outlined, size: 60, color: Colors.grey),
            SizedBox(height: 20),
            Text('لا توجد أماكن بإحداثيات للعرض'),
          ],
        ),
      )
          : ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: placesWithCoords.length,
        itemBuilder: (context, index) {
          final place = placesWithCoords[index];
          final coords = place['coordinates']!;
          final lat = coords['latitude'];
          final lng = coords['longitude'];
          final name = place['arabicName'] ?? place['name'] ?? 'مكان';

          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              leading: const Icon(Icons.location_on, color: Colors.red),
              title: Text(name),
              subtitle: Text('الإحداثيات: ${lat.toStringAsFixed(4)}, ${lng.toStringAsFixed(4)}'),
              trailing: IconButton(
                icon: const Icon(Icons.open_in_new),
                onPressed: () async {
                  final url = Uri.parse(
                    'https://www.google.com/maps/search/?api=1&query=$lat,$lng',
                  );
                  if (await canLaunchUrl(url)) {
                    await launchUrl(url);
                  }
                },
              ),
              onTap: () {
                // افتح خريطة المكان الواحد
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => SinglePlaceMapScreen(
                      latitude: lat,
                      longitude: lng,
                      placeName: name,
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
