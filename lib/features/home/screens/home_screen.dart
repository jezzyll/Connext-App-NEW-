import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:connext_app/core/theme/app_theme.dart';
import 'package:connext_app/core/providers/user_provider.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<UserProvider>(context).user;
    final displayName =
        (user?.displayName?.isNotEmpty == true)
            ? user!.displayName!
            : (user == null
                ? 'User'
                : (user.email.isNotEmpty ? user.email : 'User'));

    // Build status badge
    Widget? badge;
    switch (user?.verificationStatus) {
      case 'verified':
        badge = const Tooltip(
          message: 'Verified Patient',
          child: Icon(Icons.verified_rounded, color: Colors.blue, size: 20),
        );
        break;
      case 'self_declared':
        badge = const Tooltip(
          message: 'Self-Declared Patient',
          child: Icon(Icons.verified_rounded, color: Colors.orange, size: 20),
        );
        break;
      case 'banned':
        badge = const Tooltip(
          message: 'Account Restricted',
          child: Icon(Icons.block_rounded, color: Colors.red, size: 20),
        );
        break;
      default:
        badge = null;
    }

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// 🔹 HEADER
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    RichText(
                      text: TextSpan(
                        style: Theme.of(context).textTheme.headlineSmall,
                        children: [
                          const TextSpan(text: 'Welcome back,\n'),
                          TextSpan(
                            text: displayName,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                    if (badge != null) ...[const SizedBox(width: 8), badge],
                  ],
                ),
                CircleAvatar(
                  radius: 22,
                  backgroundColor: AppColors.primary,
                  child: Text(
                    displayName.isNotEmpty ? displayName[0].toUpperCase() : 'U',
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
              ],
            ),

            const SizedBox(height: AppSpacing.lg),

            /// 🔹 VERIFIED CARD (hidden once user is verified)
            if (user?.verified != true) ...[
              GestureDetector(
                onTap: () => context.go('/verify'),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: const [AppShadows.soft],
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.verified_rounded, color: AppColors.warning),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Get Verified for the Verified Patient badge!',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                      Icon(Icons.arrow_forward_ios, size: 16),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
            ],

            /// 🔹 COMMUNITIES
            Text(
              'My Communities',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
            ),

            const SizedBox(height: AppSpacing.sm),

            _buildCommunityPills(context),

            const SizedBox(height: AppSpacing.lg),

            /// 🔹 DAILY INSIGHT
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(22),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Row(
                    children: [
                      Icon(Icons.format_quote, color: Colors.white),
                      SizedBox(width: 8),
                      Text(
                        'Daily Insight',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 12),
                  Text(
                    '"Healing takes courage, but you have a whole army behind you today."',
                    style: TextStyle(color: Colors.white, fontSize: 15),
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppSpacing.lg),

            /// 🔹 QUICK ACTIONS
            Text(
              'Quick Actions',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
            ),

            const SizedBox(height: AppSpacing.sm),

            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => context.go('/communities'),
                    child: _actionCard(
                      icon: Icons.forum_rounded,
                      title: 'Group Chat',
                      color: Colors.blue,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GestureDetector(
                    onTap: () => context.go('/private-chats'),
                    child: _actionCard(
                      icon: Icons.lock_rounded,
                      title: 'Private Chat',
                      color: Colors.purple,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => context.go('/report'),
                    child: _actionCard(
                      icon: Icons.shield_rounded,
                      title: 'Safety',
                      color: AppColors.warning,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GestureDetector(
                    onTap: () => context.go('/communities'),
                    child: _actionCard(
                      icon: Icons.menu_book_rounded,
                      title: 'Resources',
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// COMMUNITY PILLS
  Widget _buildCommunityPills(BuildContext context) {
    final conditions = Provider.of<UserProvider>(context).conditions;

    if (conditions.isEmpty) {
      return const Text('No communities joined yet.');
    }

    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children:
          conditions.map((condition) {
            return GestureDetector(
              onTap:
                  () => context.go(
                    '/chat?name=$condition&communityId=$condition',
                  ),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(50),
                  boxShadow: const [AppShadows.soft],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.circle, size: 8, color: AppColors.success),
                    const SizedBox(width: 8),
                    Text(
                      condition,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
    );
  }

  /// QUICK ACTION CARD
  Widget _actionCard({
    required IconData icon,
    required String title,
    required Color color,
  }) {
    return Container(
      height: 110,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [AppShadows.soft],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color),
          const Spacer(),
          Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
