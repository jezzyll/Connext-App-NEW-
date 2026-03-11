import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:connext_app/core/theme/app_theme.dart';
import 'package:connext_app/core/widgets/primary_button.dart';
import 'package:connext_app/core/providers/auth_provider.dart';
import 'package:connext_app/core/providers/user_provider.dart';

class SelectConditionScreen extends StatefulWidget {
  const SelectConditionScreen({super.key});

  @override
  State<SelectConditionScreen> createState() => _SelectConditionScreenState();
}

class _SelectConditionScreenState extends State<SelectConditionScreen> {
  final _searchController = TextEditingController();
  final Set<String> _selected = {};
  String _query = '';
  bool _isLoading = false;

  static const int _maxSelections = 3;

  static const List<Map<String, dynamic>> _allConditions = [
    {
      'id': 'cancer',
      'label': 'Cancer',
      'icon': Icons.local_hospital_rounded,
      'color': Color(0xFFEF4444),
    },
    {
      'id': 'heart_disease',
      'label': 'Heart Disease',
      'icon': Icons.favorite_rounded,
      'color': Color(0xFFEC4899),
    },
    {
      'id': 'diabetes',
      'label': 'Diabetes',
      'icon': Icons.monitor_heart_rounded,
      'color': Color(0xFF3B82F6),
    },
    {
      'id': 'chronic_pain',
      'label': 'Chronic Pain',
      'icon': Icons.healing_rounded,
      'color': Color(0xFFF59E0B),
    },
    {
      'id': 'arthritis',
      'label': 'Arthritis',
      'icon': Icons.accessibility_new_rounded,
      'color': Color(0xFF8B5CF6),
    },
    {
      'id': 'anxiety',
      'label': 'Anxiety',
      'icon': Icons.self_improvement_rounded,
      'color': Color(0xFF10B981),
    },
    {
      'id': 'depression',
      'label': 'Depression',
      'icon': Icons.psychology_rounded,
      'color': Color(0xFF6366F1),
    },
    {
      'id': 'asthma',
      'label': 'Asthma',
      'icon': Icons.air_rounded,
      'color': Color(0xFF14B8A6),
    },
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> get _filtered {
    if (_query.isEmpty) return _allConditions;
    return _allConditions
        .where(
          (c) => (c['label'] as String).toLowerCase().contains(
            _query.toLowerCase(),
          ),
        )
        .toList();
  }

  void _toggle(String id) {
    setState(() {
      if (_selected.contains(id)) {
        _selected.remove(id);
      } else {
        if (_selected.length >= _maxSelections) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('You can select up to 3 conditions.'),
              behavior: SnackBarBehavior.floating,
              backgroundColor: AppColors.textPrimary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              margin: const EdgeInsets.all(16),
            ),
          );
          return;
        }
        _selected.add(id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ─── Header ─────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppColors.primarySurface,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.medical_services_rounded,
                      color: AppColors.primary,
                      size: 26,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Select Condition',
                    style: Theme.of(context).textTheme.headlineLarge,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Choose the communities you belong to.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        'Select up to $_maxSelections',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color:
                              _selected.length >= _maxSelections
                                  ? AppColors.error
                                  : AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Spacer(),
                      if (_selected.isNotEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primarySurface,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '${_selected.length}/$_maxSelections selected',
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // ─── Search Bar ─────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: TextField(
                controller: _searchController,
                onChanged: (v) => setState(() => _query = v),
                decoration: InputDecoration(
                  hintText: 'Search conditions…',
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: AppColors.textHint,
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: AppColors.divider),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: AppColors.divider),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(
                      color: AppColors.primary,
                      width: 2,
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // ─── Grid ───────────────────────────────────────────────────
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                  childAspectRatio: 1.0,
                ),
                itemCount: _filtered.length,
                itemBuilder: (context, index) {
                  final item = _filtered[index];
                  final id = item['id'] as String;
                  final label = item['label'] as String;
                  final icon = item['icon'] as IconData;
                  final color = item['color'] as Color;
                  final isSelected = _selected.contains(id);

                  return GestureDetector(
                    onTap: () => _toggle(id),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.primary : Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color:
                              isSelected
                                  ? AppColors.primary
                                  : AppColors.divider,
                          width: isSelected ? 2 : 1,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color:
                                isSelected
                                    ? AppColors.primary.withValues(alpha: 0.25)
                                    : AppColors.cardShadow,
                            blurRadius: isSelected ? 16 : 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Stack(
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    color:
                                        isSelected
                                            ? Colors.white.withValues(
                                              alpha: 0.2,
                                            )
                                            : color.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Icon(
                                    icon,
                                    color: isSelected ? Colors.white : color,
                                    size: 26,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  label,
                                  style: Theme.of(
                                    context,
                                  ).textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color:
                                        isSelected
                                            ? Colors.white
                                            : AppColors.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (isSelected)
                            Positioned(
                              top: 10,
                              right: 10,
                              child: Container(
                                width: 22,
                                height: 22,
                                decoration: const BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.check_rounded,
                                  color: AppColors.primary,
                                  size: 14,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            // ─── Continue Button ─────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
              child: Consumer2<AuthProvider, UserProvider>(
                builder: (context, auth, userProvider, child) {
                  return PrimaryButton(
                    text:
                        _selected.isEmpty
                            ? 'Select at least one condition'
                            : 'Continue',
                    isLoading: _isLoading,
                    onPressed:
                        _selected.isEmpty
                            ? null
                            : () async {
                              final user = auth.firebaseUser;
                              if (user == null) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('User not authenticated'),
                                  ),
                                );
                                return;
                              }

                              final messenger = ScaffoldMessenger.of(context);
                              setState(() => _isLoading = true);
                              try {
                                await userProvider.updateConditions(
                                  user.uid,
                                  _selected.toList(),
                                );

                                if (context.mounted) {
                                  context.go('/home');
                                }
                              } catch (e) {
                                if (mounted) {
                                  messenger.showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'Failed to save conditions: ${e.toString()}',
                                      ),
                                      backgroundColor: Colors.red,
                                    ),
                                  );
                                }
                              } finally {
                                if (mounted) setState(() => _isLoading = false);
                              }
                            },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
