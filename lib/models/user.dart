class User {
  final String id;
  final String name;
  final String email;
  final String passwordHash;
  final String? profileImage;
  final String? bio;
  final String? preferredPaymentMethod;
  final DateTime createdAt;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.passwordHash,
    this.profileImage,
    this.bio,
    this.preferredPaymentMethod,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  // Convert User to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'passwordHash': passwordHash,
      'profileImage': profileImage,
      'bio': bio,
      'preferredPaymentMethod': preferredPaymentMethod,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  // Create User from JSON
  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      passwordHash: json['passwordHash'] as String,
      profileImage: json['profileImage'] as String?,
      bio: json['bio'] as String?,
      preferredPaymentMethod: json['preferredPaymentMethod'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  // Create a copy with updated fields
  User copyWith({
    String? name,
    String? email,
    String? profileImage,
    String? bio,
    String? preferredPaymentMethod,
  }) {
    return User(
      id: id,
      name: name ?? this.name,
      email: email ?? this.email,
      passwordHash: passwordHash,
      profileImage: profileImage ?? this.profileImage,
      bio: bio ?? this.bio,
      preferredPaymentMethod:
          preferredPaymentMethod ?? this.preferredPaymentMethod,
      createdAt: createdAt,
    );
  }
}
