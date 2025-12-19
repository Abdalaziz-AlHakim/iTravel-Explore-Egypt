import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../theme/app_theme.dart';
import '../utils/image_helper.dart';
import '../services/favorites_manager.dart';
import '../repositories/places_repository.dart'; // Unified source
// import '../models/governorate.dart'; // Still needed for Place class if we map back, but better to use Maps
import 'place_details_screen.dart';
import 'booking/booking_form_screen.dart';

class TinderCardsScreen extends StatefulWidget {
  const TinderCardsScreen({super.key});

  @override
  State<TinderCardsScreen> createState() => _TinderCardsScreenState();
}

class _TinderCardsScreenState extends State<TinderCardsScreen>
    with TickerProviderStateMixin {
  // Use Maps to preserve the Unified ID from Repository
  late List<Map<String, dynamic>> _places;
  int _currentIndex = 0;
  Offset _dragOffset = Offset.zero;
  AnimationController? _animationController;
  double _rotation = 0.0;

  @override
  void initState() {
    super.initState();

    // 1. Get unified places from Repository (single source of truth)
    final placesRepo = context.read<PlacesRepository>();
    // Make a copy to shuffle
    final allPlaces = List<Map<String, dynamic>>.from(placesRepo.allPlaces);

    // 2. Get current favorites
    final favoritesManager = context.read<FavoritesManager>();
    final favoriteIds = favoritesManager.favoriteIds;

    // 3. Filter out places that are already favorited
    // NOW we can check against the REAL UNIFIED ID
    _places = allPlaces.where((place) {
      final placeId = place['id'].toString();
      return !favoriteIds.contains(placeId);
    }).toList();

    _places.shuffle(); // Shuffle for random discovery
  }

  @override
  void dispose() {
    _animationController?.dispose();
    super.dispose();
  }

  void _onPanStart(DragStartDetails details) {
    _animationController?.stop();
  }

  void _onPanUpdate(DragUpdateDetails details) {
    setState(() {
      _dragOffset += details.delta;
      _rotation = _dragOffset.dx / 1000; // Rotate based on horizontal drag
    });
  }

  void _onPanEnd(DragEndDetails details) {
    final double threshold = 100.0;
    final double upThreshold = -100.0;

    if (_dragOffset.dy < upThreshold) {
      // Swipe Up - Favorite
      _swipeUp();
    } else if (_dragOffset.dx > threshold) {
      // Swipe Right - Pending Tour
      _swipeRight();
    } else if (_dragOffset.dx < -threshold) {
      // Swipe Left - Ignore
      _swipeLeft();
    } else {
      // Return to center
      _resetCard();
    }
  }

  void _swipeUp() {
    final place = _places[_currentIndex];
    final placeId = place['id']; // Unified ID
    // place is already a map with full details from repo
    context.read<FavoritesManager>().toggleFavorite(placeId, place);
    _showSnackBar('Added to Favorites', Icons.favorite, Colors.red);
    _animateOut(const Offset(0, -1000));
  }

  void _swipeRight() {
    final placeMap = _places[_currentIndex];

    // Navigate directly to booking form
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BookingFormScreen(
          placeId: placeMap['id'].toString(),
          placeName: placeMap['name'],
          placeImageUrl: placeMap['imageUrl'],
          ticketPrice: placeMap['ticketPrice']?.toString(),
        ),
      ),
    );
    _animateOut(const Offset(1000, 0));
  }

  void _swipeLeft() {
    _showSnackBar('Ignored', Icons.close, Colors.grey);
    _animateOut(const Offset(-1000, 0));
  }

  void _resetCard() {
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );

    final startOffset = _dragOffset;
    final startRotation = _rotation;

    final animation = CurvedAnimation(
      parent: _animationController!,
      curve: Curves.easeOut,
    );

    animation.addListener(() {
      setState(() {
        _dragOffset = Offset.lerp(startOffset, Offset.zero, animation.value)!;
        _rotation = lerpDouble(startRotation, 0.0, animation.value)!;
      });
    });

    _animationController!.forward();
  }

  void _animateOut(Offset targetOffset) {
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );

    final startOffset = _dragOffset;
    final animation = CurvedAnimation(
      parent: _animationController!,
      curve: Curves.easeIn,
    );

    animation.addListener(() {
      setState(() {
        _dragOffset = Offset.lerp(startOffset, targetOffset, animation.value)!;
      });
    });

    animation.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        setState(() {
          _currentIndex++;
          _dragOffset = Offset.zero;
          _rotation = 0.0;
        });
      }
    });

    _animationController!.forward();
  }

  void _showSnackBar(String message, IconData icon, Color color) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(icon, color: Colors.white),
            const SizedBox(width: 12),
            Text(message),
          ],
        ),
        backgroundColor: color.withOpacity(0.9),
        duration: const Duration(milliseconds: 1000),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  // Not needed anymore: _generatePlaceId
  // Not needed anymore: _placeToMap

  double? lerpDouble(double a, double b, double t) {
    return a + (b - a) * t;
  }

  @override
  Widget build(BuildContext context) {
    if (_currentIndex >= _places.length) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Discover Places'),
          backgroundColor: Colors.transparent,
          elevation: 0,
        ),
        body: const Center(
          child: Text(
            'No more places to discover!',
            style: TextStyle(color: Colors.white, fontSize: 18),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Discover Places'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      extendBodyBehindAppBar: true,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/tindercard_bg.jpg'),
            fit: BoxFit.cover,
          ),
        ),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black.withOpacity(0.6),
                Colors.black.withOpacity(0.4),
              ],
            ),
          ),
          child: Stack(
            children: [
              // Instructions Overlay (Bottom)
              Positioned(
                bottom: 30,
                left: 0,
                right: 0,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildInstruction(
                      Icons.close,
                      'Ignore',
                      Colors.grey,
                      _swipeLeft,
                    ),
                    _buildInstruction(
                      Icons.favorite,
                      'Favorite',
                      Colors.red,
                      _swipeUp,
                    ),
                    _buildInstruction(
                      Icons.calendar_today,
                      'Book Now',
                      Colors.green,
                      _swipeRight,
                    ),
                  ],
                ),
              ),

              // Card Stack
              Align(
                alignment: const Alignment(0, -0.1),
                child: SizedBox(
                  height: MediaQuery.of(context).size.height * 0.6,
                  width: MediaQuery.of(context).size.width * 0.9,
                  child: Stack(
                    children: [
                      // Next Card (Background)
                      if (_currentIndex + 1 < _places.length)
                        Transform.scale(
                          scale: 0.95,
                          child: _buildCard(_places[_currentIndex + 1]),
                        ),

                      // Current Card (Foreground)
                      GestureDetector(
                        onPanStart: _onPanStart,
                        onPanUpdate: _onPanUpdate,
                        onPanEnd: _onPanEnd,
                        child: Transform.translate(
                          offset: _dragOffset,
                          child: Transform.rotate(
                            angle: _rotation,
                            child: _buildCard(_places[_currentIndex]),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCard(Map<String, dynamic> place) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
                PlaceDetailsScreen(placeId: place['id'], placeData: place),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.darkSurface, // Fix transparency
          borderRadius: BorderRadius.circular(24),
          image: DecorationImage(
            image: ImageHelper.getImageProvider(place['imageUrl']),
            fit: BoxFit.cover,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.5),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Colors.black.withOpacity(0.9)],
                  stops: const [0.6, 1.0],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    place['name'],
                    style: const TextStyle(
                      color: AppTheme.primaryGold,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    place['location'],
                    style: const TextStyle(color: Colors.white70, fontSize: 16),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const Icon(
                        Icons.star,
                        color: AppTheme.primaryGold,
                        size: 20,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        place['rating'].toString(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // Swipe Indicators removed as requested
          ],
        ),
      ),
    );
  }

  Widget _buildInstruction(
    IconData icon,
    String label,
    Color color,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withOpacity(0.1),
              border: Border.all(color: color.withOpacity(0.5)),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(height: 8),
          Text(label, style: TextStyle(color: color, fontSize: 12)),
        ],
      ),
    );
  }
}
