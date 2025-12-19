import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/booking.dart';
import '../models/governorate.dart'; // for Place class access if needed

class BookingsRepository extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  List<Booking> _bookings = [];
  bool _isLoading = false;

  List<Booking> get bookings => _bookings;
  bool get isLoading => _isLoading;

  // Fetch all bookings for the current user
  Future<void> fetchBookings() async {
    final user = _auth.currentUser;
    if (user == null) {
      _bookings = [];
      notifyListeners();
      return;
    }

    _isLoading = true;
    notifyListeners();

    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('bookings')
          .orderBy('bookingDate', descending: true)
          .get();

      _bookings = snapshot.docs
          .map((doc) => Booking.fromMap(doc.data(), doc.id))
          .toList();
      print('✅ [BOOKINGS] Fetched ${_bookings.length} bookings');
    } catch (e) {
      print('❌ [BOOKINGS] Error fetching bookings: $e');
      _bookings = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Add a new booking
  Future<bool> addBooking(Booking booking) async {
    final user = _auth.currentUser;
    if (user == null) return false;

    _isLoading = true;
    notifyListeners();

    try {
      // Use the ID from the Booking object if set, otherwise auto-id
      // Ideally, let Firestore generate ID or we pre-generate.
      // The Booking model expects an ID.
      // We'll use .doc(booking.id).set(...)

      await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('bookings')
          .doc(booking.id)
          .set(booking.toMap());

      await fetchBookings(); // Refresh list
      print('✅ [BOOKINGS] Added booking: ${booking.bookingReference}');
      return true;
    } catch (e) {
      print('❌ [BOOKINGS] Error adding booking: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Add pending booking (Legacy support or quick add)
  // Converting this to comply with new model - largely skeletal for now
  Future<void> addPendingBooking(Place place) async {
    // This is a minimal booking used by Tinder Cards swipe right
    final user = _auth.currentUser;
    if (user == null) return;

    final docRef = _firestore
        .collection('users')
        .doc(user.uid)
        .collection('bookings')
        .doc();

    final newBooking = Booking(
      id: docRef.id,
      userId: user.uid,
      placeId:
          'tinder_swipe_${DateTime.now().millisecondsSinceEpoch}', // Placeholder
      placeName: place.name,
      placeImageUrl: place.imageUrl,
      fullName: user.displayName ?? 'Traveler',
      dob: '',
      nationality: '',
      passportNumber: '',
      contactNumber: '',
      email: user.email ?? '',
      bookingDate: DateTime.now().add(const Duration(days: 7)), // Tentative
      pickupLocation: 'TBD',
      duration: 'Flexible',
      ticketType: 'Standard',
      quantity: 1,
      totalPrice: place.ticketPrice.isNotEmpty
          ? double.tryParse(
                  place.ticketPrice.replaceAll(RegExp(r'[^0-9.]'), ''),
                ) ??
                0.0
          : 0.0,
      paymentMethod: 'Pending',
      billingAddress: '',
      bookingReference:
          'PEND-${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}',
      createdAt: DateTime.now(),
      notes: 'Added via Discover Swipe',
    );

    await addBooking(newBooking);
  }

  // Delete a booking
  Future<bool> deleteBooking(String bookingId) async {
    final user = _auth.currentUser;
    if (user == null) return false;

    try {
      await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('bookings')
          .doc(bookingId)
          .delete();

      _bookings.removeWhere((b) => b.id == bookingId);
      notifyListeners();
      print('✅ [BOOKINGS] Deleted booking: $bookingId');
      return true;
    } catch (e) {
      print('❌ [BOOKINGS] Error deleting booking: $e');
      return false;
    }
  }
}
