import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import 'dart:math';

import '../../theme/app_theme.dart';
import '../../models/booking.dart';
import '../../services/auth_service.dart';
import '../../repositories/bookings_repository.dart';
import 'booking_receipt_screen.dart';

class GuestDetails {
  String name;
  String ticketType;
  String idNumber;

  GuestDetails({
    required this.name,
    required this.ticketType,
    required this.idNumber,
  });
}

class BookingFormScreen extends StatefulWidget {
  final String placeId;
  final String placeName;
  final String placeImageUrl;
  final String? ticketPrice;

  const BookingFormScreen({
    super.key,
    required this.placeId,
    required this.placeName,
    required this.placeImageUrl,
    this.ticketPrice,
  });

  @override
  State<BookingFormScreen> createState() => _BookingFormScreenState();
}

class _BookingFormScreenState extends State<BookingFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _scrollController = ScrollController();

  // 1. Traveler Information Fields
  // fullName removal - using currentUser.displayName directly
  String _nationalityType = 'Foreigner'; // Defaults to Foreigner
  final _idNumberController = TextEditingController(); // Replaces passport
  final _contactController = TextEditingController();
  final _emailController = TextEditingController();
  DateTime? _dob;

  // 2. Travel Details Fields
  DateTime? _visitDate;
  TimeOfDay? _visitTime;
  String _pickupLocation = '';
  String _duration = 'Full Day';
  final List<String> _durationOptions = [
    'Full Day',
    'Half Day (Morning)',
    'Half Day (Evening)',
    '2 Hours',
  ];

  // 3. Ticket Information Fields
  // String _ticketType = 'Adult'; // Removed in favor of _guests list
  // int _quantity = 1; // Removed in favor of _guests list

  List<GuestDetails> _guests = [];
  // Nationality now uses _nationalityType directly for pricing

  double _basePrice = 0.0;
  final _promoController = TextEditingController();

  // 4. Payment Information Fields
  String _paymentMethod = 'Credit Card';
  final _cardNumberController = TextEditingController();
  // Billing Address Removed
  final _expiryController = TextEditingController();
  final _cvvController = TextEditingController();

  // 5. Add-ons Fields
  bool _includeGuide = false;
  bool _includeMeals = false;
  bool _includeInsurance = false;
  final _notesController = TextEditingController();

  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    // Parse ticket price from widget.
    String priceStr = widget.ticketPrice ?? '100';

    // Check for FREE entry first
    if (priceStr.toLowerCase().contains('free')) {
      _basePrice = 0.0;
    } else {
      // Handle comma as decimal separator (European format)
      priceStr = priceStr.replaceAll(',', '.');

      // Remove any non-numeric characters except dots
      priceStr = priceStr.replaceAll(RegExp(r'[^0-9.]'), '');

      // If multiple dots, keep only first (corner case)
      if ('.'.allMatches(priceStr).length > 1) {
        int firstDot = priceStr.indexOf('.');
        priceStr =
            priceStr.substring(0, firstDot + 1) +
            priceStr.substring(firstDot + 1).replaceAll('.', '');
      }

      _basePrice = double.tryParse(priceStr) ?? 100.0;

      // CRITICAL FIX: If price seems too high (> 1000), it's likely stored incorrectly
      // E.g., "8020" stored instead of "80.20" - divide by 100 to fix
      if (_basePrice > 1000) {
        _basePrice = _basePrice / 100;
      }
    }

    // Guests are now optional - start with empty list
    _prefillUserData();
  }

  final List<String> _ticketTypes = [
    'Adult',
    'Student (with ID)',
    'Child (3-12)',
    'Senior (65+)',
  ];

  void _addGuest() {
    setState(() {
      _guests.add(GuestDetails(name: '', ticketType: 'Adult', idNumber: ''));
    });
  }

  void _removeGuest(int index) {
    setState(() {
      _guests.removeAt(index);
    });
  }

  /// Prefill form with current user data if available
  void _prefillUserData() {
    final authService = Provider.of<AuthService>(context, listen: false);
    final user = authService.currentUser;

    if (user != null) {
      setState(() {
        _emailController.text = user.email;

        // Set preferred payment method if available, otherwise default to Cash on Pickup
        _paymentMethod = user.preferredPaymentMethod ?? 'Cash on Pickup';
      });
    }
  }

  double get _totalPrice {
    double total = 0;

    // Calculate price for guests if any are added
    if (_guests.isNotEmpty) {
      for (var guest in _guests) {
        double guestPrice = _basePrice;

        // 1. Nationality Discount - Now connected to dropdown!
        // Egyptian nationals get 80% off (pay only 20% of foreigner price)
        if (_nationalityType == 'Egyptian') {
          guestPrice = _basePrice * 0.2; // 80% Discount for Egyptians
        }

        // 2. Ticket Type Modifiers
        if (guest.ticketType == 'Child (3-12)') {
          guestPrice =
              guestPrice * 0.5; // 50% of the Nationality-adjusted price
        } else if (guest.ticketType == 'Student (with ID)') {
          guestPrice = guestPrice * 0.7; // 30% off
        }

        total += guestPrice;
      }
    } else {
      // No guests added - show base price for 1 Adult ticket based on nationality
      double baseTicketPrice = _basePrice;
      if (_nationalityType == 'Egyptian') {
        baseTicketPrice = _basePrice * 0.2; // 80% Discount for Egyptians
      }
      total = baseTicketPrice;
    }

    if (_includeGuide)
      total += 50; // Flat fee or per person? Usually per group for a guide.
    if (_includeMeals) total += 30 * (_guests.isNotEmpty ? _guests.length : 1);
    if (_includeInsurance)
      total += 20 * (_guests.isNotEmpty ? _guests.length : 1);

    return total;
  }

  bool _validateForm() {
    bool isValid = _formKey.currentState?.validate() ?? false;

    // Validate guest information only if guests are added
    if (_guests.isNotEmpty) {
      // Check Guest Names
      if (_guests.any((g) => g.name.isEmpty)) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please enter full name for all guests'),
          ),
        );
        return false;
      }

      // Check Guest ID Numbers
      if (_guests.any((g) => g.idNumber.isEmpty)) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please enter ID number for all guests'),
          ),
        );
        return false;
      }
    }

    if (!isValid) return false;

    // Date Validators
    if (_visitDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a visit date')),
      );
      return false;
    }

    if (_visitDate!.isBefore(DateTime.now().add(const Duration(days: 1)))) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Visit date must be at least one day from today'),
        ),
      );
      return false;
    }

    // Payment Validators
    if (_paymentMethod == 'Credit Card') {
      if (_cardNumberController.text.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please enter your card number')),
        );
        return false;
      }

      if (_expiryController.text.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please enter card expiry date')),
        );
        return false;
      }

      // Validate Expiry (Not Past)
      final parts = _expiryController.text.split('/');
      if (parts.length == 2) {
        final month = int.tryParse(parts[0]) ?? 0;
        final year = int.tryParse(parts[1]) ?? 0; // YY
        final now = DateTime.now();
        final currentYear = now.year % 100; // Last 2 digits

        if (year < currentYear || (year == currentYear && month < now.month)) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('Card has expired')));
          return false;
        }
      }

      if (_cvvController.text.isEmpty) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Please enter CVV')));
        return false;
      }
    }

    return true;
  }

  /// Show confirmation dialog before submitting
  Future<void> _submitBooking() async {
    if (!_validateForm()) {
      return;
    }

    // Show confirmation dialog
    final confirmed = await _showConfirmationDialog();
    if (confirmed != true) {
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) throw Exception('User not logged in');

      // Generate booking reference
      final ref = 'IT-${Random().nextInt(90000) + 10000}';
      final docId = FirebaseFirestore.instance.collection('users').doc().id;

      // Prepare guest list with ID numbers
      final guestsList = _guests.isNotEmpty
          ? _guests
                .map(
                  (g) => {
                    'name': g.name,
                    'ticketType': g.ticketType,
                    'idNumber': g.idNumber,
                  },
                )
                .toList()
          : null;

      // When no guests are added, we still track 1 quantity for the booking itself
      final effectiveQuantity = _guests.isNotEmpty ? _guests.length : 1;
      final effectiveTicketType = _guests.isNotEmpty
          ? (_guests.length > 1
                ? 'Multiple (${_guests.length})'
                : _guests[0].ticketType)
          : 'Adult';

      final booking = Booking(
        id: docId,
        userId: user.uid,
        placeId: widget.placeId,
        placeName: widget.placeName,
        placeImageUrl: widget.placeImageUrl,
        fullName: user.displayName ?? 'Guest',
        dob: _dob != null ? _dob!.toIso8601String().split('T')[0] : '',
        nationality: _nationalityType,
        passportNumber: _idNumberController.text, // Store ID here
        contactNumber: _contactController.text,
        email: _emailController.text,
        bookingDate: DateTime(
          _visitDate!.year,
          _visitDate!.month,
          _visitDate!.day,
          _visitTime?.hour ?? 9,
          _visitTime?.minute ?? 0,
        ),
        pickupLocation: _pickupLocation,
        duration: _duration,

        ticketType: effectiveTicketType,
        quantity: effectiveQuantity,
        totalPrice: _totalPrice,
        paymentMethod: _paymentMethod,
        cardLast4:
            _paymentMethod == 'Credit Card' &&
                _cardNumberController.text.length >= 4
            ? _cardNumberController.text.substring(
                _cardNumberController.text.length - 4,
              )
            : null,
        billingAddress: '', // Removed
        bookingReference: ref,
        createdAt: DateTime.now(),
        includeGuide: _includeGuide,
        includeMeals: _includeMeals,
        includeInsurance: _includeInsurance,
        notes: _notesController.text.isNotEmpty ? _notesController.text : null,
        promoCode: _promoController.text.isNotEmpty
            ? _promoController.text
            : null,
        guests: guestsList,
      );

      // Save booking to Firestore
      print('🔍 [BOOKING] Attempting to save booking...');
      print('🔍 [BOOKING] Booking data: ${booking.toMap()}');

      final success = await context.read<BookingsRepository>().addBooking(
        booking,
      );

      if (success) {
        if (mounted) {
          print('✅ [BOOKING] Successfully saved booking');
          // Navigate to Receipt Screen
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => BookingReceiptScreen(booking: booking),
            ),
          );
        }
      } else {
        throw Exception('Repository returned false - booking not saved');
      }
    } catch (e, stackTrace) {
      print('❌ [BOOKING] Error saving booking: $e');
      print('❌ [BOOKING] Stack trace: $stackTrace');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving booking: ${e.toString()}'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Complete Booking'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      extendBodyBehindAppBar: true,
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/booking_bg.jpg'),
            fit: BoxFit.cover,
            colorFilter: ColorFilter.mode(Colors.black87, BlendMode.darken),
          ),
        ),
        child: Form(
          key: _formKey,
          child: ListView(
            controller: _scrollController,
            padding: const EdgeInsets.only(
              top: 100,
              left: 16,
              right: 16,
              bottom: 100,
            ),
            children: [
              // Header Summary Card
              _buildSummaryCard(),
              const SizedBox(height: 24),

              // Section 1: Traveler Information
              _buildSectionHeader('1. Traveler Information'),
              // Full Name field removed as per request
              _buildDropdown(
                'Nationality',
                ['Foreigner', 'Egyptian'],
                _nationalityType,
                (val) => setState(() => _nationalityType = val!),
              ),
              _buildTextField(
                _nationalityType == 'Egyptian'
                    ? 'National ID Number'
                    : 'Passport Number',
                _idNumberController,
                Icons.credit_card,
                hintText: _nationalityType == 'Egyptian'
                    ? 'Enter 14-digit National ID'
                    : 'Enter Passport Number',
                validator: (val) {
                  if (val == null || val.isEmpty) return 'ID is required';
                  if (_nationalityType == 'Egyptian' && val.length != 14)
                    return 'National ID must be 14 digits';
                  return null;
                },
              ),
              _buildTextField(
                'Contact Number',
                _contactController,
                Icons.phone,
                hintText: 'Include country code (e.g., +1 234 567 8900)',
                keyboardType: TextInputType.phone,
                validator: (val) {
                  if (val == null || val.isEmpty)
                    return 'Contact number is required';
                  final phoneRegex = RegExp(r'^[\d\s\+\-\(\)]{10,}$');
                  if (!phoneRegex.hasMatch(val))
                    return 'Enter a valid phone number';
                  return null;
                },
              ),
              _buildTextField(
                'Email',
                _emailController,
                Icons.email,
                hintText: 'your.email@example.com',
                keyboardType: TextInputType.emailAddress,
                validator: (val) {
                  if (val == null || val.isEmpty) return 'Email is required';
                  final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+');
                  if (!emailRegex.hasMatch(val))
                    return 'Enter a valid email address';
                  return null;
                },
              ),
              _buildDatePicker(
                'Date of Birth',
                _dob,
                (date) => setState(() => _dob = date),
                hintText: 'Select your date of birth',
              ),

              // Section 2: Travel Details
              const SizedBox(height: 24),
              _buildSectionHeader('2. Travel Details'),
              _buildDatePicker(
                'Visit Date',
                _visitDate,
                (date) => setState(() => _visitDate = date),
                hintText: 'Select your visit date (minimum 1 day ahead)',
              ),
              _buildTimePicker(),
              _buildTextField(
                'Pickup Location',
                TextEditingController(text: _pickupLocation),
                Icons.location_on,
                hintText: 'Hotel name or specific address for pickup',
                onChanged: (val) => setState(() => _pickupLocation = val),
                validator: (val) => val == null || val.isEmpty
                    ? 'Pickup location is required'
                    : null,
              ),

              _buildDropdown(
                'Duration',
                _durationOptions,
                _duration,
                (val) => setState(() => _duration = val!),
              ),
              // Location Picker
              Padding(
                padding: const EdgeInsets.only(bottom: 16.0),
                child: ElevatedButton.icon(
                  onPressed: () {
                    // TODO: Open Map Picker
                    // For now, simulate picking current location
                    setState(() {
                      _pickupLocation = 'Current Location (GPS)';
                    });
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Location Updated from GPS'),
                      ),
                    );
                  },
                  icon: const Icon(Icons.my_location),
                  label: const Text('Connect to GPS / Pick on Map'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.grey[800],
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),

              // Section 3: Tickets & Add-ons
              const SizedBox(height: 24),
              // Section 3: Guest Details & Add-ons
              const SizedBox(height: 24),
              _buildSectionHeader('3. Guest Details'),

              ..._guests.asMap().entries.map((entry) {
                int index = entry.key;
                GuestDetails guest = entry.value;

                return Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.white24),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Guest ${index + 1}',
                            style: const TextStyle(
                              color: AppTheme.primaryGold,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.remove_circle_outline,
                              color: Colors.red,
                            ),
                            onPressed: () => _removeGuest(index),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      _buildTextField(
                        'Full Name',
                        TextEditingController(text: guest.name)
                          ..selection = TextSelection.fromPosition(
                            TextPosition(offset: guest.name.length),
                          ),
                        Icons.person,
                        onChanged: (val) {
                          guest.name = val;
                        },
                      ),
                      _buildDropdown(
                        'Ticket Type',
                        _ticketTypes,
                        guest.ticketType,
                        (val) => setState(() => guest.ticketType = val!),
                      ),
                      _buildTextField(
                        'ID Number',
                        TextEditingController(text: guest.idNumber)
                          ..selection = TextSelection.fromPosition(
                            TextPosition(offset: guest.idNumber.length),
                          ),
                        Icons.credit_card,
                        hintText: 'Enter passport or national ID number',
                        onChanged: (val) {
                          guest.idNumber = val;
                        },
                      ),
                    ],
                  ),
                );
              }),

              ElevatedButton.icon(
                onPressed: _addGuest,
                icon: const Icon(Icons.add),
                label: const Text('Add Another Guest'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryGold,
                  foregroundColor: Colors.black,
                  minimumSize: const Size(double.infinity, 48),
                ),
              ),

              const SizedBox(height: 24),
              _buildSectionHeader('Add-ons'),
              _buildTextField(
                'Promo Code (Optional)',
                _promoController,
                Icons.discount,
                hintText: 'Enter promo code if available',
              ),
              _buildSwitch(
                'Include Private Guide (+ \$50)',
                _includeGuide,
                (val) => setState(() => _includeGuide = val),
                subtitle: 'Professional guide for personalized tour',
              ),
              _buildSwitch(
                'Include Lunch (+ \$30 per person)',
                _includeMeals,
                (val) => setState(() => _includeMeals = val),
                subtitle: 'Traditional local cuisine lunch',
              ),
              _buildSwitch(
                'Travel Insurance (+ \$20 per person)',
                _includeInsurance,
                (val) => setState(() => _includeInsurance = val),
                subtitle: 'Covers trip cancellation and medical emergencies',
              ),

              // Section 4: Payment Information
              const SizedBox(height: 24),
              _buildSectionHeader('4. Payment Information'),
              _buildDropdown(
                'Payment Method',
                ['Credit Card', 'Digital Wallet', 'Cash on Pickup'],
                _paymentMethod,
                (val) => setState(() => _paymentMethod = val!),
              ),
              if (_paymentMethod == 'Credit Card') ...[
                _buildTextField(
                  'Card Number',
                  _cardNumberController,
                  Icons.credit_card,
                  hintText: '1234 5678 9012 3456',
                  keyboardType: TextInputType.number,
                  validator: (val) {
                    if (val == null || val.isEmpty)
                      return 'Card number is required';
                    final cleaned = val.replaceAll(RegExp(r'\s+'), '');
                    if (cleaned.length != 16)
                      return 'Card number must be 16 digits';
                    if (!RegExp(r'^\d+$').hasMatch(cleaned))
                      return 'Only numbers allowed';
                    return null;
                  },
                ),
                Row(
                  children: [
                    Expanded(
                      child: _buildTextField(
                        'Expiry Date (MM/YY)',
                        _expiryController,
                        Icons.calendar_today,
                        hintText: 'MM/YY',
                        validator: (val) {
                          if (val == null || val.isEmpty)
                            return 'Expiry date is required';
                          final expiryRegex = RegExp(
                            r'^(0[1-9]|1[0-2])\/([0-9]{2})$',
                          );
                          if (!expiryRegex.hasMatch(val))
                            return 'Format: MM/YY';
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildTextField(
                        'CVV',
                        _cvvController,
                        Icons.lock,
                        hintText: '123',
                        keyboardType: TextInputType.number,
                        validator: (val) {
                          if (val == null || val.isEmpty)
                            return 'CVV is required';
                          final cvvRegex = RegExp(r'^\d{3,4}$');
                          if (!cvvRegex.hasMatch(val))
                            return '3 or 4 digits required';
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
              ],
              _buildTextField(
                'Special Notes (Optional)',
                _notesController,
                Icons.note,
                hintText: 'Special requests, dietary restrictions, etc.',
                maxLines: 3,
                validator: (val) => null, // Truly optional - no validation
              ),

              // Total Amount Section
              const SizedBox(height: 32),
              _buildTotalSection(),
              const SizedBox(height: 24),

              // Submit Button
              ElevatedButton(
                onPressed: _isSubmitting ? null : _submitBooking,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryGold,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isSubmitting
                    ? const CircularProgressIndicator(color: Colors.black)
                    : const Text(
                        'CONFIRM BOOKING',
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Build section header with title
  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Text(
        title,
        style: const TextStyle(
          color: AppTheme.primaryGold,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  /// Build summary card with place details
  Widget _buildSummaryCard() {
    final user = FirebaseAuth.instance.currentUser;
    final authService = Provider.of<AuthService>(context, listen: false);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.primaryGold.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          // User Profile - always show with "Booking as [Name]"
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              children: [
                // Profile image or default avatar
                FutureBuilder<String?>(
                  future: authService.getLocalProfileImagePath(),
                  builder: (context, snapshot) {
                    ImageProvider imageProvider;
                    if (snapshot.hasData && snapshot.data != null) {
                      final file = File(snapshot.data!);
                      if (file.existsSync()) {
                        imageProvider = FileImage(file);
                      } else {
                        imageProvider = const AssetImage(
                          'assets/images/default_image.png',
                        );
                      }
                    } else {
                      imageProvider = const AssetImage(
                        'assets/images/default_image.png',
                      );
                    }
                    return CircleAvatar(
                      radius: 24,
                      backgroundImage: imageProvider,
                      backgroundColor: AppTheme.primaryGold,
                    );
                  },
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Booking as',
                        style: TextStyle(
                          color: Colors.grey.withOpacity(0.8),
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        authService.currentUser?.name ??
                            user?.displayName ??
                            'Guest',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (authService.currentUser?.gender != null)
                        Text(
                          authService.currentUser!.gender!,
                          style: TextStyle(
                            color: AppTheme.primaryGold,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Place Details
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: widget.placeImageUrl.startsWith('http')
                    ? Image.network(
                        widget.placeImageUrl,
                        width: 80,
                        height: 80,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          width: 80,
                          height: 80,
                          color: Colors.grey,
                        ),
                      )
                    : Image.asset(
                        widget.placeImageUrl,
                        width: 80,
                        height: 80,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          width: 80,
                          height: 80,
                          color: Colors.grey,
                        ),
                      ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.placeName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Base Price: \$${_basePrice.toStringAsFixed(0)} per person',
                      style: const TextStyle(color: Colors.grey),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Select quantity and add-ons below',
                      style: TextStyle(
                        color: Colors.grey.withOpacity(0.8),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Build reusable text field with validation and hints
  Widget _buildTextField(
    String label,
    TextEditingController? controller,
    IconData icon, {
    TextInputType? keyboardType,
    Function(String)? onChanged,
    String? hintText,
    String? Function(String?)? validator,
    int maxLines = 1,
    bool readOnly = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: TextFormField(
        controller: controller,
        readOnly: readOnly,
        onChanged: onChanged,
        keyboardType: keyboardType,
        maxLines: maxLines,
        style: const TextStyle(color: Colors.white),
        validator:
            validator ??
            (val) =>
                val != null && val.isEmpty ? 'This field is required' : null,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.grey),
          hintText: hintText,
          hintStyle: TextStyle(
            color: Colors.grey.withOpacity(0.7),
            fontSize: 12,
          ),
          prefixIcon: Icon(icon, color: AppTheme.primaryGold),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.withOpacity(0.5)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppTheme.primaryGold),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.red),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.red),
          ),
          filled: true,
          fillColor: Colors.black.withOpacity(0.3),
        ),
      ),
    );
  }

  /// Build date picker field
  Widget _buildDatePicker(
    String label,
    DateTime? selectedDate,
    Function(DateTime?) onSelect, {
    String? hintText,
  }) {
    return GestureDetector(
      onTap: () async {
        final isDob = label == 'Date of Birth';
        final now = DateTime.now();

        // Determine date constraints
        final firstDate = isDob
            ? DateTime(1900)
            : now.add(const Duration(days: 1));

        final lastDate = isDob ? now : now.add(const Duration(days: 365));

        // Determine initial date
        DateTime initialDate =
            selectedDate ??
            (isDob
                ? DateTime(2000) // Default to reasonable past date for DOB
                : now.add(const Duration(days: 1)));

        // Safety check: ensure initialDate is within range
        if (initialDate.isBefore(firstDate)) initialDate = firstDate;
        if (initialDate.isAfter(lastDate)) initialDate = lastDate;

        final date = await showDatePicker(
          context: context,
          initialDate: initialDate,
          firstDate: firstDate,
          lastDate: lastDate,
          helpText: label,
          cancelText: 'Cancel',
          confirmText: 'Select',
          errorFormatText: 'Invalid date format',
          errorInvalidText: 'Date out of range',
          fieldHintText: hintText,
        );
        if (date != null) onSelect(date);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.withOpacity(0.5)),
          color: Colors.black.withOpacity(0.3),
        ),
        child: Row(
          children: [
            const Icon(Icons.calendar_today, color: AppTheme.primaryGold),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                selectedDate == null
                    ? hintText ?? label
                    : '${selectedDate.day}/${selectedDate.month}/${selectedDate.year}',
                style: TextStyle(
                  color: selectedDate == null ? Colors.grey : Colors.white,
                ),
              ),
            ),
            if (selectedDate != null)
              IconButton(
                icon: const Icon(Icons.clear, size: 18, color: Colors.grey),
                onPressed: () => onSelect(null),
              ),
          ],
        ),
      ),
    );
  }

  /// Build time picker field
  Widget _buildTimePicker() {
    return GestureDetector(
      onTap: () async {
        final time = await showTimePicker(
          context: context,
          initialTime: _visitTime ?? const TimeOfDay(hour: 9, minute: 0),
          helpText: 'Select Visit Time',
          cancelText: 'Cancel',
          confirmText: 'Select',
          errorInvalidText: 'Invalid time',
        );
        if (time != null) setState(() => _visitTime = time);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.withOpacity(0.5)),
          color: Colors.black.withOpacity(0.3),
        ),
        child: Row(
          children: [
            const Icon(Icons.access_time, color: AppTheme.primaryGold),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                _visitTime == null
                    ? 'Select visit time (default: 9:00 AM)'
                    : _visitTime!.format(context),
                style: TextStyle(
                  color: _visitTime == null ? Colors.grey : Colors.white,
                ),
              ),
            ),
            if (_visitTime != null)
              IconButton(
                icon: const Icon(Icons.clear, size: 18, color: Colors.grey),
                onPressed: () => setState(() => _visitTime = null),
              ),
          ],
        ),
      ),
    );
  }

  /// Build dropdown field
  Widget _buildDropdown(
    String label,
    List<String> items,
    String value,
    Function(String?) onChanged,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: DropdownButtonFormField<String>(
        value: value,
        items: items
            .map(
              (e) => DropdownMenuItem(
                value: e,
                child: Text(e, style: const TextStyle(color: Colors.white)),
              ),
            )
            .toList(),
        onChanged: onChanged,
        dropdownColor: Colors.grey[900],
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.grey),
          hintText: 'Select $label',
          hintStyle: TextStyle(color: Colors.grey.withOpacity(0.7)),
          prefixIcon: const Icon(Icons.list, color: AppTheme.primaryGold),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.withOpacity(0.5)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppTheme.primaryGold),
          ),
          filled: true,
          fillColor: Colors.black.withOpacity(0.3),
        ),
      ),
    );
  }

  /// Build switch widget for add-ons
  Widget _buildSwitch(
    String label,
    bool value,
    Function(bool) onChanged, {
    String? subtitle,
  }) {
    return SwitchListTile(
      title: Text(label, style: const TextStyle(color: Colors.white)),
      subtitle: subtitle != null
          ? Text(
              subtitle,
              style: TextStyle(color: Colors.grey.withOpacity(0.8)),
            )
          : null,
      value: value,
      onChanged: onChanged,
      activeColor: AppTheme.primaryGold,
      inactiveTrackColor: Colors.grey.withOpacity(0.5),
      contentPadding: const EdgeInsets.symmetric(vertical: 4),
    );
  }

  /// Build total amount display section with detailed breakdown
  Widget _buildTotalSection() {
    // Calculate subtotal for tickets (will be recalculated for display)
    double ticketsSubtotal = 0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.primaryGold,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'PRICE BREAKDOWN',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 12),
          Divider(color: Colors.black.withOpacity(0.3), thickness: 1),
          const SizedBox(height: 8),

          // Per-guest breakdown (or base ticket if no guests)
          ..._guests.isNotEmpty
              ? List.generate(_guests.length, (index) {
                  final guest = _guests[index];
                  double guestPrice = _basePrice;

                  // Apply nationality discount - connected to dropdown
                  String nationalityNote = '';
                  if (_nationalityType == 'Egyptian') {
                    guestPrice = _basePrice * 0.2;
                    nationalityNote = ' (Egyptian 80% off)';
                  }

                  // Apply ticket type discount
                  String ticketNote = '';
                  if (guest.ticketType == 'Child (3-12)') {
                    guestPrice = guestPrice * 0.5;
                    ticketNote = ' (Child 50% off)';
                  } else if (guest.ticketType == 'Student (with ID)') {
                    guestPrice = guestPrice * 0.7;
                    ticketNote = ' (Student 30% off)';
                  }

                  ticketsSubtotal += guestPrice;

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      'Guest ${index + 1} (${guest.ticketType})$nationalityNote$ticketNote: \$${guestPrice.toStringAsFixed(2)}',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.black.withOpacity(0.8),
                      ),
                    ),
                  );
                })
              : [
                  // No guests - show base ticket price
                  () {
                    final baseTicketPrice = _nationalityType == 'Egyptian'
                        ? _basePrice * 0.2
                        : _basePrice;
                    ticketsSubtotal = baseTicketPrice;

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(
                        '1 Adult Ticket${_nationalityType == 'Egyptian' ? ' (Egyptian 80% off)' : ''}: \$${baseTicketPrice.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.black.withOpacity(0.8),
                        ),
                      ),
                    );
                  }(),
                ],

          const SizedBox(height: 8),
          Divider(color: Colors.black.withOpacity(0.2), thickness: 0.5),

          // Tickets subtotal
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Tickets Subtotal:',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                Text(
                  '\$${ticketsSubtotal.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ),

          // Add-ons
          if (_includeGuide)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '+ Private Guide:',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.black.withOpacity(0.7),
                    ),
                  ),
                  Text(
                    '\$50.00',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.black.withOpacity(0.7),
                    ),
                  ),
                ],
              ),
            ),
          if (_includeMeals)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '+ Lunch (${_guests.isNotEmpty ? _guests.length : 1} ${_guests.isNotEmpty && _guests.length > 1 ? 'guests' : 'guest'}):',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.black.withOpacity(0.7),
                    ),
                  ),
                  Text(
                    '\$${(30 * (_guests.isNotEmpty ? _guests.length : 1)).toStringAsFixed(2)}',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.black.withOpacity(0.7),
                    ),
                  ),
                ],
              ),
            ),
          if (_includeInsurance)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '+ Insurance (${_guests.isNotEmpty ? _guests.length : 1} ${_guests.isNotEmpty && _guests.length > 1 ? 'guests' : 'guest'}):',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.black.withOpacity(0.7),
                    ),
                  ),
                  Text(
                    '\$${(20 * (_guests.isNotEmpty ? _guests.length : 1)).toStringAsFixed(2)}',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.black.withOpacity(0.7),
                    ),
                  ),
                ],
              ),
            ),

          const SizedBox(height: 12),
          Divider(color: Colors.black.withOpacity(0.4), thickness: 1.5),
          const SizedBox(height: 8),

          // Grand total
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'TOTAL AMOUNT',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              Text(
                '\$${_totalPrice.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Show confirmation dialog with checkbox
  Future<bool?> _showConfirmationDialog() async {
    bool isChecked = false;

    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              backgroundColor: const Color(0xFF1A1A1A),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(color: AppTheme.primaryGold, width: 2),
              ),
              title: const Text(
                'Review Your Booking',
                style: TextStyle(
                  color: AppTheme.primaryGold,
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
              ),
              content: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Please review all details before confirming:',
                      style: TextStyle(color: Colors.white70, fontSize: 14),
                    ),
                    const SizedBox(height: 16),
                    _buildReviewRow('Destination', widget.placeName),
                    _buildReviewRow(
                      'Visit Date',
                      _visitDate != null
                          ? '${_visitDate!.day}/${_visitDate!.month}/${_visitDate!.year}'
                          : 'N/A',
                    ),
                    _buildReviewRow(
                      'Time',
                      _visitTime != null
                          ? _visitTime!.format(context)
                          : '9:00 AM (default)',
                    ),
                    _buildReviewRow('Duration', _duration),
                    _buildReviewRow('Pickup', _pickupLocation),
                    _buildReviewRow('Contact', _contactController.text),
                    _buildReviewRow('Email', _emailController.text),
                    const Divider(color: Colors.grey),
                    if (_guests.isNotEmpty) ...[
                      Text(
                        'Guests (${_guests.length}):',
                        style: const TextStyle(
                          color: AppTheme.primaryGold,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ..._guests.asMap().entries.map((e) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Text(
                            '${e.key + 1}. ${e.value.name} (${e.value.ticketType}) - ID: ${e.value.idNumber}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                            ),
                          ),
                        );
                      }),
                      const Divider(color: Colors.grey),
                    ] else ...[
                      const Text(
                        'No guests added',
                        style: TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                      const Divider(color: Colors.grey),
                    ],
                    _buildReviewRow(
                      'Total Amount',
                      '\$${_totalPrice.toStringAsFixed(2)}',
                      isBold: true,
                    ),
                    _buildReviewRow('Payment', _paymentMethod),
                    const SizedBox(height: 16),
                    // Checkbox for confirmation
                    Row(
                      children: [
                        Checkbox(
                          value: isChecked,
                          onChanged: (bool? value) {
                            setState(() {
                              isChecked = value ?? false;
                            });
                          },
                          activeColor: AppTheme.primaryGold,
                          checkColor: Colors.black,
                        ),
                        const Expanded(
                          child: Text(
                            'I have reviewed all details and confirm they are correct',
                            style: TextStyle(color: Colors.white, fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(false),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(color: Colors.white70),
                  ),
                ),
                ElevatedButton(
                  onPressed: isChecked
                      ? () => Navigator.of(dialogContext).pop(true)
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isChecked
                        ? AppTheme.primaryGold
                        : Colors.grey[800],
                    foregroundColor: isChecked ? Colors.black : Colors.grey,
                    disabledBackgroundColor: Colors.grey[800],
                    disabledForegroundColor: Colors.grey,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text(
                    'Continue',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildReviewRow(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                color: isBold ? AppTheme.primaryGold : Colors.white,
                fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
                fontSize: isBold ? 14 : 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
