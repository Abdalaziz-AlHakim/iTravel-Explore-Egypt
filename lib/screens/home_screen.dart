import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';

import 'package:provider/provider.dart';
import '../repositories/places_repository.dart'; // ✅ أضف هذا
import '../services/auth_service.dart';
import '../services/favorites_manager.dart'; // ✅ For persistence
import '../repositories/bookings_repository.dart'; // ✅ For persistence
import 'place_details_screen.dart';
import 'tinder_cards_screen.dart';
import 'booking/booking_form_screen.dart';
import '../theme/app_theme.dart';
import '../utils/image_helper.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentBannerIndex = 0;
  final CarouselSliderController _carouselController =
      CarouselSliderController();

  @override
  void initState() {
    super.initState();
    // 🔄 Fetch data on app start to ensure persistence
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FavoritesManager>().loadFavorites();
      context.read<BookingsRepository>().fetchBookings();
    });
  }

  @override
  Widget build(BuildContext context) {
    final userName = context.watch<AuthService>().currentUser?.name ?? 'Guest';
    final placesRepo = context
        .watch<PlacesRepository>(); // ✅ جلب PlacesRepository

    // ✅ إنشاء banners ديناميكية من Firestore
    final popularPlaces = placesRepo.allPlaces.take(3).toList(); // أول 3 أماكن
    final List<Map<String, String>> banners = popularPlaces.isNotEmpty
        ? [
            {
              'image':
                  popularPlaces[0]['imageUrl']?.toString() ??
                  'assets/images/default_image.png',
              'title': popularPlaces[0]['name']?.toString() ?? 'Discover Egypt',
              'subtitle':
                  'Explore ${popularPlaces[0]['governorate'] ?? "Ancient Sites"}',
              'id': popularPlaces[0]['id']?.toString() ?? '',
              'price': popularPlaces[0]['ticketPrice']?.toString() ?? '100',
            },
            if (popularPlaces.length > 1)
              {
                'image':
                    popularPlaces[1]['imageUrl']?.toString() ??
                    'assets/images/default_image.png',
                'title':
                    popularPlaces[1]['name']?.toString() ?? 'Amazing Places',
                'subtitle':
                    'Visit ${popularPlaces[1]['location'] ?? "Historic Locations"}',
                'id': popularPlaces[1]['id']?.toString() ?? '',
                'price': popularPlaces[1]['ticketPrice']?.toString() ?? '100',
              },
            if (popularPlaces.length > 2)
              {
                'image':
                    popularPlaces[2]['imageUrl']?.toString() ??
                    'assets/images/default_image.png',
                'title':
                    popularPlaces[2]['name']?.toString() ?? 'Beautiful Egypt',
                'subtitle':
                    'Experience ${popularPlaces[2]['category'] ?? "Culture"}',
                'id': popularPlaces[2]['id']?.toString() ?? '',
                'price': popularPlaces[2]['ticketPrice']?.toString() ?? '100',
              },
          ]
        : [
            // Fallback إذا ما فيش بيانات
            {
              'image': 'assets/images/default_image.png',
              'title': 'Discover the\nLand of Pharaohs',
              'subtitle': 'Get 40% off on your\nfirst tour!',
            },
            {
              'image': 'assets/images/default_image.png',
              'title': 'Explore Ancient\nLuxor',
              'subtitle': 'Book your temple\ntour today!',
            },
            {
              'image': 'assets/images/default_image.png',
              'title': 'Sail the Nile\nin Aswan',
              'subtitle': 'Limited time offer\navailable!',
            },
          ];

    // ✅ Popular Places من Firestore
    final firestorePopularPlaces = placesRepo.allPlaces.take(4).toList();

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/desert_bg.jpg'),
            fit: BoxFit.cover,
          ),
        ),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black.withOpacity(0.7),
                Colors.black.withOpacity(0.5),
              ],
            ),
          ),
          child: SafeArea(
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'iTravel',
                                  style: TextStyle(
                                    fontSize: 32,
                                    fontWeight: FontWeight.bold,
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.primary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Hello, $userName',
                                  style: Theme.of(
                                    context,
                                  ).textTheme.titleMedium,
                                ),
                              ],
                            ),
                            Container(
                              decoration: BoxDecoration(
                                color: AppTheme.darkSurface,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.secondary,
                                ),
                              ),
                              child: IconButton(
                                icon: const Icon(Icons.style),
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          const TinderCardsScreen(),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),

                        // Carousel Banner
                        CarouselSlider(
                          carouselController: _carouselController,
                          options: CarouselOptions(
                            height: 200,
                            viewportFraction: 1.0,
                            autoPlay: true,
                            autoPlayInterval: const Duration(seconds: 4),
                            autoPlayAnimationDuration: const Duration(
                              milliseconds: 800,
                            ),
                            autoPlayCurve: Curves.fastOutSlowIn,
                            enlargeCenterPage: false,
                            onPageChanged: (index, reason) {
                              setState(() {
                                _currentBannerIndex = index;
                              });
                            },
                          ),
                          items: banners.map((banner) {
                            return Builder(
                              builder: (BuildContext context) {
                                return Container(
                                  width: MediaQuery.of(context).size.width,
                                  margin: const EdgeInsets.symmetric(
                                    horizontal: 5.0,
                                  ),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(20),
                                    image: DecorationImage(
                                      image:
                                          (banner['image']!.startsWith(
                                                'http',
                                              ) ||
                                              banner['image']!.startsWith(
                                                'https',
                                              ))
                                          ? NetworkImage(
                                              banner['image']!,
                                            ) // ✅ صور من Firestore
                                          : AssetImage(banner['image']!)
                                                as ImageProvider, // ✅ صور محلية
                                      fit: BoxFit.cover,
                                    ),
                                    border: Border.all(
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.secondary,
                                      width: 1,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppTheme.primaryGold.withOpacity(
                                          0.2,
                                        ),
                                        blurRadius: 10,
                                        offset: const Offset(0, 5),
                                      ),
                                    ],
                                  ),
                                  child: Stack(
                                    children: [
                                      // Gradient overlay
                                      Container(
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(
                                            20,
                                          ),
                                          gradient: LinearGradient(
                                            begin: Alignment.centerLeft,
                                            end: Alignment.centerRight,
                                            colors: [
                                              Colors.black.withOpacity(0.8),
                                              Colors.transparent,
                                            ],
                                          ),
                                        ),
                                      ),
                                      // Content
                                      Padding(
                                        padding: const EdgeInsets.all(20.0),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            // Text content at top
                                            Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  banner['title']!,
                                                  style: TextStyle(
                                                    color: Theme.of(
                                                      context,
                                                    ).colorScheme.primary,
                                                    fontSize: 22,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                                const SizedBox(height: 8),
                                                Text(
                                                  banner['subtitle']!,
                                                  style: const TextStyle(
                                                    color: Colors.white70,
                                                    fontSize: 14,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            // Button at bottom
                                            Container(
                                              width: 120,
                                              decoration: BoxDecoration(
                                                gradient:
                                                    AppTheme.goldenGradient,
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                                boxShadow: [
                                                  BoxShadow(
                                                    color: Colors.blue
                                                        .withOpacity(0.3),
                                                    blurRadius: 8,
                                                    offset: const Offset(0, 4),
                                                  ),
                                                ],
                                              ),
                                              child: ElevatedButton(
                                                onPressed: () {
                                                  if (banner.containsKey(
                                                    'id',
                                                  )) {
                                                    // Navigate to Booking Form
                                                    Navigator.push(
                                                      context,
                                                      MaterialPageRoute(
                                                        builder: (context) => BookingFormScreen(
                                                          placeId:
                                                              banner['id']!,
                                                          placeName:
                                                              banner['title']!,
                                                          placeImageUrl:
                                                              banner['image']!,
                                                          // Assuming basic ticket price or passed from data
                                                          // For now, we don't have price in banner map,
                                                          // but we can fetch it or default it.
                                                          // Ideally we pass full place object, but for now ID is minimal.
                                                          ticketPrice:
                                                              banner['price'],
                                                        ),
                                                      ),
                                                    );
                                                  } else {
                                                    ScaffoldMessenger.of(
                                                      context,
                                                    ).showSnackBar(
                                                      const SnackBar(
                                                        content: Text(
                                                          'Offer details unavailable',
                                                        ),
                                                      ),
                                                    );
                                                  }
                                                },
                                                style: ElevatedButton.styleFrom(
                                                  backgroundColor:
                                                      Colors.transparent,
                                                  shadowColor:
                                                      Colors.transparent,
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          8,
                                                        ),
                                                  ),
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 16,
                                                        vertical: 8,
                                                      ),
                                                ),
                                                child: const Text(
                                                  'Book now',
                                                  style: TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 14,
                                                    color: Colors.white,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 12),

                        // Carousel Indicators
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: banners.asMap().entries.map((entry) {
                            return GestureDetector(
                              onTap: () =>
                                  _carouselController.animateToPage(entry.key),
                              child: Container(
                                width: 8.0,
                                height: 8.0,
                                margin: const EdgeInsets.symmetric(
                                  vertical: 8.0,
                                  horizontal: 4.0,
                                ),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: _currentBannerIndex == entry.key
                                      ? Theme.of(context).colorScheme.primary
                                      : Colors.grey.withOpacity(0.4),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                ),

                // Popular Places Grid
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Text(
                      'Popular Places',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.all(16.0),
                  sliver: SliverGrid(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 0.75,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                        ),
                    delegate: SliverChildBuilderDelegate((context, index) {
                      if (index >= firestorePopularPlaces.length) {
                        return Container(); // أو placeholder
                      }

                      final place = firestorePopularPlaces[index];
                      return GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => PlaceDetailsScreen(
                                placeId:
                                    place['id']?.toString() ??
                                    '', // ✅ ID من Firestore
                              ),
                            ),
                          );
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: AppTheme.darkSurface,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: AppTheme.primaryGold.withOpacity(0.2),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Stack(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(16),
                                child: ImageHelper.buildImage(
                                  place['imageUrl']?.toString() ??
                                      'assets/images/default_image.png',
                                  width: double.infinity,
                                  height: double.infinity,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(16),
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Colors.transparent,
                                      Colors.black.withOpacity(0.8),
                                    ],
                                  ),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(12.0),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      place['name']?.toString() ??
                                          'Unknown Place',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      place['location']?.toString() ??
                                          place['governorate']?.toString() ??
                                          '',
                                      style: const TextStyle(
                                        color: Colors.white70,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }, childCount: firestorePopularPlaces.length),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
