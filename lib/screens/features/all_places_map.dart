// screens/features/all_places_map.dart
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';
import '../../repositories/places_repository.dart';

class AllPlacesMapScreen extends StatefulWidget {
  const AllPlacesMapScreen({super.key});

  @override
  State<AllPlacesMapScreen> createState() => _AllPlacesMapScreenState();
}

class _AllPlacesMapScreenState extends State<AllPlacesMapScreen> {
  late GoogleMapController _mapController;
  final CameraPosition _initialPosition = CameraPosition(
    target: LatLng(26.8206, 30.8025), // وسط مصر
    zoom: 6,
  );
  Set<Marker> _markers = {};

  @override
  void initState() {
    super.initState();
    // انتظر الـ widget build ثم أضف الـ markers
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadPlacesMarkers();
    });
  }

  void _loadPlacesMarkers() {
    final placesRepo = Provider.of<PlacesRepository>(context, listen: false);
    final allPlaces = placesRepo.allPlaces;

    final Set<Marker> newMarkers = {};

    for (var place in allPlaces) {
      final coordinates = place['coordinates'];
      if (coordinates == null) continue;

      final lat = coordinates['latitude'];
      final lng = coordinates['longitude'];
      final name = place['arabicName'] ?? place['name'] ?? 'Unknown';

      if (lat != 0.0 && lng != 0.0) {
        final markerId = MarkerId(place['id'] ?? name);

        newMarkers.add(
          Marker(
            markerId: markerId,
            position: LatLng(lat, lng),
            infoWindow: InfoWindow(
              title: name,
              snippet: place['governorate'] ?? '',
            ),
            icon: BitmapDescriptor.defaultMarkerWithHue(
              BitmapDescriptor.hueOrange,
            ),
            onTap: () {
              // يمكنك هنا فتح تفاصيل المكان
              print('Marker tapped: $name');
            },
          ),
        );
      }
    }

    setState(() {
      _markers = newMarkers;
    });

    print('✅ تم إضافة ${_markers.length} علامة على الخريطة');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('خرائط الأماكن السياحية'),
        centerTitle: true,
      ),
      body: GoogleMap(
        initialCameraPosition: _initialPosition,
        markers: _markers,
        myLocationEnabled: true,
        zoomControlsEnabled: true,
        onMapCreated: (controller) {
          _mapController = controller;
        },
      ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton.small(
            onPressed: () {
              _mapController.animateCamera(
                CameraUpdate.zoomIn(),
              );
            },
            child: const Icon(Icons.add),
          ),
          const SizedBox(height: 10),
          FloatingActionButton.small(
            onPressed: () {
              _mapController.animateCamera(
                CameraUpdate.zoomOut(),
              );
            },
            child: const Icon(Icons.remove),
          ),
          const SizedBox(height: 10),
          FloatingActionButton(
            onPressed: () {
              _mapController.animateCamera(
                CameraUpdate.newLatLngZoom(
                  LatLng(26.8206, 30.8025), // وسط مصر
                  6,
                ),
              );
            },
            child: const Icon(Icons.home),
          ),
        ],
      ),
    );
  }
}
