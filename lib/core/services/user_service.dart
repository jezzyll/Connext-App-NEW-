import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:connext_app/core/models/user_model.dart';

class UserService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Create user profile in Firestore
  Future<void> createUserProfile({
    required String uid,
    required String name,
    required String email,
    List<String> conditions = const [],
  }) async {
    try {
      final userRef = _firestore.collection('users').doc(uid);
      final userModel = UserModel(
        uid: uid,
        name: name,
        email: email,
        conditions: conditions,
        verified: false,
        role: 'patient',
      );

      await userRef.set({
        ...userModel.toMap(),
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to create user profile: $e');
    }
  }

  /// Ensures a minimal user doc exists on login without overwriting existing data.
  /// Safe to call on every login — only writes when the document doesn't exist.
  Future<void> upsertUserOnLogin({
    required String uid,
    required String email,
  }) async {
    try {
      final ref = _firestore.collection('users').doc(uid);
      final snap = await ref.get();
      if (!snap.exists) {
        final defaultDisplayName =
            email.contains('@') ? email.split('@').first : email;
        await ref.set({
          'email': email,
          'name': '',
          'displayName': defaultDisplayName,
          'verified': false,
          'verificationStatus': 'not_verified',
          'conditions': [],
          'role': 'patient',
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
    } catch (e) {
      // Non-fatal — log and continue so login is never blocked
      // ignore: avoid_print
      print('upsertUserOnLogin error: $e');
    }
  }

  // Fetch user profile from Firestore
  Future<UserModel?> fetchUserProfile(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists && doc.data() != null) {
        return UserModel.fromMap(doc.data()!, doc.id);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to fetch user profile: $e');
    }
  }

  // Update user conditions
  Future<void> updateConditions(String uid, List<String> conditions) async {
    try {
      await _firestore.collection('users').doc(uid).set({
        'conditions': conditions,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e) {
      throw Exception('Failed to update conditions: $e');
    }
  }
}
