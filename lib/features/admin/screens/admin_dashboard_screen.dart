import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:connext_app/core/theme/app_theme.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final email = user?.email ?? 'Admin';
    final initial = email.isNotEmpty ? email[0].toUpperCase() : 'A';

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/home'),
        ),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ── Header ────────────────────────────────────────────────
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Admin Moderation',
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineSmall
                                        ?.copyWith(fontWeight: FontWeight.w700),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Community safety control panel',
                                    style:
                                        Theme.of(context).textTheme.bodyMedium,
                                  ),
                                ],
                              ),
                            ),
                            CircleAvatar(
                              radius: 22,
                              backgroundColor: AppColors.primary,
                              child: Text(
                                initial,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: AppSpacing.lg),

                        // ── Stats Row ─────────────────────────────────────────────
                        Text(
                          'Overview',
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Row(
                          children: [
                            Expanded(
                              child: _StatCard(
                                label: 'Total\nReports',
                                icon: Icons.flag_rounded,
                                color: AppColors.error,
                                stream:
                                    FirebaseFirestore.instance
                                        .collection('reports')
                                        .snapshots(),
                                countAll: true,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _StatCard(
                                label: 'Pending\nReports',
                                icon: Icons.pending_rounded,
                                color: AppColors.warning,
                                stream:
                                    FirebaseFirestore.instance
                                        .collection('reports')
                                        .where('status', isEqualTo: 'pending')
                                        .snapshots(),
                                countAll: true,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: _StatCard(
                                label: 'Banned\nUsers',
                                icon: Icons.block_rounded,
                                color: AppColors.error,
                                stream:
                                    FirebaseFirestore.instance
                                        .collection('user_moderation')
                                        .where('isBanned', isEqualTo: true)
                                        .snapshots(),
                                countAll: true,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _StatCard(
                                label: 'Total\nStrikes',
                                icon: Icons.warning_rounded,
                                color: AppColors.accent,
                                stream:
                                    FirebaseFirestore.instance
                                        .collection('user_moderation')
                                        .snapshots(),
                                countAll: false, // sums strikes field
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: AppSpacing.lg),

                        // ── Actions Grid ──────────────────────────────────────────
                        Text(
                          'Moderation Actions',
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        SizedBox(
                          height: 220,
                          child: GridView.builder(
                            physics: const NeverScrollableScrollPhysics(),
                            shrinkWrap: true,
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  mainAxisSpacing: 12,
                                  crossAxisSpacing: 12,
                                  childAspectRatio: 1.2,
                                ),
                            itemCount: 4,
                            itemBuilder: (context, index) {
                              if (index == 0) {
                                return _ActionCard(
                                  icon: Icons.flag_rounded,
                                  label: 'View Reports',
                                  color: AppColors.error,
                                  onTap: () => context.go('/admin/reports'),
                                );
                              } else if (index == 1) {
                                return _ActionCard(
                                  icon: Icons.warning_rounded,
                                  label: 'User Strikes',
                                  color: AppColors.warning,
                                  onTap: () => context.go('/admin/strikes'),
                                );
                              } else if (index == 2) {
                                return _ActionCard(
                                  icon: Icons.block_rounded,
                                  label: 'Banned Users',
                                  color: AppColors.textSecondary,
                                  onTap: () => context.go('/admin/strikes'),
                                );
                              } else {
                                return _ActionCard(
                                  icon: Icons.history_rounded,
                                  label: 'Mod Logs',
                                  color: AppColors.accent,
                                  onTap: () {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: const Text(
                                          'Moderation Logs — coming soon.',
                                        ),
                                        behavior: SnackBarBehavior.floating,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                        margin: const EdgeInsets.all(16),
                                      ),
                                    );
                                  },
                                );
                              }
                            },
                          ),
                        ),

                        const SizedBox(height: AppSpacing.lg),

                        // ── Back to App ───────────────────────────────────────────
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            icon: const Icon(Icons.arrow_back_rounded),
                            label: const Text('Back to App'),
                            onPressed: () => context.go('/home'),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

// ── Stat Card ─────────────────────────────────────────────────────────────────
class _StatCard extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final Stream<QuerySnapshot> stream;
  final bool countAll; // true = count docs, false = sum strikes

  const _StatCard({
    required this.label,
    required this.icon,
    required this.color,
    required this.stream,
    required this.countAll,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: stream,
      builder: (context, snap) {
        if (!snap.hasData) {
          return const SizedBox(
            height: 80,
            child: Center(child: CircularProgressIndicator()),
          );
        }

        int value = 0;
        if (countAll) {
          value = snap.data!.docs.length;
        } else {
          // Sum strikes
          for (final doc in snap.data!.docs) {
            final data = doc.data() as Map<String, dynamic>;
            value += (data['strikes'] ?? 0) as int;
          }
        }
        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: const [AppShadows.soft],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: color, size: 22),
              const SizedBox(height: 12),
              Text(
                '$value',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
              ),
              Text(
                label,
                style: const TextStyle(fontSize: 11, color: AppColors.textHint),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ── Action Card ───────────────────────────────────────────────────────────────
class _ActionCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionCard({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [AppShadows.soft],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 26),
            const SizedBox(height: 14),
            Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}
