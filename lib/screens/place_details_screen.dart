import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../services/favorites_manager.dart';
import '../utils/image_helper.dart';
import '../repositories/places_repository.dart';
import 'features/single_place_map.dart';
import 'booking/booking_form_screen.dart';

class PlaceDetailsScreen extends StatefulWidget {
  final String placeId;
  final Map<String, dynamic>? placeData; // ✅ Optional full data

  const PlaceDetailsScreen({super.key, required this.placeId, this.placeData});

  @override
  State<PlaceDetailsScreen> createState() => _PlaceDetailsScreenState();
}

class _PlaceDetailsScreenState extends State<PlaceDetailsScreen> {
  Map<String, dynamic>? _placeData;
  bool _isLoading = true;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _loadPlaceData();
  }

  Future<void> _loadPlaceData() async {
    // 1. If data is passed directly (e.g. from Favorites), use it!
    if (widget.placeData != null) {
      setState(() {
        _placeData = widget.placeData;
        _isLoading = false;
      });
      return;
    }

    try {
      final placesRepo = Provider.of<PlacesRepository>(context, listen: false);

      // 2. Fetch from Firestore if no data passed
      final place = await placesRepo.getPlaceById(widget.placeId);

      if (place != null) {
        // ... existing debug prints ...
        setState(() {
          _placeData = place;
          _isLoading = false;
        });
      } else {
        print('❌ ERROR: Place not found in Firebase');
        setState(() {
          _hasError = true;
          _isLoading = false;
        });
      }
    } catch (error) {
      // ... existing error handling ...
      setState(() {
        _hasError = true;
        _isLoading = false;
      });
    }
  }

  // في _PlaceDetailsScreenState class، بعد _loadPlaceData
  void _openMap() {
    final place = _placeData!;
    final coordinates = place['coordinates'];

    if (coordinates == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('لا يوجد موقع محدد لهذا المكان'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final lat = coordinates['latitude'] ?? 0.0;
    final lng = coordinates['longitude'] ?? 0.0;
    final name = place['arabicName'] ?? place['name'] ?? 'المكان';

    if (lat == 0.0 || lng == 0.0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('لا توجد إحداثيات لـ $name'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SinglePlaceMapScreen(
          latitude: lat,
          longitude: lng,
          placeName: name,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return _buildLoadingScreen();
    }

    if (_hasError || _placeData == null) {
      return _buildErrorScreen();
    }

    return _buildPlaceDetailsScreen();
  }

  // 🔄 شاشة التحميل
  Widget _buildLoadingScreen() {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.modernBackgroundGradient,
        ),
        child: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(color: AppTheme.primaryGold),
              SizedBox(height: 20),
              Text(
                'Loading place details...',
                style: TextStyle(color: Colors.white70),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ❌ شاشة الخطأ
  Widget _buildErrorScreen() {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Error'),
        backgroundColor: Colors.transparent,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.modernBackgroundGradient,
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, color: Colors.red, size: 60),
              const SizedBox(height: 20),
              const Text(
                'Place Not Found',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 40),
                child: Text(
                  'The requested place could not be loaded. It may have been removed or there might be a connection issue.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white70),
                ),
              ),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryGold,
                ),
                child: const Text(
                  'Go Back',
                  style: TextStyle(color: Colors.black),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // 🏛️ شاشة تفاصيل المكان
  Widget _buildPlaceDetailsScreen() {
    final place = _placeData!;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.modernBackgroundGradient,
        ),
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: 300,
              pinned: true,
              flexibleSpace: FlexibleSpaceBar(
                background: Stack(
                  fit: StackFit.expand,
                  children: [
                    ImageHelper.buildImage(
                      place['imageUrl']?.toString() ?? '',
                      fit: BoxFit.cover,
                    ),
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.black.withOpacity(0.7),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                title: Text(
                  (place['arabicName']?.toString().isNotEmpty == true
                          ? place['arabicName']
                          : null) ??
                      place['name']?.toString() ??
                      'Unknown Place',
                  style: const TextStyle(
                    color: AppTheme.primaryGold,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                centerTitle: true,
              ),
              actions: [
                Consumer<FavoritesManager>(
                  builder: (context, favoritesManager, child) {
                    final isFav = favoritesManager.isFavorite(widget.placeId);
                    return IconButton(
                      icon: Icon(
                        isFav ? Icons.favorite : Icons.favorite_border,
                        color: isFav ? Colors.red : AppTheme.primaryGold,
                      ),
                      onPressed: () {
                        favoritesManager.toggleFavorite(
                          widget.placeId,
                          _placeData,
                        );
                      },
                    );
                  },
                ),
              ],
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildRatingSection(place),
                    const SizedBox(height: 24),

                    // 📝 الوصف
                    _buildSectionTitle(context, 'Description'),
                    const SizedBox(height: 8),
                    Text(
                      place['description']?.toString() ??
                          'No description available',
                      style: Theme.of(
                        context,
                      ).textTheme.bodyMedium?.copyWith(color: Colors.white70),
                    ),
                    const SizedBox(height: 24),

                    // 📍 الموقع
                    if (place['governorate'] != null &&
                        place['governorate'].toString().isNotEmpty)
                      Column(
                        children: [
                          _buildSectionTitle(context, 'Location'),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(
                                Icons.location_on,
                                color: AppTheme.primaryGold,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  place['governorate'].toString(),
                                  style: Theme.of(context).textTheme.bodyMedium
                                      ?.copyWith(color: Colors.white70),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                        ],
                      ),

                    // 🎫 سعر التذكرة
                    if (place['ticketPrice'] != null &&
                        place['ticketPrice'].toString().isNotEmpty)
                      Column(
                        children: [
                          _buildSectionTitle(context, 'Ticket Price'),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(
                                Icons.confirmation_number,
                                color: AppTheme.primaryGold,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                place['ticketPrice'].toString(),
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(color: Colors.white70),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                        ],
                      ),

                    // 🕐 أوقات العمل
                    if (place['openingHours'] != null &&
                        place['openingHours'].toString().isNotEmpty)
                      Column(
                        children: [
                          _buildSectionTitle(context, 'Opening Hours'),
                          const SizedBox(height: 8),
                          Text(
                            place['openingHours'].toString(),
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(color: Colors.white70),
                          ),
                          const SizedBox(height: 24),
                        ],
                      ),

                    // 📞 معلومات الاتصال
                    if (place['contact'] != null &&
                        place['contact'].toString().isNotEmpty &&
                        place['contact'].toString() != 'N/A')
                      Column(
                        children: [
                          _buildSectionTitle(context, 'Contact Info'),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(
                                Icons.phone,
                                color: AppTheme.primaryGold,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                place['contact'].toString(),
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(color: Colors.white70),
                              ),
                            ],
                          ),
                        ],
                      ),
                    // 🗺️ Buttons Section
                    const SizedBox(height: 32),
                    Row(
                      children: [
                        // Map Button
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: _openMap,
                            icon: const Icon(Icons.map, size: 24),
                            label: const Text(
                              'Map',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.grey[800],
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        // Book Now Button
                        Expanded(
                          flex: 2,
                          child: ElevatedButton.icon(
                            label: const Text('BOOK NOW'),
                            icon: const Icon(Icons.airplane_ticket),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => BookingFormScreen(
                                    placeId: widget.placeId,
                                    placeName:
                                        place['arabicName'] ??
                                        place['name'] ??
                                        'Unknown',
                                    placeImageUrl: place['imageUrl'] ?? '',
                                    ticketPrice: place['ticketPrice']
                                        ?.toString(),
                                  ),
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.primaryGold,
                              foregroundColor: Colors.black,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20), // Bottom padding
                    const SizedBox(height: 20), // Bottom padding
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ⭐ قسم التقييم
  Widget _buildRatingSection(Map<String, dynamic> place) {
    final rating = (place['rating'] as num?)?.toDouble() ?? 0.0;

    return Row(
      children: [
        const Icon(Icons.star, color: AppTheme.primaryGold, size: 24),
        const SizedBox(width: 8),
        Text(
          rating.toStringAsFixed(1),
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          '(Based on user ratings)', // يمكنك تغيير هذا لرقم حقيقي
          style: TextStyle(color: Colors.grey[400]),
        ),
      ],
    );
  }

  // 🏷️ عنوان القسم
  Widget _buildSectionTitle(BuildContext context, String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleLarge?.copyWith(
        color: AppTheme.primaryGold,
        fontWeight: FontWeight.bold,
      ),
    );
  }
}
