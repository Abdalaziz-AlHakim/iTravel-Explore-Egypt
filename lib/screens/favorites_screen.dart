import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/favorites_manager.dart';
import '../theme/app_theme.dart';
import 'place_details_screen.dart' show PlaceDetailsScreen;
import '../utils/image_helper.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  Map<String, Map<String, dynamic>> _favoritePlaces = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadFavoritePlaces();
  }

  Future<void> _loadFavoritePlaces() async {
    final favoritesManager = Provider.of<FavoritesManager>(
      context,
      listen: false,
    );

    setState(() {
      _isLoading = true;
    });

    // Get favorite places directly from Firestore favorites collection
    final favoritePlaces = await favoritesManager.getFavoritePlaces();

    final Map<String, Map<String, dynamic>> loadedPlaces = {};
    for (final place in favoritePlaces) {
      loadedPlaces[place['id']] = place;
    }

    setState(() {
      _favoritePlaces = loadedPlaces;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'My Favorites',
          style: TextStyle(color: AppTheme.primaryGold),
        ),
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: AppTheme.primaryGold),
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/favorites_bg.jpg'),
            fit: BoxFit.cover,
          ),
        ),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [const Color(0x99000000), const Color(0x66000000)],
            ),
          ),
          child: _isLoading
              ? const Center(
                  child: CircularProgressIndicator(color: AppTheme.primaryGold),
                )
              : Consumer<FavoritesManager>(
                  builder: (context, favoritesManager, child) {
                    final favoriteIds =
                        favoritesManager.favoriteIds; // ✅ غيرنا هنا أيضاً

                    if (favoriteIds.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.favorite_border,
                              size: 64,
                              color: Colors.grey[600],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No favorites yet',
                              style: Theme.of(context).textTheme.titleLarge
                                  ?.copyWith(color: Colors.grey[600]),
                            ),
                          ],
                        ),
                      );
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: favoriteIds.length,
                      itemBuilder: (context, index) {
                        final placeId = favoriteIds[index];
                        final place = _favoritePlaces[placeId];

                        if (place == null) {
                          return Container();
                        }

                        return Card(
                          color: AppTheme.darkSurface,
                          margin: const EdgeInsets.only(bottom: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                            side: BorderSide(
                              color: Theme.of(context).colorScheme.secondary,
                              width: 0.5,
                            ),
                          ),
                          child: ListTile(
                            contentPadding: const EdgeInsets.all(8),
                            leading: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: ImageHelper.buildImage(
                                place['imageUrl']?.toString() ??
                                    'assets/images/default_image.png',
                                width: 80,
                                height: 80,
                                fit: BoxFit.cover,
                              ),
                            ),
                            title: Text(
                              place['name']?.toString() ?? 'Unknown Place',
                              style: const TextStyle(
                                color: AppTheme.primaryGold,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Text(
                              place['location']?.toString() ?? '',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: Colors.white70),
                            ),
                            trailing: IconButton(
                              icon: const Icon(
                                Icons.delete_outline,
                                color: Colors.red,
                              ),
                              onPressed: () {
                                favoritesManager.toggleFavorite(placeId);
                                _loadFavoritePlaces();
                              },
                            ),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => PlaceDetailsScreen(
                                    placeId: placeId,
                                    placeData: place, // ✅ Pass full data
                                  ),
                                ),
                              );
                            },
                          ),
                        );
                      },
                    );
                  },
                ),
        ),
      ),
    );
  }
}
