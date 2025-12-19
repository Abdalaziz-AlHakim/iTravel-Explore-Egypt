import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/user.dart';
import '../models/user_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SessionManager {
  static const String _keyUser = 'current_user';
  static const String _keyFirstTime = 'is_first_time';

  // ⭐ Save session (تدعم كلا النوعين)
  Future<void> saveSession(dynamic user) async {
    final prefs = await SharedPreferences.getInstance();

    if (user is User) {
      await prefs.setString(_keyUser, jsonEncode(user.toJson()));
    } else if (user is UserModel) {
      // تحويل UserModel إلى JSON
      final userMap = user.toMap();
      // تحويل Timestamp إلى String
      userMap['createdAt'] = user.createdAt.toDate().toIso8601String();
      await prefs.setString(_keyUser, jsonEncode(userMap));
    }
  }

  // ⭐ Get session (ترجع UserModel إذا أمكن)
  Future<UserModel?> getSession() async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString(_keyUser);

    if (userJson == null) return null;

    try {
      final userMap = jsonDecode(userJson) as Map<String, dynamic>;

      // ⭐ محاولة قراءة كـ UserModel أولاً
      try {
        // إذا كان فيه createdAt كـ Timestamp
        if (userMap.containsKey('id') &&
            userMap.containsKey('name') &&
            userMap.containsKey('email')) {

          // إذا كان createdAt كـ String (من User القديم)
          if (userMap['createdAt'] is String) {
            return UserModel(
              id: userMap['id']?.toString() ?? '',
              name: userMap['name']?.toString() ?? '',
              email: userMap['email']?.toString() ?? '',
              profileImage: userMap['profileImage']?.toString(),
              bio: userMap['bio']?.toString(),
              createdAt: Timestamp.now(), // ⭐ استخدم الوقت الحالي
            );
          }
        }
      } catch (e) {
        // إذا فشل، جرب كـ User قديم
      }

      // ⭐ إذا مفيش بيانات كافية، جرب كـ User قديم
      final oldUser = User.fromJson(userMap);
      return UserModel(
        id: oldUser.id,
        name: oldUser.name,
        email: oldUser.email,
        profileImage: oldUser.profileImage,
        bio: oldUser.bio,
        createdAt: Timestamp.now(),
      );

    } catch (e) {
      print('Error loading session: $e');
      return null;
    }
  }

  // ⭐ Get old User (للتوافق مع الكود القديم)
  Future<User?> getOldSession() async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString(_keyUser);

    if (userJson == null) return null;

    try {
      return User.fromJson(jsonDecode(userJson));
    } catch (e) {
      return null;
    }
  }

  // Clear session (logout)
  Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyUser);
  }

  // Check if first time launching app
  Future<bool> isFirstTime() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyFirstTime) ?? true;
  }

  // Mark that user has seen onboarding
  Future<void> setNotFirstTime() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyFirstTime, false);
  }
}
