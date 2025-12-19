import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final notifications = [
      {
        'title': 'Booking Confirmed',
        'message':
            'Your trip to Luxor has been confirmed. Check your itinerary.',
        'time': '2 hours ago',
        'isRead': false,
      },
      {
        'title': 'Special Offer',
        'message': 'Get 20% off on your next booking to Sharm El-Sheikh!',
        'time': '1 day ago',
        'isRead': true,
      },
      {
        'title': 'Welcome to Egypt',
        'message':
            'Thank you for choosing our app. We hope you have a great time.',
        'time': '3 days ago',
        'isRead': true,
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.done_all),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('All notifications marked as read'),
                  backgroundColor: AppTheme.primaryGold,
                ),
              );
            },
            tooltip: 'Mark all as read',
          ),
        ],
      ),
      body: ListView.separated(
        itemCount: notifications.length,
        separatorBuilder: (context, index) =>
            const Divider(color: Colors.grey, height: 1),
        itemBuilder: (context, index) {
          final notification = notifications[index];
          final isRead = notification['isRead'] as bool;

          return Container(
            color: isRead
                ? Colors.transparent
                : AppTheme.primaryGold.withOpacity(0.05),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 8,
              ),
              leading: CircleAvatar(
                backgroundColor: isRead
                    ? Colors.grey.withOpacity(0.2)
                    : AppTheme.primaryGold.withOpacity(0.2),
                child: Icon(
                  Icons.notifications,
                  color: isRead ? Colors.grey : AppTheme.primaryGold,
                ),
              ),
              title: Text(
                notification['title'] as String,
                style: TextStyle(
                  fontWeight: isRead ? FontWeight.normal : FontWeight.bold,
                  color: isRead ? Colors.white70 : Colors.white,
                ),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 4),
                  Text(
                    notification['message'] as String,
                    style: TextStyle(
                      color: isRead ? Colors.white60 : Colors.white70,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    notification['time'] as String,
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                ],
              ),
              trailing: isRead
                  ? null
                  : Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: AppTheme.primaryGold,
                        shape: BoxShape.circle,
                      ),
                    ),
            ),
          );
        },
      ),
    );
  }
}
