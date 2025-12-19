import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FavoritesManager extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  final List<String> _favoriteIds = [];
  bool _isLoading = false;

  List<String> get favoriteIds => List.unmodifiable(_favoriteIds);
  bool get isLoading => _isLoading;

  /// Load favorites from Firestore for the current user
  Future<void> loadFavorites() async {
    final user = _auth.currentUser;
    if (user == null) {
      _favoriteIds.clear();
      notifyListeners();
      return;
    }

    _isLoading = true;
    notifyListeners();

    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('favorites')
          .get();

      _favoriteIds.clear();
      for (var doc in snapshot.docs) {
        _favoriteIds.add(doc.id);
      }

      debugPrint('✅ Loaded ${_favoriteIds.length} favorites from Firestore');
    } catch (e) {
      debugPrint('❌ Error loading favorites: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Get all favorite places with full data from Firestore
  Future<List<Map<String, dynamic>>> getFavoritePlaces() async {
    final user = _auth.currentUser;
    if (user == null) return [];

    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('favorites')
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        String imageUrl = data['imageUrl'] ?? '';

        // Fix legacy data that might have incorrect paths
        if (imageUrl.isNotEmpty &&
            !imageUrl.startsWith('http') &&
            !imageUrl.startsWith('assets/')) {
          imageUrl = 'assets/$imageUrl';
        }

        return {
          'id': doc.id,
          'name': data['name'] ?? '',
          'arabicName': data['arabicName'] ?? '',
          'description': data['description'] ?? '',
          'imageUrl': imageUrl,
          'rating': (data['rating'] as num?)?.toDouble() ?? 0.0,
          'governorate': data['governorate'] ?? '',
          'location': (data['location']?.toString().isNotEmpty == true)
              ? data['location']
              : data['governorate'] ?? '',
          'history': data['history'] ?? '',
          'ticketPrice': data['ticketPrice'] ?? '',
          'contact': data['contact'] ?? data['contactInfo'] ?? '',
          'openingHours': data['openingHours'] ?? '',
          'category': data['category'] ?? '',
          'website': data['website'] ?? '',
          'coordinates': data['coordinates'] ?? {},
          'addedAt': data['addedAt'],
        };
      }).toList();
    } catch (e) {
      debugPrint('❌ Error getting favorite places: $e');
      return [];
    }
  }

  /// Toggle favorite status and sync with Firestore
  Future<void> toggleFavorite(
    String placeId, [
    Map<String, dynamic>? placeData,
  ]) async {
    final user = _auth.currentUser;

    if (_favoriteIds.contains(placeId)) {
      _favoriteIds.remove(placeId);
      notifyListeners();

      // Remove from Firestore if user is authenticated
      if (user != null) {
        await _removeFavoriteFromFirestore(user.uid, placeId);
      }
    } else {
      _favoriteIds.add(placeId);
      notifyListeners();

      // Save to Firestore if user is authenticated
      if (user != null && placeData != null) {
        await _saveFavoriteToFirestore(user.uid, placeId, placeData);
      }
    }
  }

  bool isFavorite(String placeId) {
    return _favoriteIds.contains(placeId);
  }

  /// Save favorite with complete place data to Firestore
  Future<void> _saveFavoriteToFirestore(
    String userId,
    String placeId,
    Map<String, dynamic> placeData,
  ) async {
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('favorites')
          .doc(placeId)
          .set({
            'placeId': placeId,
            'name': placeData['name'] ?? '',
            'arabicName': placeData['arabicName'] ?? placeData['name'] ?? '',
            'description': placeData['description'] ?? '',
            'imageUrl': placeData['imageUrl'] ?? '',
            'rating': placeData['rating'] ?? 0.0,
            'governorate': placeData['governorate'] ?? '',
            'location': placeData['location'] ?? placeData['governorate'] ?? '',
            'history': placeData['history'] ?? '',
            'ticketPrice': placeData['ticketPrice'] ?? '',
            'contact': placeData['contact'] ?? placeData['contactInfo'] ?? '',
            'openingHours': placeData['openingHours'] ?? '',
            'category': placeData['category'] ?? '',
            'website': placeData['website'] ?? '',
            'coordinates': placeData['coordinates'] ?? {},
            'addedAt': FieldValue.serverTimestamp(),
          });
      debugPrint('✅ Favorite saved to Firestore: $placeId');
    } catch (e) {
      debugPrint('❌ Error saving favorite: $e');
    }
  }

  /// Remove favorite from Firestore
  Future<void> _removeFavoriteFromFirestore(
    String userId,
    String placeId,
  ) async {
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('favorites')
          .doc(placeId)
          .delete();
      debugPrint('✅ Favorite removed from Firestore: $placeId');
    } catch (e) {
      debugPrint('❌ Error removing favorite: $e');
    }
  }

  /// Clear all local favorites (called on logout)
  void clearFavorites() {
    _favoriteIds.clear();
    notifyListeners();
  }
}
