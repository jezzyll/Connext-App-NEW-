import 'package:flutter/material.dart';
import 'package:connext_app/core/theme/app_theme.dart';
import 'package:connext_app/core/widgets/connext_app_bar.dart';
import 'package:connext_app/core/widgets/connext_bottom_nav.dart';
import 'package:go_router/go_router.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const PreferredSize(
        preferredSize: Size.fromHeight(80),
        child: Padding(
          padding: EdgeInsets.only(top: 10),
          child: ConnextAppBar(title: 'Dashboard'),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ─── Welcome Header ──────────────────────────────────────────
            const _GreetingHeader(name: 'Alex'),
            const SizedBox(height: AppSpacing.lg),

            // ─── Verification Status Card ────────────────────────────────
            const _StatusCard(
              title: 'Identity Verification',
              subtitle: 'Verify your status to gain full access',
              status: 'Pending Review',
              icon: Icons.verified_user_rounded,
              statusColor: Color(0xFFF59E0B), // Amber 500
              statusBgColor: Color(0xFFFFFBEB), // Amber 50
            ),
            const SizedBox(height: AppSpacing.lg),

            // ─── My Communities Section ──────────────────────────────────
            _buildSectionHeader(context, 'My Communities', '/communities'),
            const SizedBox(height: AppSpacing.md),
            const _CommunityGrid(),
            const SizedBox(height: AppSpacing.lg),

            // ─── Daily Health Tip ────────────────────────────────────────
            const _HealthTipCard(
              tip:
                  'Connecting with others can significantly reduce stress and improve mental wellbeing.',
              author: 'Mental Health Foundation',
            ),
            const SizedBox(height: AppSpacing.xl),
          ],
        ),
      ),
      bottomNavigationBar: const ConnextBottomNav(currentIndex: 0),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title, String route) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: -0.5,
          ),
        ),
        TextButton(
          onPressed: () => context.go(route),
          child: const Text('View All'),
        ),
      ],
    );
  }
}

class _GreetingHeader extends StatelessWidget {
  final String name;
  const _GreetingHeader({required this.name});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Good morning,',
          style: Theme.of(
            context,
          ).textTheme.bodyLarge?.copyWith(color: AppColors.textSecondary),
        ),
        Text(
          '$name!',
          style: Theme.of(context).textTheme.headlineLarge?.copyWith(
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}

class _StatusCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String status;
  final IconData icon;
  final Color statusColor;
  final Color statusBgColor;

  const _StatusCard({
    required this.title,
    required this.subtitle,
    required this.status,
    required this.icon,
    required this.statusColor,
    required this.statusBgColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [AppShadows.medium],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.primarySurface,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, color: AppColors.primary, size: 28),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: AppSpacing.sm),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: statusBgColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    status,
                    style: TextStyle(
                      color: statusColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Icon(
            Icons.chevron_right_rounded,
            color: AppColors.textHint.withValues(alpha: 0.5),
          ),
        ],
      ),
    );
  }
}

class _CommunityGrid extends StatelessWidget {
  const _CommunityGrid();

  @override
  Widget build(BuildContext context) {
    final communities = [
      {
        'name': 'Cancer Support',
        'icon': Icons.local_hospital_rounded,
        'color': Colors.red,
      },
      {
        'name': 'Diabetes',
        'icon': Icons.monitor_heart_rounded,
        'color': Colors.blue,
      },
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: AppSpacing.md,
        mainAxisSpacing: AppSpacing.md,
        childAspectRatio: 1.2,
      ),
      itemCount: communities.length,
      itemBuilder: (context, index) {
        final c = communities[index];
        return InkWell(
          onTap: () => context.go('/chat?name=${c['name']}'),
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(24),
              boxShadow: const [AppShadows.soft],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  decoration: BoxDecoration(
                    color: (c['color'] as Color).withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    c['icon'] as IconData,
                    color: c['color'] as Color,
                    size: 20,
                  ),
                ),
                const Spacer(),
                Text(
                  c['name'] as String,
                  style: Theme.of(
                    context,
                  ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Text(
                  'Active now',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.success,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _HealthTipCard extends StatelessWidget {
  final String tip;
  final String author;

  const _HealthTipCard({required this.tip, required this.author});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primary, AppColors.primaryDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [AppShadows.teal],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.lightbulb_rounded, color: Colors.white, size: 28),
          const SizedBox(height: AppSpacing.md),
          Text(
            tip,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w600,
              height: 1.5,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            '— $author',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.8),
              fontSize: 13,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }
}
