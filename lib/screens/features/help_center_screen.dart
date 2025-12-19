import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

class HelpCenterScreen extends StatelessWidget {
  const HelpCenterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Help Center')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildFAQSection(),
          const SizedBox(height: 24),
          _buildContactSection(context),
        ],
      ),
    );
  }

  Widget _buildFAQSection() {
    final faqs = [
      {
        'q': 'How do I book a tour?',
        'a':
            'Navigate to the Explore screen, select a place, and tap the Book button.',
      },
      {
        'q': 'Can I cancel my booking?',
        'a': 'Yes, you can cancel up to 24 hours before the tour starts.',
      },
      {
        'q': 'What payment methods are accepted?',
        'a': 'We accept credit cards, debit cards, and PayPal.',
      },
      {
        'q': 'How do I change my profile information?',
        'a': 'Go to Profile > Personal Information to update your details.',
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Frequently Asked Questions',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: AppTheme.primaryGold,
          ),
        ),
        const SizedBox(height: 16),
        ...faqs.map((faq) => _buildFAQItem(faq['q']!, faq['a']!)),
      ],
    );
  }

  Widget _buildFAQItem(String question, String answer) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ExpansionTile(
        title: Text(
          question,
          style: const TextStyle(fontWeight: FontWeight.w500),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(answer, style: const TextStyle(color: Colors.white70)),
          ),
        ],
      ),
    );
  }

  Widget _buildContactSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Contact Support',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: AppTheme.primaryGold,
          ),
        ),
        const SizedBox(height: 16),
        ListTile(
          leading: const Icon(Icons.email, color: AppTheme.primaryGold),
          title: const Text('Email Us'),
          subtitle: const Text('support@egypttours.com'),
          onTap: () {},
        ),
        ListTile(
          leading: const Icon(Icons.phone, color: AppTheme.primaryGold),
          title: const Text('Call Us'),
          subtitle: const Text('+20 123 456 7890'),
          onTap: () {},
        ),
        ListTile(
          leading: const Icon(Icons.chat, color: AppTheme.primaryGold),
          title: const Text('Live Chat'),
          subtitle: const Text('Available 24/7'),
          onTap: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Live chat coming soon!')),
            );
          },
        ),
      ],
    );
  }
}
