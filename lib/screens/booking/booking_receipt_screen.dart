import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../models/booking.dart';

class BookingReceiptScreen extends StatelessWidget {
  final Booking booking;

  const BookingReceiptScreen({super.key, required this.booking});

  @override
  Widget build(BuildContext context) {
    final dateStr =
        '${booking.bookingDate.day}/${booking.bookingDate.month}/${booking.bookingDate.year}';
    final timeStr =
        '${booking.bookingDate.hour}:${booking.bookingDate.minute.toString().padLeft(2, '0')}';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Booking Confirmed'),
        backgroundColor: Colors.black,
        automaticallyImplyLeading: false,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.black, Color(0xFF1A1A1A)],
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Success Icon
              const Icon(
                Icons.check_circle,
                color: AppTheme.primaryGold,
                size: 80,
              ),
              const SizedBox(height: 16),
              const Text(
                'Booking Confirmed!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Reference: ${booking.bookingReference}',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppTheme.primaryGold,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 32),

              // Receipt Card
              _buildReceiptCard(dateStr, timeStr),
              const SizedBox(height: 24),

              // Guest Details Card
              if (booking.guests != null && booking.guests!.isNotEmpty)
                _buildGuestDetailsCard(),
              if (booking.guests != null && booking.guests!.isNotEmpty)
                const SizedBox(height: 24),

              // Payment Details Card
              _buildPaymentCard(),
              const SizedBox(height: 32),

              // Return Home Button
              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).popUntil((route) => route.isFirst);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryGold,
                  foregroundColor: Colors.black,
                  minimumSize: const Size(double.infinity, 56),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Return to Home',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 16),

              // Additional info
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white24),
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.info_outline,
                      color: AppTheme.primaryGold,
                      size: 32,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'A confirmation email has been sent to:',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white70, fontSize: 14),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      booking.email,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppTheme.primaryGold,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReceiptCard(String dateStr, String timeStr) {
    return Card(
      color: Colors.white.withOpacity(0.05),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppTheme.primaryGold, width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Booking Details',
              style: TextStyle(
                color: AppTheme.primaryGold,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildRow('Destination', booking.placeName),
            _buildRow('Date', dateStr),
            _buildRow('Time', timeStr),
            _buildRow('Duration', booking.duration),
            _buildRow('Pickup Location', booking.pickupLocation),
            const Divider(color: Colors.grey),
            _buildRow('Traveler', booking.fullName),
            _buildRow('Contact', booking.contactNumber),
            _buildRow('Email', booking.email),
            _buildRow('Nationality', booking.nationality),
            if (booking.passportNumber.isNotEmpty)
              _buildRow('ID Number', booking.passportNumber),
            if (booking.guests != null && booking.guests!.isNotEmpty)
              _buildRow('Total Guests', '${booking.guests!.length}'),
          ],
        ),
      ),
    );
  }

  Widget _buildGuestDetailsCard() {
    return Card(
      color: Colors.white.withOpacity(0.05),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppTheme.primaryGold, width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Guest Information',
              style: TextStyle(
                color: AppTheme.primaryGold,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            ...booking.guests!.asMap().entries.map((entry) {
              final index = entry.key;
              final guest = entry.value;
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.white12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Guest ${index + 1}',
                      style: const TextStyle(
                        color: AppTheme.primaryGold,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _buildGuestRow('Name', guest['name'] ?? 'N/A'),
                    _buildGuestRow('Ticket Type', guest['ticketType'] ?? 'N/A'),
                    _buildGuestRow('ID Number', guest['idNumber'] ?? 'N/A'),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentCard() {
    return Card(
      color: Colors.white.withOpacity(0.05),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppTheme.primaryGold, width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Payment Summary',
              style: TextStyle(
                color: AppTheme.primaryGold,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildRow('Payment Method', booking.paymentMethod),
            if (booking.cardLast4 != null)
              _buildRow('Card', '**** **** **** ${booking.cardLast4}'),
            const Divider(color: Colors.grey),
            if (booking.includeGuide) _buildRow('Private Guide', '\$50.00'),
            if (booking.includeMeals)
              _buildRow(
                'Meals (${booking.quantity} guests)',
                '\$${(30 * booking.quantity).toStringAsFixed(2)}',
              ),
            if (booking.includeInsurance)
              _buildRow(
                'Insurance (${booking.quantity} guests)',
                '\$${(20 * booking.quantity).toStringAsFixed(2)}',
              ),
            if (booking.includeGuide ||
                booking.includeMeals ||
                booking.includeInsurance)
              const Divider(color: Colors.grey),
            _buildRow(
              'TOTAL PAID',
              '\$${booking.totalPrice.toStringAsFixed(2)}',
              isBold: true,
              valueColor: AppTheme.primaryGold,
            ),
            if (booking.notes != null && booking.notes!.isNotEmpty) ...[
              const SizedBox(height: 16),
              const Text(
                'Special Notes:',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                booking.notes!,
                style: const TextStyle(color: Colors.white, fontSize: 12),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildRow(
    String label,
    String value, {
    bool isBold = false,
    Color? valueColor,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.white70,
              fontSize: isBold ? 16 : 14,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                color: valueColor ?? Colors.white,
                fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
                fontSize: isBold ? 18 : 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGuestRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(color: Colors.white60, fontSize: 12),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(color: Colors.white, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}
