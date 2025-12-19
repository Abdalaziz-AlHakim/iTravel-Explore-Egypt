import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../data/egypt_data.dart';

class PlacesRepository extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  List<Map<String, dynamic>> _allPlaces = [];
  bool _isLoading = true;

  List<Map<String, dynamic>> get allPlaces => _allPlaces;
  PlacesRepository() {
    _loadPlacesFromFirestore();
  }

  List<Map<String, dynamic>> get popularPlaces => _allPlaces;
  bool get isLoading => _isLoading;

  // 🔥 جلب البيانات من Firestore
  Future<void> _loadPlacesFromFirestore() async {
    print('🔍 [FIREBASE-PLACES] جاري تحميل الأماكن من Firestore...');

    try {
      // 1. محاولة الاتصال بـ Firestore
      final snapshot = await _firestore.collection('places').get();

      // 2. التأكد من وجود بيانات
      if (snapshot.docs.isEmpty) {
        print(
          '⚠️ [FIREBASE-PLACES] تنبيه: collection "places" فارغ في Firebase!',
        );
        print('   ⚠️ قم بإضافة أماكن إلى Firestore أولاً');
        _allPlaces = []; // لا تستخدم بيانات محلية!
      } else {
        // 3. تحويل بيانات Firebase
        _allPlaces = snapshot.docs.map((doc) {
          final data = doc.data();
          // 🔍 DEBUG: شوف شكل البيانات
          print('🔍 [REPO] بيانات المكان من Firebase:');
          print('   - coordinates object: ${data['coordinates']}');
          print('   - latitude field: ${data['latitude']}');
          print('   - longitude field: ${data['longitude']}');
          return {
            'id': doc.id,
            'name': data['name'] ?? 'اسم غير معروف',
            'arabicName': data['arabicName'] ?? data['name'] ?? '',
            'description': data['description'] ?? 'لا يوجد وصف',
            'imageUrl': data['imageUrl'] ?? 'assets/images/default_image.png',
            'rating': (data['rating'] as num?)?.toDouble() ?? 0.0,
            'governorate': data['governorate'] ?? '',
            'location': data['location'] ?? data['governorate'] ?? '',
            'history': data['history'] ?? data['description'] ?? '',
            'ticketPrice': data['ticketPrice'] ?? 'غير محدد',
            'contact': data['contact'] ?? 'غير متوفر',
            'category': data['category'] ?? 'عام',
            'openingHours': data['openingHours'] ?? '9:00 AM - 5:00 PM',
            'website': data['website'] ?? '',
            // 🔐 إحداثيات الخريطة في كائن منفصل
            'coordinates': {
              'latitude': (data['latitude'] as num?)?.toDouble() ?? 0.0,
              'longitude': (data['longitude'] as num?)?.toDouble() ?? 0.0,
            },
          };
        }).toList();

        print(
          '✅ [FIREBASE-PLACES] تم تحميل ${_allPlaces.length} مكان من Firebase',
        );

        // 4. 🔄 دمج البيانات المحلية (De-duplication Logic)
        print('🔄 [REPO] جاري دمج البيانات المحلية...');

        // Create a set of normalized Firestore names for checking duplicates
        final firestoreNames = _allPlaces
            .map((p) => p['name'].toString().toLowerCase().trim())
            .toSet();

        // Flatten local places
        final localPlaces = EgyptData.governorates
            .expand((g) => g.places)
            .toList();
        int addedLocalCount = 0;

        for (final localPlace in localPlaces) {
          final normalizedName = localPlace.name.toLowerCase().trim();

          // Only add if not already in Firestore (prevents duplicates like Bib Alex)
          if (!firestoreNames.contains(normalizedName)) {
            // Generate a consistent ID for local places
            final localId = 'local_${normalizedName.replaceAll(' ', '_')}';

            _allPlaces.add({
              'id': localId,
              'name': localPlace.name,
              'arabicName': localPlace.name, // Fallback
              'description': localPlace.description,
              'imageUrl': localPlace.imageUrl,
              'rating': localPlace.rating,
              'governorate': '', // Could infer from location
              'location': localPlace.location,
              'history': localPlace.history,
              'ticketPrice': localPlace.ticketPrice,
              'contact': localPlace.contactInfo,
              'category': 'General', // Default
              'openingHours': '9:00 AM - 5:00 PM',
              'website': '',
              'coordinates': {
                // Local data doesn't have coords, use 0,0 or handling needed
                'latitude': 0.0,
                'longitude': 0.0,
              },
            });
            addedLocalCount++;
          }
        }

        print('✅ [REPO] تم دمج $addedLocalCount مكان محلي (new uniqueness)');
        print('📊 [REPO] إجمالي الأماكن الآن: ${_allPlaces.length}');
      }

      _isLoading = false;
      notifyListeners();
    } catch (error) {
      // 4. في حالة الخطأ - لا تستخدم بيانات محلية!
      print('❌ [FIREBASE-PLACES] خطأ في Firestore: $error');
      print('   🔧 الحلول الممكنة:');
      print('   1. تحقق من اتصال الإنترنت');
      print('   2. تحقق من Firestore Security Rules');
      print('   3. تأكد من وجود collection "places" في Firebase');

      _allPlaces = []; // ⬅️ فارغ بدلاً من بيانات محلية
      _isLoading = false;
      notifyListeners();

      throw Exception('لا يمكن تحميل الأماكن من السحابة'); // ⬅️ يظهر للمستخدم
    }
  }

  // 🔍 البحث في البيانات
  List<Map<String, dynamic>> searchPlaces(String query) {
    if (query.isEmpty) return _allPlaces;

    return _allPlaces.where((place) {
      final name = place['name']?.toString().toLowerCase() ?? '';
      final arabicName = place['arabicName']?.toString().toLowerCase() ?? '';
      final description = place['description']?.toString().toLowerCase() ?? '';
      final search = query.toLowerCase();

      return name.contains(search) ||
          arabicName.contains(search) ||
          description.contains(search);
    }).toList();
  }

  // 🏷️ فلترة حسب الفئة
  List<Map<String, dynamic>> getPlacesByCategory(String category) {
    if (category == 'All') return _allPlaces;

    final searchCategory = category.toLowerCase();

    return _allPlaces.where((place) {
      final String placeCategory = (place['category']?.toString() ?? '')
          .toLowerCase();
      final String name = (place['name']?.toString() ?? '').toLowerCase();
      final String description = (place['description']?.toString() ?? '')
          .toLowerCase();
      final String history = (place['history']?.toString() ?? '').toLowerCase();

      // 1. Direct match
      if (placeCategory == searchCategory) return true;

      // 2. Smart Inference (fallback if category is missing/generic)
      if (searchCategory == 'pharaonic') {
        return name.contains('pyramid') ||
            name.contains('temple') ||
            name.contains('tomb') ||
            name.contains('valley') ||
            name.contains('karnak') ||
            name.contains('sphinx') ||
            name.contains('abu simbel') ||
            description.contains('pharaoh') ||
            history.contains('ancient egypt') ||
            history.contains('bc');
      }

      if (searchCategory == 'islamic') {
        return name.contains('mosque') ||
            name.contains('citadel') ||
            name.contains('bazaar') ||
            name.contains('khan') ||
            name.contains('salah') ||
            description.contains('islamic') ||
            history.contains('mamluk') ||
            history.contains('ottoman');
      }

      if (searchCategory == 'museum') {
        return name.contains('museum') ||
            name.contains('library') ||
            name.contains('bibliotheca');
      }

      if (searchCategory == 'natural') {
        return name.contains('park') ||
            name.contains('island') ||
            name.contains('bay') ||
            name.contains('oasis') ||
            name.contains('mount') ||
            description.contains('natural') ||
            place['location'].toString().toLowerCase().contains('sinai');
      }

      if (searchCategory == 'resort') {
        return name.contains('resort') ||
            name.contains('beach') ||
            name.contains('hotel') ||
            description.contains('resort') ||
            place['governorate'].toString().toLowerCase().contains('sharm') ||
            place['governorate'].toString().toLowerCase().contains('hurghada');
      }

      return false;
    }).toList();
  }

  // 🏷️ فلترة حسب الفئة
  // 📍 جلب مكان بالـ ID
  Future<Map<String, dynamic>?> getPlaceById(String placeId) async {
    try {
      final doc = await _firestore.collection('places').doc(placeId).get();
      if (doc.exists) {
        final data = doc.data()!;

        // 🔥 الحل: جيب الإحداثيات من الـ coordinates object
        Map<String, dynamic>? coordinates = data['coordinates'];

        return {
          'id': doc.id,
          'name': data['name'] ?? '',
          'arabicName': data['arabicName'] ?? '',
          'description': data['description'] ?? '',
          'imageUrl': data['imageUrl'] ?? '',
          'rating': (data['rating'] as num?)?.toDouble() ?? 0.0,
          'governorate': data['governorate'] ?? '',
          'location': data['location'] ?? '',
          'history': data['history'] ?? '',
          'ticketPrice': data['ticketPrice'] ?? '',
          'contact': data['contact'] ?? '',
          'category': data['category'] ?? '',
          'openingHours': data['openingHours'] ?? '',
          'website': data['website'] ?? '',
          'isVerified': data['isVerified'] ?? false,
          // 🔐 إحداثيات الخريطة
          'coordinates':
              coordinates ??
              {
                'latitude': (data['latitude'] as num?)?.toDouble() ?? 0.0,
                'longitude': (data['longitude'] as num?)?.toDouble() ?? 0.0,
              },
        };
      }
      return null;
    } catch (error) {
      print('Error getting place by ID: $error');
      return null;
    }
  }
}
