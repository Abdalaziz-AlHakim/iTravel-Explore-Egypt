import '../models/user.dart';

class UserRepository {
  // In-memory user database for demo
  static final List<User> _users = [];

  // Find user by email
  User? findByEmail(String email) {
    try {
      return _users.firstWhere(
        (user) => user.email.toLowerCase() == email.toLowerCase(),
      );
    } catch (e) {
      return null;
    }
  }

  // Create new user
  User create(User user) {
    _users.add(user);
    return user;
  }

  // Update user
  User update(User user) {
    final index = _users.indexWhere((u) => u.id == user.id);
    if (index != -1) {
      _users[index] = user;
    } else {
      // User not in memory (e.g. restored from session), add them
      _users.add(user);
    }
    return user;
  }

  // Get all users (for debugging)
  List<User> getAll() {
    return List.unmodifiable(_users);
  }

  // Delete user
  void delete(String userId) {
    _users.removeWhere((user) => user.id == userId);
  }
}
