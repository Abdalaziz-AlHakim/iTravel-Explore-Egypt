import 'package:flutter/foundation.dart';
import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import 'session_manager.dart';

class AuthService extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final SessionManager _sessionManager = SessionManager();
  UserModel? _currentUser;

  UserModel? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;

  // Initialize - load current session
  Future<void> initialize() async {
    // Try to load from Firebase first
    final firebaseUser = _auth.currentUser;
    if (firebaseUser != null) {
      final userDoc = await _firestore
          .collection('users')
          .doc(firebaseUser.uid)
          .get();
      if (userDoc.exists) {
        _currentUser = UserModel.fromMap(userDoc.data()!);
        notifyListeners();
        return;
      }
    }

    // If no Firebase user, try old session
    final oldUser = await _sessionManager.getSession();
    if (oldUser != null) {
      // Convert old User to UserModel
      _currentUser = UserModel(
        id: oldUser.id,
        name: oldUser.name,
        email: oldUser.email,
        profileImage: oldUser.profileImage,
        bio: oldUser.bio,
        createdAt: Timestamp.now(),
      );
      notifyListeners();
    }
  }

  // Validate email format
  bool _isValidEmail(String email) {
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    return emailRegex.hasMatch(email);
  }

  // Validate password strength
  String? validatePassword(String password) {
    if (password.length < 8) {
      return 'Password must be at least 8 characters';
    }
    if (!password.contains(RegExp(r'[A-Z]'))) {
      return 'Password must contain at least one uppercase letter';
    }
    if (!password.contains(RegExp(r'[a-z]'))) {
      return 'Password must contain at least one lowercase letter';
    }
    if (!password.contains(RegExp(r'[0-9]'))) {
      return 'Password must contain at least one number';
    }
    return null;
  }

  // Login with Firebase
  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      if (!_isValidEmail(email)) {
        return {'success': false, 'message': 'Invalid email format'};
      }

      // Try Firebase authentication
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Get user data from Firestore
      final userDoc = await _firestore
          .collection('users')
          .doc(userCredential.user!.uid)
          .get();

      if (!userDoc.exists) {
        // If user doesn't exist in Firestore, create profile
        final newUser = UserModel(
          id: userCredential.user!.uid,
          name: userCredential.user!.displayName ?? 'User',
          email: userCredential.user!.email ?? email,
          createdAt: Timestamp.now(),
        );

        await _firestore
            .collection('users')
            .doc(newUser.id)
            .set(newUser.toMap());
        _currentUser = newUser;
      } else {
        _currentUser = UserModel.fromMap(userDoc.data()!);
      }

      // Save session locally
      await _sessionManager.saveSession(_currentUser!);
      notifyListeners();

      return {'success': true, 'user': _currentUser};
    } on FirebaseAuthException catch (e) {
      String errorMessage;
      switch (e.code) {
        case 'user-not-found':
          errorMessage = 'User not found';
          break;
        case 'wrong-password':
          errorMessage = 'Incorrect password';
          break;
        default:
          errorMessage = 'Login failed: ${e.message}';
      }
      return {'success': false, 'message': errorMessage};
    } catch (e) {
      return {'success': false, 'message': 'Login failed: ${e.toString()}'};
    }
  }

  // Sign up with Firebase
  Future<Map<String, dynamic>> signup(
    String name,
    String email,
    String password, {
    String? gender,
  }) async {
    try {
      if (name.trim().isEmpty) {
        return {'success': false, 'message': 'Name is required'};
      }

      if (!_isValidEmail(email)) {
        return {'success': false, 'message': 'Invalid email format'};
      }

      final passwordError = validatePassword(password);
      if (passwordError != null) {
        return {'success': false, 'message': passwordError};
      }

      // 1. Create Firebase Auth account
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // 2. Create UserModel
      final newUser = UserModel(
        id: userCredential.user!.uid,
        name: name,
        email: email,
        gender: gender,
        createdAt: Timestamp.now(),
      );

      // 3. Save to Firestore
      await _firestore.collection('users').doc(newUser.id).set(newUser.toMap());

      // 4. Save locally
      _currentUser = newUser;
      await _sessionManager.saveSession(newUser);
      notifyListeners();

      return {'success': true, 'user': newUser};
    } on FirebaseAuthException catch (e) {
      String errorMessage;
      switch (e.code) {
        case 'email-already-in-use':
          errorMessage = 'Email already registered';
          break;
        case 'weak-password':
          errorMessage = 'Password is too weak';
          break;
        default:
          errorMessage = 'Signup failed: ${e.message}';
      }
      return {'success': false, 'message': errorMessage};
    } catch (e) {
      return {'success': false, 'message': 'Signup failed: ${e.toString()}'};
    }
  }

  // Save Profile Image Locally (no Firebase Storage)
  Future<String?> uploadProfileImage(File imageFile) async {
    try {
      if (_currentUser == null) return null;

      // Get app documents directory
      final directory = await getApplicationDocumentsDirectory();
      final fileName = 'profile_${_currentUser!.id}.jpg';
      final localPath = '${directory.path}/$fileName';

      // Copy image to app directory
      final savedImage = await imageFile.copy(localPath);

      // Save path to SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        'profile_image_${_currentUser!.id}',
        savedImage.path,
      );

      // Notify listeners to update UI (profile image stored in SharedPreferences)
      notifyListeners();

      debugPrint('Profile image saved locally: ${savedImage.path}');

      return savedImage.path;
    } catch (e) {
      debugPrint('=== LOCAL PROFILE IMAGE SAVE ERROR ===');
      debugPrint('Error: $e');
      debugPrint('======================================');
      return null;
    }
  }

  // Get local profile image path
  Future<String?> getLocalProfileImagePath() async {
    if (_currentUser == null) return null;
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('profile_image_${_currentUser!.id}');
  }

  // Logout from Firebase
  Future<void> logout() async {
    await _auth.signOut();
    _currentUser = null;
    await _sessionManager.clearSession();
    notifyListeners();
  }

  // Reset password with Firebase
  Future<Map<String, dynamic>> resetPassword(String email) async {
    try {
      if (!_isValidEmail(email)) {
        return {'success': false, 'message': 'Invalid email format'};
      }

      // Send password reset email
      await _auth.sendPasswordResetEmail(email: email);

      return {'success': true, 'message': 'Password reset link sent to $email'};
    } on FirebaseAuthException catch (e) {
      return {'success': false, 'message': 'Reset failed: ${e.message}'};
    } catch (e) {
      return {'success': false, 'message': 'Reset failed: ${e.toString()}'};
    }
  }

  // Update user profile with Firebase
  Future<Map<String, dynamic>> updateProfile(
    String name,
    String? profileImage,
    String? bio,
  ) async {
    try {
      if (_currentUser == null) {
        return {'success': false, 'message': 'Not authenticated'};
      }

      // Update in Firestore
      final updatedUser = UserModel(
        id: _currentUser!.id,
        name: name,
        email: _currentUser!.email,
        profileImage: profileImage,
        bio: bio,
        createdAt: _currentUser!.createdAt,
      );

      await _firestore.collection('users').doc(updatedUser.id).update({
        'name': name,
        if (profileImage != null) 'profileImage': profileImage,
        if (bio != null) 'bio': bio,
      });

      // Update locally
      _currentUser = updatedUser;
      await _sessionManager.saveSession(updatedUser);
      notifyListeners();

      return {'success': true, 'user': updatedUser};
    } catch (e) {
      return {'success': false, 'message': 'Update failed: ${e.toString()}'};
    }
  }

  // Update preferred payment method
  Future<void> updatePreferredPaymentMethod(String paymentMethod) async {
    if (_currentUser == null) throw Exception('Not authenticated');

    try {
      // Update in Firestore
      await _firestore.collection('users').doc(_currentUser!.id).update({
        'preferredPaymentMethod': paymentMethod,
      });

      // Update local user
      _currentUser = UserModel(
        id: _currentUser!.id,
        name: _currentUser!.name,
        email: _currentUser!.email,
        profileImage: _currentUser!.profileImage,
        bio: _currentUser!.bio,
        gender: _currentUser!.gender,
        preferredPaymentMethod: paymentMethod,
        createdAt: _currentUser!.createdAt,
      );

      await _sessionManager.saveSession(_currentUser!);
      notifyListeners();

      debugPrint('✅ Preferred payment method updated to: $paymentMethod');
    } catch (e) {
      debugPrint('❌ Error updating payment method: $e');
      throw Exception('Failed to update payment method');
    }
  }
}
