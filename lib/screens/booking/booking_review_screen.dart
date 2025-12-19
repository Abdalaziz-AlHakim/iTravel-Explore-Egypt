import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../models/booking.dart';
import '../../repositories/bookings_repository.dart';
import 'package:provider/provider.dart';
// import 'package:intl/intl.dart'; // Add if needed for date formatting

class BookingReviewScreen extends StatefulWidget {
  final Booking booking;

  const BookingReviewScreen({super.key, required this.booking});

  @override
  State<BookingReviewScreen> createState() => _BookingReviewScreenState();
}

class _BookingReviewScreenState extends State<BookingReviewScreen> {
  bool _isSubmitting = false;

  Future<void> _confirmBooking() async {
    setState(() => _isSubmitting = true);

    try {
      final success = await context.read<BookingsRepository>().addBooking(
        widget.booking,
      );

      if (success) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Booking Confirmed! Ref: ${widget.booking.bookingReference}',
              ),
              backgroundColor: Colors.green,
            ),
          );
          // Navigate back to Home or Ticket Screen
          Navigator.of(context).popUntil((route) => route.isFirst);
        }
      } else {
        throw Exception('Failed to save booking');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Basic formatting
    final dateStr =
        '${widget.booking.bookingDate.day}/${widget.booking.bookingDate.month}/${widget.booking.bookingDate.year}';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Review Booking'),
        backgroundColor: Colors.black,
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
              _buildSummaryCard(dateStr),
              const SizedBox(height: 24),
              _buildPriceBreakdown(),
              const SizedBox(height: 32),

              // Actions
              if (_isSubmitting)
                const Center(
                  child: CircularProgressIndicator(color: AppTheme.primaryGold),
                )
              else
                Column(
                  children: [
                    ElevatedButton(
                      onPressed: _confirmBooking,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryGold,
                        foregroundColor: Colors.black,
                        minimumSize: const Size(double.infinity, 56),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Confirm & Pay',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text(
                        'Edit Details',
                        style: TextStyle(color: Colors.white70),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryCard(String dateStr) {
    return Card(
      color: Colors.white.withOpacity(0.05),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            const Icon(
              Icons.check_circle_outline,
              color: AppTheme.primaryGold,
              size: 48,
            ),
            const SizedBox(height: 16),
            const Text(
              'Booking Summary',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),
            _buildRow('Date', dateStr),
            _buildRow(
              'Time',
              '${widget.booking.bookingDate.hour}:${widget.booking.bookingDate.minute.toString().padLeft(2, '0')}',
            ),
            _buildRow('Duration', widget.booking.duration),
            const Divider(color: Colors.grey),
            _buildRow('Guests', '${widget.booking.quantity} Person(s)'),
            _buildRow('Pickup', widget.booking.pickupLocation),
            const SizedBox(height: 16),
            const Divider(color: Colors.grey),
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Guest List',
                style: TextStyle(
                  color: AppTheme.primaryGold,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 8),
            if (widget.booking.guests != null)
              ...widget.booking.guests!.map(
                (g) => Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        g['name'] ?? 'Unknown',
                        style: const TextStyle(color: Colors.white),
                      ),
                      Text(
                        g['ticketType'] ?? '-',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildPriceBreakdown() {
    return Card(
      color: Colors.white.withOpacity(0.05),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Payment Details',
              style: TextStyle(
                color: AppTheme.primaryGold,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildRow(
              'Total Amount',
              '\$${widget.booking.totalPrice.toStringAsFixed(2)}',
              isBold: true,
            ),
            _buildRow('Payment Method', widget.booking.paymentMethod),
          ],
        ),
      ),
    );
  }

  Widget _buildRow(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.white70)),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                color: Colors.white,
                fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
                fontSize: isBold ? 16 : 14,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
