import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

import 'package:connext_app/core/theme/app_theme.dart';

class AdminStrikesScreen extends StatelessWidget {
  const AdminStrikesScreen({super.key});

  static String _formatTs(Timestamp? ts) {
    if (ts == null) return '';
    final date = ts.toDate();
    final now = DateTime.now();
    if (DateUtils.isSameDay(date, now)) return DateFormat.jm().format(date);
    return DateFormat('dd MMM, jm').format(date);
  }

  Future<void> _toggleBan(
    BuildContext context,
    String uid,
    bool currentlyBanned,
  ) async {
    final action = currentlyBanned ? 'Unban' : 'Ban';

    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (_) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: Text('$action User?'),
            content: Text(
              currentlyBanned
                  ? 'This will restore the user\'s ability to send messages and reset their strikes.'
                  : 'This will permanently prevent the user from sending messages.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      currentlyBanned ? AppColors.success : AppColors.error,
                ),
                onPressed: () => Navigator.of(context).pop(true),
                child: Text(action),
              ),
            ],
          ),
    );

    if (confirmed != true) return;

    if (currentlyBanned) {
      await FirebaseFirestore.instance
          .collection('user_moderation')
          .doc(uid)
          .update({'isBanned': false, 'strikes': 0});
    } else {
      await FirebaseFirestore.instance
          .collection('user_moderation')
          .doc(uid)
          .update({'isBanned': true});
    }

    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(currentlyBanned ? 'User unbanned.' : 'User banned.'),
        backgroundColor: currentlyBanned ? AppColors.success : AppColors.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // ── AppBar ──────────────────────────────────────────────────
        SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => context.go('/admin'),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: const [AppShadows.soft],
                    ),
                    child: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      size: 18,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  'User Strikes & Bans',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
        ),

        // ── Strike List ───────────────────────────────────────────
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream:
                FirebaseFirestore.instance
                    .collection('user_moderation')
                    .snapshots(),
            builder: (context, snap) {
              if (snap.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              final docs = snap.data?.docs ?? [];

              if (docs.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.verified_user_rounded,
                        size: 56,
                        color: AppColors.textHint,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'No strike records yet.',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: AppColors.textHint,
                        ),
                      ),
                    ],
                  ),
                );
              }

              return ListView.separated(
                padding: const EdgeInsets.all(AppSpacing.md),
                itemCount: docs.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final data = docs[index].data() as Map<String, dynamic>;
                  final uid = docs[index].id;
                  final strikes = (data['strikes'] ?? 0) as int;
                  final isBanned = data['isBanned'] == true;
                  final lastStrike = data['lastStrikeAt'] as Timestamp?;
                  final timeLabel = _formatTs(lastStrike);
                  final initial = uid.isNotEmpty ? uid[0].toUpperCase() : 'U';

                  return FutureBuilder<DocumentSnapshot>(
                    future:
                        FirebaseFirestore.instance
                            .collection('users')
                            .doc(uid)
                            .get(),
                    builder: (context, userSnap) {
                      final userData =
                          userSnap.data?.data() as Map<String, dynamic>?;
                      final email = userData?['email'] as String? ?? uid;
                      final displayInitial =
                          email.isNotEmpty ? email[0].toUpperCase() : initial;

                      return Container(
                        decoration: BoxDecoration(
                          color:
                              isBanned
                                  ? AppColors.error.withAlpha(12)
                                  : Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border:
                              isBanned
                                  ? Border.all(
                                    color: AppColors.error.withAlpha(60),
                                  )
                                  : null,
                          boxShadow: const [AppShadows.soft],
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  CircleAvatar(
                                    radius: 18,
                                    backgroundColor:
                                        isBanned
                                            ? AppColors.error.withAlpha(40)
                                            : AppColors.primarySurface,
                                    child: Text(
                                      displayInitial,
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color:
                                            isBanned
                                                ? AppColors.error
                                                : AppColors.primary,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          email,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w600,
                                            fontSize: 13,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        if (timeLabel.isNotEmpty)
                                          Text(
                                            'Last strike: $timeLabel',
                                            style: const TextStyle(
                                              fontSize: 11,
                                              color: AppColors.textHint,
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                  // Status badge
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color:
                                          isBanned
                                              ? AppColors.error.withAlpha(30)
                                              : AppColors.warning.withAlpha(30),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      isBanned
                                          ? '🚫 Banned'
                                          : '⚠️ $strikes strike${strikes != 1 ? 's' : ''}',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color:
                                            isBanned
                                                ? AppColors.error
                                                : AppColors.warning,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              const Divider(height: 1),
                              const SizedBox(height: 8),
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton.icon(
                                  key: ValueKey('${uid}_ban_btn'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor:
                                        isBanned
                                            ? AppColors.success
                                            : AppColors.error,
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 10,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  icon: Icon(
                                    isBanned
                                        ? Icons.check_circle_rounded
                                        : Icons.block_rounded,
                                    size: 16,
                                  ),
                                  label: Text(
                                    isBanned ? 'Unban User' : 'Ban User',
                                    style: const TextStyle(fontSize: 13),
                                  ),
                                  onPressed:
                                      () => _toggleBan(context, uid, isBanned),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
