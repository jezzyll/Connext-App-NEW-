import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:connext_app/core/theme/app_theme.dart';
import 'package:connext_app/core/providers/user_provider.dart';

class CommunitiesScreen extends StatelessWidget {
  const CommunitiesScreen({super.key});

  static const _conditions = [
    {
      'id': 'cancer',
      'name': 'Cancer Support',
      'icon': Icons.local_hospital_rounded,
      'members': '2.4k',
      'active': '128 online',
      'color': Color(0xFFB71C1C),
      'colorSurface': Color(0xFFFFEBEE),
    },
    {
      'id': 'diabetes',
      'name': 'Diabetes',
      'icon': Icons.monitor_heart_rounded,
      'members': '1.8k',
      'active': '94 online',
      'color': Color(0xFF0277BD),
      'colorSurface': Color(0xFFE1F5FE),
    },
    {
      'id': 'heart_disease',
      'name': 'Heart Disease',
      'icon': Icons.favorite_rounded,
      'members': '3.1k',
      'active': '203 online',
      'color': Color(0xFF880E4F),
      'colorSurface': Color(0xFFFCE4EC),
    },
    {
      'id': 'arthritis',
      'name': 'Arthritis',
      'icon': Icons.accessibility_new_rounded,
      'members': '940',
      'active': '47 online',
      'color': Color(0xFFE65100),
      'colorSurface': Color(0xFFFFF3E0),
    },
    {
      'id': 'copd',
      'name': 'COPD',
      'icon': Icons.air_rounded,
      'members': '1.2k',
      'active': '61 online',
      'color': Color(0xFF1B5E20),
      'colorSurface': Color(0xFFE8F5E9),
    },
  ];

  @override
  Widget build(BuildContext context) {
    // Shell provides Scaffold — return Column with custom header + list
    return Consumer<UserProvider>(
      builder: (context, userProvider, child) {
        final userConditions = userProvider.conditions;

        return Column(
          children: [
            // ─── Custom AppBar ──────────────────────────────────────────────
            Container(
              color: AppColors.primary,
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      Text(
                        'Communities',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // ─── Search hint ────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
              child: Container(
                height: 46,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: const [AppShadows.soft],
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.search_rounded,
                      color: AppColors.textHint,
                      size: 20,
                    ),
                    SizedBox(width: 10),
                    Text(
                      'Search communities…',
                      style: TextStyle(color: AppColors.textHint, fontSize: 14),
                    ),
                  ],
                ),
              ),
            ),

            // ─── Community list ─────────────────────────────────────────────
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                itemCount: _conditions.length,
                itemBuilder: (context, index) {
                  final c = _conditions[index];
                  final id = c['id'] as String;
                  final name = c['name'] as String;
                  final icon = c['icon'] as IconData;
                  final members = c['members'] as String;
                  final active = c['active'] as String;
                  final color = c['color'] as Color;
                  final colorSurface = c['colorSurface'] as Color;

                  // Check if joined using strict conditionId match
                  final isJoined = userConditions.contains(id);

                  return _CommunityCard(
                    name: name,
                    icon: icon,
                    members: members,
                    active: active,
                    color: color,
                    colorSurface: colorSurface,
                    isJoined: isJoined,
                    onTap: () => context.go('/chat?communityId=$id&name=$name'),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

class _CommunityCard extends StatelessWidget {
  final String name;
  final IconData icon;
  final String members;
  final String active;
  final Color color;
  final Color colorSurface;
  final bool isJoined;
  final VoidCallback onTap;

  const _CommunityCard({
    required this.name,
    required this.icon,
    required this.members,
    required this.active,
    required this.color,
    required this.colorSurface,
    this.isJoined = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.08),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(24),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: colorSurface,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Icon(icon, color: color, size: 30),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: Theme.of(
                            context,
                          ).textTheme.titleLarge?.copyWith(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            _pill(
                              icon: Icons.people_outline_rounded,
                              label: '$members members',
                              bgColor: AppColors.background,
                              textColor: AppColors.textSecondary,
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            _pill(
                              icon: Icons.circle,
                              label: active,
                              bgColor: AppColors.successSurface,
                              textColor: AppColors.success,
                              iconSize: 6,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.arrow_forward_ios_rounded,
                      color: AppColors.textHint,
                      size: 14,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _pill({
    required IconData icon,
    required String label,
    required Color bgColor,
    required Color textColor,
    double iconSize = 12,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: iconSize, color: textColor),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w500,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }
}
