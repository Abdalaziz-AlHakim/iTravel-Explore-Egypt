import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

class AboutUsScreen extends StatelessWidget {
  const AboutUsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('About Us')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Icon(
              Icons.temple_buddhist,
              size: 100,
              color: AppTheme.primaryGold,
            ),
            const SizedBox(height: 24),
            const Text(
              'Egypt Tours',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryGold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Version 1.0.0',
              style: TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 32),
            const Text(
              'Discover the wonders of ancient Egypt with our comprehensive tour guide app. From the pyramids of Giza to the temples of Luxor, we help you explore Egypt\'s rich history and culture.',
              style: TextStyle(
                fontSize: 16,
                color: Colors.white70,
                height: 1.6,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 40),
            _buildInfoCard(
              'Our Mission',
              'To make Egyptian tourism accessible and enjoyable for everyone',
            ),
            const SizedBox(height: 16),
            _buildInfoCard(
              'Our Vision',
              'To be the leading digital platform for exploring Egypt',
            ),
            const SizedBox(height: 40),
            TextButton(onPressed: () {}, child: const Text('Terms of Service')),
            TextButton(onPressed: () {}, child: const Text('Privacy Policy')),
            const SizedBox(height: 24),
            const Text(
              '© 2024 Egypt Tours. All rights reserved.',
              style: TextStyle(color: Colors.white54, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard(String title, String description) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.darkSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.secondaryGold, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppTheme.primaryGold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            description,
            style: const TextStyle(color: Colors.white70, height: 1.5),
          ),
        ],
      ),
    );
  }
}
