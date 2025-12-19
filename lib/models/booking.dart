import 'package:cloud_firestore/cloud_firestore.dart';

class Booking {
  final String id;
  final String userId;
  final String placeId;
  final String placeName;
  final String placeImageUrl;

  // 1. Traveler Info
  final String fullName;
  final String dob; // stored as string for simplicity in form, or ISO date
  final String nationality;
  final String passportNumber;
  final String contactNumber;
  final String email;

  // 2. Travel Info
  final DateTime bookingDate;
  final String pickupLocation;
  final String duration; // e.g. "2 hours", "Full Day"

  // 3. Ticket Info
  final String ticketType; // Adult, Child, Student
  final int quantity;
  final double totalPrice;
  final String currency;
  final String? promoCode;

  // 4. Payment Info
  final String paymentMethod; // "Credit Card", "Wallet"
  final String? cardLast4; // For display: "**** 1234"
  final String billingAddress;

  // 5. Confirmation
  final String bookingReference; // Unique Ref like IT-83921
  final DateTime createdAt;

  // 6. Optional / Add-ons
  final bool includeInsurance;
  final bool includeGuide;
  final bool includeMeals;
  final String? notes;
  final List<Map<String, dynamic>>? guests; // List of {name, ticketType, age}

  Booking({
    required this.id,
    required this.userId,
    required this.placeId,
    required this.placeName,
    required this.placeImageUrl,
    required this.fullName,
    required this.dob,
    required this.nationality,
    required this.passportNumber,
    required this.contactNumber,
    required this.email,
    required this.bookingDate,
    required this.pickupLocation,
    required this.duration,
    required this.ticketType,
    required this.quantity,
    required this.totalPrice,
    this.currency = 'EGP',
    this.promoCode,
    required this.paymentMethod,
    this.cardLast4,
    required this.billingAddress,
    required this.bookingReference,
    required this.createdAt,
    this.includeInsurance = false,
    this.includeGuide = false,
    this.includeMeals = false,
    this.notes,
    this.guests,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'placeId': placeId,
      'placeName': placeName,
      'placeImageUrl': placeImageUrl,
      'fullName': fullName,
      'dob': dob,
      'nationality': nationality,
      'passportNumber': passportNumber,
      'contactNumber': contactNumber,
      'email': email,
      'bookingDate': Timestamp.fromDate(bookingDate),
      'pickupLocation': pickupLocation,
      'duration': duration,
      'ticketType': ticketType,
      'quantity': quantity,
      'totalPrice': totalPrice,
      'currency': currency,
      'promoCode': promoCode,
      'paymentMethod': paymentMethod,
      'cardLast4': cardLast4,
      'billingAddress': billingAddress,
      'bookingReference': bookingReference,
      'createdAt': Timestamp.fromDate(createdAt),
      'includeInsurance': includeInsurance,
      'includeGuide': includeGuide,
      'includeMeals': includeMeals,
      'notes': notes,
      'guests': guests,
    };
  }

  factory Booking.fromMap(Map<String, dynamic> map, String docId) {
    return Booking(
      id: docId,
      userId: map['userId'] ?? '',
      placeId: map['placeId'] ?? '',
      placeName: map['placeName'] ?? '',
      placeImageUrl: map['placeImageUrl'] ?? '',
      fullName: map['fullName'] ?? '',
      dob: map['dob'] ?? '',
      nationality: map['nationality'] ?? '',
      passportNumber: map['passportNumber'] ?? '',
      contactNumber: map['contactNumber'] ?? '',
      email: map['email'] ?? '',
      bookingDate: (map['bookingDate'] as Timestamp).toDate(),
      pickupLocation: map['pickupLocation'] ?? '',
      duration: map['duration'] ?? '',
      ticketType: map['ticketType'] ?? '',
      quantity: map['quantity'] ?? 1,
      totalPrice: (map['totalPrice'] as num).toDouble(),
      currency: map['currency'] ?? 'EGP',
      promoCode: map['promoCode'],
      paymentMethod: map['paymentMethod'] ?? '',
      cardLast4: map['cardLast4'],
      billingAddress: map['billingAddress'] ?? '',
      bookingReference: map['bookingReference'] ?? '',
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      includeInsurance: map['includeInsurance'] ?? false,
      includeGuide: map['includeGuide'] ?? false,
      includeMeals: map['includeMeals'] ?? false,
      notes: map['notes'],
      guests: map['guests'] != null
          ? List<Map<String, dynamic>>.from(map['guests'])
          : null,
    );
  }
}
