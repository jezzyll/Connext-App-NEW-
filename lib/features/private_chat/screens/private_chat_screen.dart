import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';

import 'package:connext_app/core/theme/app_theme.dart';
import 'package:connext_app/core/services/moderation_service.dart';

class PrivateChatScreen extends StatefulWidget {
  final String chatId;
  final String otherEmail;

  const PrivateChatScreen({
    super.key,
    required this.chatId,
    required this.otherEmail,
  });

  @override
  State<PrivateChatScreen> createState() => _PrivateChatScreenState();
}

class _PrivateChatScreenState extends State<PrivateChatScreen> {
  final _messageController = TextEditingController();
  final _moderation = ModerationService();
  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _sendMessage(bool isBanned) async {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    if (isBanned) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('🚫 You are banned from sending messages.'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          margin: const EdgeInsets.all(16),
        ),
      );
      return;
    }

    // ── Moderation guard ───────────────────────────────────────────
    bool isMessageToxic = _moderation.isToxic(text);
    if (!isMessageToxic) {
      isMessageToxic = await _moderation.isToxicAI(text);
    }

    if (isMessageToxic) {
      final newStrikes = await _moderation.recordStrike(user.uid);
      if (!mounted) return;

      String warning;
      if (newStrikes >= 3) {
        warning = '🚫 You have been banned for repeated violations.';
      } else if (newStrikes == 2) {
        warning =
            '⚠️ Final warning! One more violation and you will be banned.';
      } else {
        warning = '⚠️ Warning: Toxic content detected. Please be respectful.';
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(warning),
          backgroundColor:
              newStrikes >= 3 ? AppColors.error : AppColors.warning,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          margin: const EdgeInsets.all(16),
        ),
      );
      _messageController.clear();
      return; // Do NOT send
    }
    // ── End moderation guard ───────────────────────────────────────

    final chatRef = FirebaseFirestore.instance
        .collection('private_chats')
        .doc(widget.chatId);

    await chatRef.collection('messages').add({
      'content': text,
      'senderId': user.uid,
      'senderEmail': user.email,
      'createdAt': FieldValue.serverTimestamp(),
    });

    // Update lastMessage on parent doc using set+merge for robustness
    await chatRef.set({
      'lastMessage': text,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    _messageController.clear();
  }

  static String _formatTs(Timestamp? ts) {
    if (ts == null) return '';
    final date = ts.toDate();
    final now = DateTime.now();
    if (DateUtils.isSameDay(date, now)) return DateFormat.jm().format(date);
    if (DateUtils.isSameDay(date, now.subtract(const Duration(days: 1)))) {
      return 'Yesterday';
    }
    return DateFormat('dd MMM, jm').format(date);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          _buildAppBar(),
          Expanded(child: _buildMessageList()),
          _buildBottomSection(),
        ],
      ),
    );
  }

  Widget _buildAppBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: AppColors.primary,
      child: SafeArea(
        child: Row(
          children: [
            IconButton(
              icon: const Icon(Icons.arrow_back_ios_rounded),
              color: Colors.white,
              onPressed: () => context.go('/private-chats'),
            ),
            const Icon(Icons.lock_rounded, color: Colors.white70, size: 16),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                widget.otherEmail,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageList() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    return StreamBuilder<QuerySnapshot>(
      stream:
          FirebaseFirestore.instance
              .collection('private_chats')
              .doc(widget.chatId)
              .collection('messages')
              .orderBy('createdAt', descending: false)
              .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final messages = snapshot.data?.docs ?? [];

        if (messages.isEmpty) {
          return const Center(child: Text('No messages yet. Say hello!'));
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: messages.length,
          itemBuilder: (context, index) {
            final data = messages[index].data() as Map<String, dynamic>;
            final isMe = data['senderId'] == uid;
            final senderEmail = data['senderEmail'] as String? ?? '?';
            final initial =
                senderEmail.isNotEmpty ? senderEmail[0].toUpperCase() : '?';
            final ts = data['createdAt'] as Timestamp?;
            final timeLabel = _formatTs(ts);

            final avatar = CircleAvatar(
              radius: 14,
              backgroundColor: AppColors.primary.withAlpha(40),
              child: Text(
                initial,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 11,
                  color: AppColors.primary,
                ),
              ),
            );

            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                mainAxisAlignment:
                    isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (!isMe) ...[avatar, const SizedBox(width: 6)],
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.of(context).size.width * 0.65,
                    ),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: isMe ? AppColors.primary : Colors.white,
                        borderRadius: BorderRadius.only(
                          topLeft: const Radius.circular(16),
                          topRight: const Radius.circular(16),
                          bottomLeft: Radius.circular(isMe ? 16 : 4),
                          bottomRight: Radius.circular(isMe ? 4 : 16),
                        ),
                        boxShadow: const [AppShadows.soft],
                      ),
                      child: Column(
                        crossAxisAlignment:
                            isMe
                                ? CrossAxisAlignment.end
                                : CrossAxisAlignment.start,
                        children: [
                          Text(
                            data['content'] ?? '',
                            style: TextStyle(
                              color: isMe ? Colors.white : Colors.black87,
                            ),
                          ),
                          if (timeLabel.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              timeLabel,
                              style: TextStyle(
                                fontSize: 10,
                                color: isMe ? Colors.white70 : Colors.grey,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  if (isMe) ...[const SizedBox(width: 6), avatar],
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildBottomSection() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return const SizedBox.shrink();

    return StreamBuilder<DocumentSnapshot>(
      stream: _moderation.moderationStream(uid),
      builder: (context, snapshot) {
        bool isBanned = false;
        if (snapshot.hasData && snapshot.data!.exists) {
          final data = snapshot.data!.data() as Map<String, dynamic>;
          isBanned = data['isBanned'] == true;
        }

        return Column(
          children: [
            if (isBanned)
              Container(
                width: double.infinity,
                color: AppColors.error,
                padding: const EdgeInsets.symmetric(
                  vertical: 10,
                  horizontal: 16,
                ),
                child: const Text(
                  'You are banned due to repeated violations.',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            _buildInputBar(isBanned),
          ],
        );
      },
    );
  }

  Widget _buildInputBar(bool isBanned) {
    return Container(
      padding: const EdgeInsets.all(12),
      color: Colors.white,
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _messageController,
              enabled: !isBanned,
              decoration: InputDecoration(
                hintText:
                    isBanned
                        ? 'You are banned from sending messages.'
                        : 'Write a private message...',
                border: const OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(12)),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            icon: const Icon(Icons.send),
            color: isBanned ? AppColors.textHint : AppColors.primary,
            onPressed: isBanned ? null : () => _sendMessage(isBanned),
          ),
        ],
      ),
    );
  }
}
