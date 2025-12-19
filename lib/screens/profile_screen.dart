import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../services/auth_service.dart';
import '../services/theme_provider.dart';
import '../services/app_localizations.dart';
import '../screens/auth/login_screen.dart';
import 'features/personal_info_screen.dart';
import 'features/help_center_screen.dart';
import 'features/about_us_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _isUploading = false;
  String? _localImagePath; // Track local profile image path

  @override
  void initState() {
    super.initState();
    _loadLocalProfileImage();
  }

  Future<void> _loadLocalProfileImage() async {
    final authService = Provider.of<AuthService>(context, listen: false);
    final path = await authService.getLocalProfileImagePath();
    if (path != null && File(path).existsSync()) {
      setState(() => _localImagePath = path);
    }
  }

  Future<void> _pickImage() async {
    // Directly open gallery picker (no camera option)
    _processImage(ImageSource.gallery);
  }

  // Helper method to get profile image (local file or default asset)
  ImageProvider _getProfileImage(dynamic user) {
    // First priority: locally saved image
    if (_localImagePath != null) {
      final file = File(_localImagePath!);
      if (file.existsSync()) {
        return FileImage(file);
      }
    }

    // Return default asset based on gender
    return AssetImage(
      user?.gender == 'Female'
          ? 'assets/images/default_female.png'
          : 'assets/images/default_image.png',
    );
  }

  Future<void> _processImage(ImageSource source) async {
    try {
      final picker = ImagePicker();

      // Try to pick image
      final pickedFile = await picker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (pickedFile != null) {
        final file = File(pickedFile.path);

        setState(() => _isUploading = true);

        if (!mounted) return;
        final authService = Provider.of<AuthService>(context, listen: false);
        final url = await authService.uploadProfileImage(file);

        if (!mounted) return;
        setState(() => _isUploading = false);

        if (url != null) {
          if (!mounted) return;
          // Update state with new local path
          setState(() => _localImagePath = url);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Profile picture updated successfully!'),
              backgroundColor: Colors.green,
            ),
          );
        } else {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Failed to upload image. Check Firebase Storage rules.',
              ),
              backgroundColor: Colors.red,
            ),
          );
        }
      } else {
        // User cancelled selection
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No image selected'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    } on Exception catch (e) {
      if (!mounted) return;
      setState(() => _isUploading = false);

      // Handle specific platform errors
      String errorMessage = e.toString();

      if (errorMessage.contains('permission') ||
          errorMessage.contains('denied')) {
        errorMessage = 'Storage permission denied. Please enable in settings.';
      } else if (errorMessage.contains('unauthorized') ||
          errorMessage.contains('PERMISSION_DENIED')) {
        errorMessage = 'Firebase Storage not authorized. Check storage rules.';
      } else if (errorMessage.contains('network')) {
        errorMessage = 'Network error. Check your internet connection.';
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMessage),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 5),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);
    final user = authService.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        automaticallyImplyLeading: false,
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/profile_bg.jpg'),
            fit: BoxFit.cover,
          ),
        ),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black.withOpacity(0.6),
                Colors.black.withOpacity(0.4),
              ],
            ),
          ),
          child: SingleChildScrollView(
            child: Column(
              children: [
                const SizedBox(height: 24),
                // Profile Header
                Center(
                  child: Column(
                    children: [
                      Stack(
                        children: [
                          GestureDetector(
                            onTap: _pickImage,
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: Theme.of(context).colorScheme.primary,
                                shape: BoxShape.circle,
                              ),
                              child: _isUploading
                                  ? const CircularProgressIndicator(
                                      color: Colors.white,
                                    )
                                  : CircleAvatar(
                                      radius: 50,
                                      backgroundImage: _getProfileImage(user),
                                      onBackgroundImageError: (_, __) {
                                        // Fallback if image fails
                                      },
                                    ),
                            ),
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: Theme.of(context).colorScheme.primary,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.edit,
                                color: Colors.black,
                                size: 16,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        user?.name ?? 'Guest User',
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(
                              color: Theme.of(context).colorScheme.primary,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        user?.email ?? 'guest@example.com',
                        style: const TextStyle(color: Colors.grey),
                      ),
                      const SizedBox(height: 8),
                      // Bio Section
                      if (user?.bio != null && user!.bio!.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 40),
                          child: Text(
                            user.bio!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 14,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),

                // Settings Options
                _buildSettingsSection(context, 'Account', [
                  _buildSettingsTile(
                    context,
                    Icons.person_outline,
                    'Personal Information',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const PersonalInfoScreen(),
                        ),
                      );
                    },
                  ),
                  _buildSettingsTile(
                    context,
                    Icons.payment,
                    'Payment Methods',
                    trailing: user?.preferredPaymentMethod ?? 'Not Set',
                    onTap: () => _showPaymentMethodDialog(context),
                  ),
                ]),
                _buildSettingsSection(context, 'Preferences', [
                  _buildSettingsTile(
                    context,
                    Icons.language,
                    'Language',
                    trailing: context.watch<LanguageProvider>().isArabic
                        ? 'العربية'
                        : 'English',
                    onTap: () {
                      context.read<LanguageProvider>().toggleLanguage();
                    },
                  ),
                  _buildSettingsTile(
                    context,
                    Icons.notifications_outlined,
                    'Notifications',
                    trailing: 'On',
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Notification settings coming soon!'),
                        ),
                      );
                    },
                  ),
                  _buildSettingsTile(
                    context,
                    Icons.dark_mode_outlined,
                    'Theme',
                    trailing: context.watch<ThemeProvider>().isDarkMode
                        ? 'Pharaoh Dark'
                        : 'Light Mode',
                    onTap: () {
                      context.read<ThemeProvider>().toggleTheme();
                    },
                  ),
                ]),
                _buildSettingsSection(context, 'Support', [
                  _buildSettingsTile(
                    context,
                    Icons.help_outline,
                    'Help Center',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const HelpCenterScreen(),
                        ),
                      );
                    },
                  ),
                  _buildSettingsTile(
                    context,
                    Icons.info_outline,
                    'About Us',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const AboutUsScreen(),
                        ),
                      );
                    },
                  ),
                ]),

                const SizedBox(height: 24),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (context) => AlertDialog(
                            backgroundColor: AppTheme.darkSurface,
                            title: const Text(
                              'Log Out',
                              style: TextStyle(color: AppTheme.primaryGold),
                            ),
                            content: const Text(
                              'Are you sure you want to log out?',
                              style: TextStyle(color: Colors.white70),
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: const Text('Cancel'),
                              ),
                              ElevatedButton(
                                onPressed: () async {
                                  await authService.logout();
                                  if (!context.mounted) return;
                                  Navigator.pushAndRemoveUntil(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => const LoginScreen(),
                                    ),
                                    (route) => false,
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red,
                                ),
                                child: const Text('Log Out'),
                              ),
                            ],
                          ),
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red,
                        side: const BorderSide(color: Colors.red),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text('Log Out'),
                    ),
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSettingsSection(
    BuildContext context,
    String title,
    List<Widget> children,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Text(
            title,
            style: const TextStyle(
              color: AppTheme.primaryGold,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: AppTheme.darkSurface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: Theme.of(context).colorScheme.secondary,
              width: 0.5,
            ),
          ),
          child: Column(children: children),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildSettingsTile(
    BuildContext context,
    IconData icon,
    String title, {
    String? trailing,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: Colors.white70),
      title: Text(title, style: const TextStyle(color: Colors.white)),
      trailing: trailing != null
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(trailing, style: const TextStyle(color: Colors.grey)),
                const SizedBox(width: 8),
                const Icon(
                  Icons.arrow_forward_ios,
                  size: 16,
                  color: Colors.grey,
                ),
              ],
            )
          : const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
      onTap: onTap,
    );
  }

  Future<void> _showPaymentMethodDialog(BuildContext context) async {
    final authService = Provider.of<AuthService>(context, listen: false);
    final user = authService.currentUser;

    final paymentMethods = ['Credit Card', 'Digital Wallet', 'Cash on Pickup'];

    final selectedMethod = await showDialog<String>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          backgroundColor: AppTheme.darkSurface,
          title: const Text(
            'Select Preferred Payment Method',
            style: TextStyle(color: AppTheme.primaryGold),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: paymentMethods.map((method) {
              final isSelected = user?.preferredPaymentMethod == method;
              return ListTile(
                leading: Icon(
                  _getPaymentIcon(method),
                  color: isSelected ? AppTheme.primaryGold : Colors.white70,
                ),
                title: Text(
                  method,
                  style: TextStyle(
                    color: isSelected ? AppTheme.primaryGold : Colors.white,
                    fontWeight: isSelected
                        ? FontWeight.bold
                        : FontWeight.normal,
                  ),
                ),
                trailing: isSelected
                    ? const Icon(
                        Icons.check_circle,
                        color: AppTheme.primaryGold,
                      )
                    : null,
                onTap: () => Navigator.of(dialogContext).pop(method),
              );
            }).toList(),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
          ],
        );
      },
    );

    if (selectedMethod != null && mounted) {
      try {
        await authService.updatePreferredPaymentMethod(selectedMethod);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Payment method set to: $selectedMethod'),
              backgroundColor: Colors.green,
            ),
          );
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
      }
    }
  }

  IconData _getPaymentIcon(String method) {
    switch (method) {
      case 'Credit Card':
        return Icons.credit_card;
      case 'Digital Wallet':
        return Icons.account_balance_wallet;
      case 'Cash on Pickup':
        return Icons.money;
      default:
        return Icons.payment;
    }
  }
}
