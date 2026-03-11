import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String name;
  final String email;
  final String? displayName;
  final List<String> conditions;
  final bool verified;
  final String? verificationStatus;
  final bool isBanned;
  final String role;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  UserModel({
    required this.uid,
    required this.name,
    required this.email,
    this.displayName,
    required this.conditions,
    this.verified = false,
    this.verificationStatus,
    this.isBanned = false,
    this.role = 'patient',
    this.createdAt,
    this.updatedAt,
  });

  factory UserModel.fromMap(Map<String, dynamic> data, String documentId) {
    return UserModel(
      uid: documentId,
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      displayName: data['displayName'] as String?,
      conditions: List<String>.from(data['conditions'] ?? []),
      verified: data['verified'] ?? false,
      verificationStatus: data['verificationStatus'] as String?,
      isBanned: data['isBanned'] ?? false,
      role: data['role'] ?? 'patient',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'displayName': displayName,
      'conditions': conditions,
      'verified': verified,
      'verificationStatus': verificationStatus,
      'isBanned': isBanned,
      'role': role,
      'createdAt': createdAt ?? FieldValue.serverTimestamp(),
      'updatedAt': updatedAt ?? FieldValue.serverTimestamp(),
    };
  }
}
