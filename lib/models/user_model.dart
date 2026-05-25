/// User model for Firestore
library;

import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String name;
  final String email;
  final String? phone;
  final String? photoUrl;
  final String? location;
  final String role; // 'admin' | 'farmer'
  final String language; // 'en', 'mr', 'hi', etc.
  final String subscriptionType; // 'free' | 'monthly' | 'yearly' | 'enterprise'
  final bool isBlocked;
  final DateTime createdAt;
  final DateTime updatedAt;

  UserModel({
    required this.uid,
    required this.name,
    required this.email,
    this.phone,
    this.photoUrl,
    this.location,
    this.role = 'farmer',
    this.language = 'en',
    this.subscriptionType = 'free',
    this.isBlocked = false,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  bool get isAdmin => role == 'admin';
  bool get isPremium =>
      subscriptionType == 'monthly' ||
      subscriptionType == 'yearly' ||
      subscriptionType == 'enterprise';

  /// Create from Firestore document
  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      phone: map['phone'],
      photoUrl: map['photoUrl'],
      location: map['location'],
      role: map['role'] ?? 'farmer',
      language: map['language'] ?? 'en',
      subscriptionType: map['subscriptionType'] ?? 'free',
      isBlocked: map['isBlocked'] ?? false,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  /// Convert to Firestore map
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'phone': phone,
      'photoUrl': photoUrl,
      'location': location,
      'role': role,
      'language': language,
      'subscriptionType': subscriptionType,
      'isBlocked': isBlocked,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  /// Copy with new values
  UserModel copyWith({
    String? name,
    String? email,
    String? phone,
    String? photoUrl,
    String? location,
    String? role,
    String? language,
    String? subscriptionType,
    bool? isBlocked,
  }) {
    return UserModel(
      uid: uid,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      photoUrl: photoUrl ?? this.photoUrl,
      location: location ?? this.location,
      role: role ?? this.role,
      language: language ?? this.language,
      subscriptionType: subscriptionType ?? this.subscriptionType,
      isBlocked: isBlocked ?? this.isBlocked,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
    );
  }
}
