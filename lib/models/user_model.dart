import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String id;
  final String name;
  final String email;
  final String? profileImage;
  final String? gender;
  final String? bio;
  final String? preferredPaymentMethod;
  final Timestamp createdAt;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.profileImage,
    this.bio,
    this.gender,
    this.preferredPaymentMethod,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'profileImage': profileImage,
      'bio': bio,
      'gender': gender,
      'preferredPaymentMethod': preferredPaymentMethod,
      'createdAt': createdAt,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      profileImage: map['profileImage'],
      bio: map['bio'],
      gender: map['gender'],
      preferredPaymentMethod: map['preferredPaymentMethod'],
      createdAt: map['createdAt'] ?? Timestamp.now(),
    );
  }
}
