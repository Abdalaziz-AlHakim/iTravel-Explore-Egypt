import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../repositories/places_repository.dart';
import '../utils/image_helper.dart';
import './place_details_screen.dart';
import 'features/search_results_map.dart';
import 'favorites_screen.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  String _selectedCategory = 'All';
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();
  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final placesRepository = Provider.of<PlacesRepository>(context);

    // 🔄 عرض loading أثناء جلب البيانات
    if (placesRepository.isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Explore Egypt'),
          automaticallyImplyLeading: false,
        ),
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.black87, Colors.black54],
            ),
          ),
          child: const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(color: Colors.amber),
                SizedBox(height: 20),
                Text(
                  'Loading amazing places...',
                  style: TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // 🔍 جلب البيانات بناءً على البحث والفئة
    List<Map<String, dynamic>> filteredPlaces = _searchQuery.isNotEmpty
        ? placesRepository.searchPlaces(_searchQuery)
        : placesRepository.getPlacesByCategory(_selectedCategory);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Explore Egypt'),
        automaticallyImplyLeading: false,
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(Icons.favorite_border, color: AppTheme.primaryGold),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const FavoritesScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/explore_bg.jpg'),
            fit: BoxFit.cover,
          ),
        ),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black.withValues(alpha: 0.7),
                Colors.black.withValues(alpha: 0.5),
              ],
            ),
          ),
          child: Column(
            children: [
              // 🔍 شريط البحث والفئات
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Search Bar
                    TextField(
                      controller: _searchController,
                      onChanged: (value) {
                        setState(() {
                          _searchQuery = value;
                        });
                      },
                      decoration: InputDecoration(
                        hintText: 'Search places, hotels...',
                        prefixIcon: Icon(
                          Icons.search,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        suffixIcon: _searchQuery.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear, size: 20),
                                color: Colors.white,
                                onPressed: () {
                                  setState(() {
                                    _searchQuery = '';
                                    _searchController.clear();
                                  });
                                },
                              )
                            : null,
                        filled: true,
                        fillColor: AppTheme.darkSurface,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        hintStyle: const TextStyle(color: Colors.grey),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                      ),
                      style: const TextStyle(color: Colors.white),
                    ),
                    const SizedBox(height: 20),

                    // 📂 الفئات
                    Text(
                      'Categories',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 45,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        physics: const BouncingScrollPhysics(),
                        children: [
                          _buildCategoryChip(context, 'All'),
                          _buildCategoryChip(context, 'Pharaonic'),
                          _buildCategoryChip(context, 'Islamic'),
                          _buildCategoryChip(context, 'Museum'),
                          _buildCategoryChip(context, 'Natural'),
                          _buildCategoryChip(context, 'Resort'),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // 📊 عرض عدد النتائج
                    // 📊 عرض عدد النتائج + زر الخريطة
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Popular Places',
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        Row(
                          children: [
                            Text(
                              '${filteredPlaces.length} places',
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(width: 10),
                            // ⭐ زر عرض النتائج على الخريطة
                            if (filteredPlaces.isNotEmpty &&
                                filteredPlaces.length < 20)
                              IconButton(
                                icon: const Icon(
                                  Icons.map,
                                  size: 20,
                                  color: Colors.amber,
                                ),
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => SearchResultsMapScreen(
                                        places: filteredPlaces,
                                        searchQuery: _searchQuery.isNotEmpty
                                            ? _searchQuery
                                            : _selectedCategory,
                                      ),
                                    ),
                                  );
                                },
                                tooltip: 'عرض النتائج على الخريطة',
                              ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // 🗺️ قائمة الأماكن
              Expanded(
                child: filteredPlaces.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.search_off,
                              color: Colors.grey,
                              size: 60,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              _searchQuery.isNotEmpty
                                  ? 'No results for "$_searchQuery"'
                                  : 'No places found in this category',
                              style: const TextStyle(
                                color: Colors.grey,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Try another search or category',
                              style: TextStyle(
                                color: Colors.grey[600],
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        itemCount: filteredPlaces.length,
                        itemBuilder: (context, index) {
                          final place = filteredPlaces[index];
                          return _buildPlaceCard(context, place);
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // 🏷️ شريط الفئات
  Widget _buildCategoryChip(BuildContext context, String label) {
    final isSelected = _selectedCategory == label;
    return Container(
      margin: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.black : Colors.white,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        selected: isSelected,
        onSelected: (selected) {
          setState(() {
            _selectedCategory = label;
            _searchQuery = '';
            _searchController.clear();
          });
        },
        backgroundColor: AppTheme.darkSurface,
        selectedColor: Colors.amber,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: isSelected ? Colors.amber : Colors.grey,
            width: isSelected ? 1.5 : 0.5,
          ),
        ),
      ),
    );
  }

  // 📱 كارت المكان
  Widget _buildPlaceCard(BuildContext context, Map<String, dynamic> place) {
    // 🔧 تحضير البيانات
    final String? description = place['description']?.toString();
    final String shortDescription = (description?.length ?? 0) > 100
        ? '${description!.substring(0, 100)}...'
        : description ?? 'No description available';

    final String? governorate = place['governorate']?.toString();
    final String? category = place['category']?.toString();
    final double rating = (place['rating'] as num?)?.toDouble() ?? 0.0;
    final String imageUrl = place['imageUrl']?.toString() ?? '';
    final String placeId = place['id']?.toString() ?? '';
    final String arabicName = place['arabicName']?.toString() ?? '';
    final String englishName = place['name']?.toString() ?? '';
    final String displayName = arabicName.isNotEmpty ? arabicName : englishName;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      color: AppTheme.darkSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: Theme.of(context).colorScheme.secondary.withValues(alpha: 0.3),
          width: 0.5,
        ),
      ),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => PlaceDetailsScreen(placeId: placeId),
            ),
          );
        },
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 🖼️ صورة المكان
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 100,
                  height: 100,
                  child: ImageHelper.buildImage(imageUrl, fit: BoxFit.cover),
                ),
              ),
              const SizedBox(width: 12),

              // 📝 معلومات المكان
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // الاسم
                    Text(
                      displayName,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),

                    // الوصف
                    Text(
                      shortDescription,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),

                    // 📍 الموقع والتقييم
                    Row(
                      children: [
                        if (governorate != null && governorate.isNotEmpty) ...[
                          const Icon(
                            Icons.location_on,
                            size: 14,
                            color: Colors.amber,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            // <-- allows text to shrink
                            child: Text(
                              governorate,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white60,
                                fontSize: 12,
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                        ],

                        const Icon(Icons.star, size: 14, color: Colors.amber),
                        const SizedBox(width: 4),
                        Flexible(
                          // <-- allows rating to shrink
                          child: Text(
                            rating.toStringAsFixed(1),
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white60,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const Spacer(),

                        if (category != null && category.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.3),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: Colors.amber.withValues(alpha: 0.5),
                                width: 0.5,
                              ),
                            ),
                            child: Text(
                              category.split(' ').first,
                              overflow: TextOverflow
                                  .ellipsis, // <-- ensure it does not expand
                              style: const TextStyle(
                                color: Colors.amber,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),

              // ➡️ سهم الانتقال
              const Padding(
                padding: EdgeInsets.only(left: 8),
                child: Icon(
                  Icons.arrow_forward_ios,
                  size: 16,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
