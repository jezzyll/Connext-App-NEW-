import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:connext_app/core/theme/app_theme.dart';
import 'package:connext_app/core/providers/user_provider.dart';
import 'package:connext_app/core/widgets/primary_button.dart';
import 'package:connext_app/core/services/moderation_service.dart';
import 'package:intl/intl.dart';

class ChatScreen extends StatefulWidget {
  final String communityName;
  final String communityId;

  const ChatScreen({
    super.key,
    required this.communityName,
    required this.communityId,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _messageController = TextEditingController();
  final _moderation = ModerationService();

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  // ✅ SAFE SEND (no vanish)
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

    // ── Moderation guard (pre-send only, no other changes) ─────────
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
      return; // Do NOT send toxic message
    }
    // ── End moderation guard ────────────────────────────────────────

    await FirebaseFirestore.instance
        .collection('communities')
        .doc(widget.communityId)
        .collection('messages')
        .add({
          'content': text,
          'senderId': user.uid,
          'senderEmail': user.email,
          'createdAt': FieldValue.serverTimestamp(),
        });

    _messageController.clear();
  }

  // ── Start Private Chat from group member tap ─────────────────────────
  Future<void> _startPrivateChat(String otherUid, String otherEmail) async {
    final myUid = FirebaseAuth.instance.currentUser!.uid;

    // Find existing chat
    final chatQuery =
        await FirebaseFirestore.instance
            .collection('private_chats')
            .where('members', arrayContains: myUid)
            .get();

    for (final doc in chatQuery.docs) {
      if ((doc['members'] as List).contains(otherUid)) {
        if (!mounted) return;
        context.go(
          '/private-chat/${doc.id}?otherEmail=${Uri.encodeComponent(otherEmail)}',
        );
        return;
      }
    }

    // Create new chat
    final newChat = await FirebaseFirestore.instance
        .collection('private_chats')
        .add({
          'members': [myUid, otherUid],
          'lastMessage': '',
          'updatedAt': FieldValue.serverTimestamp(),
        });

    if (!mounted) return;
    context.go(
      '/private-chat/${newChat.id}?otherEmail=${Uri.encodeComponent(otherEmail)}',
    );
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);

    // ✅ SAFE ACCESS CHECK
    final hasAccess = userProvider.conditions.contains(widget.communityId);

    if (!hasAccess) {
      return Scaffold(
        appBar: AppBar(title: const Text('Access Denied')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.lock_person_rounded, size: 64),
              const SizedBox(height: 16),
              const Text('You are not a member of this community.'),
              const SizedBox(height: 16),
              PrimaryButton(
                text: 'Go Back',
                onPressed: () => context.go('/home'),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      body: Column(
        children: [
          _buildChatAppBar(),

          /// 🔥 MESSAGES STREAM
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream:
                  FirebaseFirestore.instance
                      .collection('communities')
                      .doc(widget.communityId)
                      .collection('messages')
                      .orderBy('createdAt', descending: false)
                      .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(child: Text('No messages yet.'));
                }

                final messages = snapshot.data!.docs;

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final data = messages[index].data() as Map<String, dynamic>;

                    final isMe =
                        data['senderId'] ==
                        FirebaseAuth.instance.currentUser?.uid;
                    final senderEmail = (data['senderEmail'] as String? ?? '?');
                    final senderId = data['senderId'] as String? ?? '';
                    final initial =
                        senderEmail.isNotEmpty
                            ? senderEmail[0].toUpperCase()
                            : '?';

                    // Timestamp
                    final ts = data['createdAt'] as Timestamp?;
                    final time = ts?.toDate();
                    String timeLabel = '';
                    if (time != null) {
                      final now = DateTime.now();
                      final isToday =
                          time.year == now.year &&
                          time.month == now.month &&
                          time.day == now.day;
                      timeLabel =
                          isToday
                              ? DateFormat.jm().format(time)
                              : DateFormat('d MMM, h:mm a').format(time);
                    }

                    // Avatar widget
                    final avatar = GestureDetector(
                      onTap:
                          isMe
                              ? null
                              : () {
                                showModalBottomSheet(
                                  context: context,
                                  shape: const RoundedRectangleBorder(
                                    borderRadius: BorderRadius.vertical(
                                      top: Radius.circular(20),
                                    ),
                                  ),
                                  builder:
                                      (_) => Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const SizedBox(height: 8),
                                          Container(
                                            width: 40,
                                            height: 4,
                                            decoration: BoxDecoration(
                                              color: Colors.grey.shade300,
                                              borderRadius:
                                                  BorderRadius.circular(2),
                                            ),
                                          ),
                                          ListTile(
                                            leading: CircleAvatar(
                                              backgroundColor:
                                                  AppColors.primarySurface,
                                              child: Text(
                                                initial,
                                                style: const TextStyle(
                                                  color: AppColors.primary,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                            title: Text(senderEmail),
                                            subtitle: const Text(
                                              'Start private chat',
                                            ),
                                            trailing: const Icon(
                                              Icons.chat_bubble_outline_rounded,
                                              color: AppColors.primary,
                                            ),
                                            onTap: () {
                                              Navigator.of(context).pop();
                                              _startPrivateChat(
                                                senderId,
                                                senderEmail,
                                              );
                                            },
                                          ),
                                          const SizedBox(height: 16),
                                        ],
                                      ),
                                );
                              },
                      child: CircleAvatar(
                        radius: 16,
                        backgroundColor: AppColors.primary.withAlpha(40),
                        child: Text(
                          initial,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    );

                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        mainAxisAlignment:
                            isMe
                                ? MainAxisAlignment.end
                                : MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          if (!isMe) ...[avatar, const SizedBox(width: 6)],
                          ConstrainedBox(
                            constraints: BoxConstraints(
                              maxWidth:
                                  MediaQuery.of(context).size.width * 0.65,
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
                                      color:
                                          isMe ? Colors.white : Colors.black87,
                                    ),
                                  ),
                                  if (timeLabel.isNotEmpty) ...[
                                    const SizedBox(height: 4),
                                    Text(
                                      timeLabel,
                                      style: TextStyle(
                                        fontSize: 10,
                                        color:
                                            isMe ? Colors.white70 : Colors.grey,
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
            ),
          ),

          _buildBottomSection(),
        ],
      ),
    );
  }

  /// 🔹 APP BAR
  Widget _buildChatAppBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: AppColors.primary,
      child: SafeArea(
        child: Row(
          children: [
            IconButton(
              icon: const Icon(Icons.arrow_back_ios_rounded),
              color: Colors.white,
              onPressed: () => context.go('/home'),
            ),
            Text(
              widget.communityName,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 🔹 BOTTOM SECTION (Moderation Stream + Input)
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

  /// 🔹 INPUT BAR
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
                        : 'Message the community...',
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
