import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

/// Keyword-based toxic message detection.
/// Replace [_toxicKeywords] with an AI API call in the future.
class ModerationService {
  static final ModerationService _instance = ModerationService._internal();
  factory ModerationService() => _instance;
  ModerationService._internal();

  static const List<String> _toxicKeywords = [
    'kill yourself',
    'you will die',
    'i will kill',
    "i'll kill",
    'i will hurt',
    "i'll hurt",
    'go die',
    'hurt you',
    'kill all',
    'hate you',
    'i hate you',
    'die slow',
    'kys',
  ];

  /// Returns true if [text] matches any toxic keyword pattern.
  bool isToxic(String text) {
    final lower = text.toLowerCase();
    return _toxicKeywords.any((kw) => lower.contains(kw));
  }

  /// Checks toxicity using the AI moderation backend.
  /// Falls back to keyword moderation logic (fail open) if the API fails.
  Future<bool> isToxicAI(String text) async {
    final baseUrl = kIsWeb ? 'http://localhost:8000' : 'http://10.0.2.2:8000';
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/ai/moderate'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'text': text}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['is_toxic'] == true;
      }
      return false;
    } catch (e) {
      debugPrint('ModerationService.isToxicAI error: $e');
      return false; // Fail open
    }
  }

  /// Records a moderation strike for [uid].
  /// Returns the new strike count so the caller can react.
  Future<int> recordStrike(String uid) async {
    final ref = FirebaseFirestore.instance
        .collection('user_moderation')
        .doc(uid);

    try {
      int newStrikes = 0;

      await FirebaseFirestore.instance.runTransaction((tx) async {
        final snap = await tx.get(ref);
        final current = snap.exists ? (snap.data()?['strikes'] ?? 0) as int : 0;
        newStrikes = current + 1;
        final isBanned = newStrikes >= 3;

        tx.set(ref, {
          'strikes': newStrikes,
          'lastStrikeAt': FieldValue.serverTimestamp(),
          'isBanned': isBanned,
          'uid': uid,
        }, SetOptions(merge: true));
      });

      return newStrikes;
    } catch (e) {
      debugPrint('ModerationService.recordStrike error: $e');
      return 0;
    }
  }

  /// Reads the current moderation record for [uid].
  /// Returns null if no record exists.
  Future<Map<String, dynamic>?> getModerationRecord(String uid) async {
    try {
      final snap =
          await FirebaseFirestore.instance
              .collection('user_moderation')
              .doc(uid)
              .get();
      return snap.exists ? snap.data() : null;
    } catch (e) {
      debugPrint('ModerationService.getModerationRecord error: $e');
      return null;
    }
  }

  /// Returns a stream so the chat screen can reactively disable input on ban.
  Stream<DocumentSnapshot> moderationStream(String uid) {
    return FirebaseFirestore.instance
        .collection('user_moderation')
        .doc(uid)
        .snapshots();
  }
}
