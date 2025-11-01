import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/models/enums.dart';
import '../../../../shared/widgets/practice_mode_card.dart';
import '../providers/home_providers.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final recentSessions = ref.watch(recentSessionsProvider);
    final selectedMode = ref.watch(selectedPracticeModeProvider);

    return Scaffold(
      backgroundColor: colorScheme.background,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // App Bar
            SliverAppBar(
              expandedHeight: 120,
              floating: false,
              pinned: true,
              backgroundColor: colorScheme.background,
              elevation: 0,
              flexibleSpace: FlexibleSpaceBar(
                title: Text(
                  'Oratore',
                  style: AppTextStyles.displaySmall.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                centerTitle: false,
                titlePadding: const EdgeInsets.only(
                  left: AppDimensions.paddingXl,
                  bottom: AppDimensions.paddingMd,
                ),
              ),
              actions: [
                IconButton(
                  onPressed: () => context.go('/settings'),
                  icon: Icon(
                    Icons.settings_outlined,
                    color: colorScheme.onBackground,
                  ),
                ),
                const SizedBox(width: AppDimensions.spacingSm),
              ],
            ),

            // Welcome Section
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.paddingXl,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '¡Bienvenido de vuelta!',
                      style: AppTextStyles.headlineMedium.copyWith(
                        color: colorScheme.onBackground,
                      ),
                    ),
                    const SizedBox(height: AppDimensions.spacingSm),
                    Text(
                      'Elige un modo de práctica para mejorar tus habilidades de oratoria',
                      style: AppTextStyles.bodyLarge.copyWith(
                        color: colorScheme.onBackground.withOpacity(0.7),
                      ),
                    ),
                    const SizedBox(height: AppDimensions.spacing2xl),
                  ],
                ),
              ),
            ),

            // Practice Modes Grid
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.paddingXl,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Modos de Práctica',
                      style: AppTextStyles.titleLarge.copyWith(
                        color: colorScheme.onBackground,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: AppDimensions.spacingLg),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        childAspectRatio: 0.85,
                        crossAxisSpacing: AppDimensions.spacingMd,
                        mainAxisSpacing: AppDimensions.spacingMd,
                      ),
                      itemCount: PracticeMode.values.length,
                      itemBuilder: (context, index) {
                        final mode = PracticeMode.values[index];
                        return PracticeModeCard(
                          mode: mode,
                          isSelected: selectedMode == mode,
                          onTap: () {
                            ref.read(selectedPracticeModeProvider.notifier).state = mode;
                            context.go('/practice-setup');
                          },
                        );
                      },
                    ),
                    const SizedBox(height: AppDimensions.spacing3xl),
                  ],
                ),
              ),
            ),

            // Recent Sessions Section
            recentSessions.when(
              data: (sessions) {
                if (sessions.isEmpty) {
                  return const SliverToBoxAdapter(child: SizedBox.shrink());
                }

                return SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimensions.paddingXl,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Sesiones Recientes',
                              style: AppTextStyles.titleLarge.copyWith(
                                color: colorScheme.onBackground,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            TextButton(
                              onPressed: () => context.go('/history'),
                              child: Text(
                                'Ver todas',
                                style: AppTextStyles.labelLarge.copyWith(
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppDimensions.spacingMd),
                        ...sessions.take(3).map((session) => Container(
                          margin: const EdgeInsets.only(bottom: AppDimensions.spacingSm),
                          decoration: BoxDecoration(
                            color: colorScheme.surface,
                            borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
                            border: Border.all(
                              color: colorScheme.outline.withOpacity(0.2),
                            ),
                          ),
                          child: ListTile(
                            contentPadding: const EdgeInsets.all(AppDimensions.paddingMd),
                            leading: Container(
                              padding: const EdgeInsets.all(AppDimensions.paddingSm),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                              ),
                              child: Icon(
                                Icons.mic_outlined,
                                color: AppColors.primary,
                                size: AppDimensions.iconMd,
                              ),
                            ),
                            title: Text(
                              session.mode.title,
                              style: AppTextStyles.titleSmall.copyWith(
                                color: colorScheme.onSurface,
                              ),
                            ),
                            subtitle: Text(
                              session.topic ?? 'Sin tema específico',
                              style: AppTextStyles.bodySmall.copyWith(
                                color: colorScheme.onSurface.withOpacity(0.6),
                              ),
                            ),
                            trailing: session.feedback != null
                                ? Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: AppDimensions.paddingSm,
                                      vertical: AppDimensions.paddingXs,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.success.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                                    ),
                                    child: Text(
                                      '${session.feedback!.overallScore}',
                                      style: AppTextStyles.labelSmall.copyWith(
                                        color: AppColors.success,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  )
                                : Icon(
                                    Icons.pending_outlined,
                                    color: colorScheme.onSurface.withOpacity(0.4),
                                  ),
                            onTap: () => context.go('/results/${session.id}'),
                          ),
                        )),
                        const SizedBox(height: AppDimensions.spacing2xl),
                      ],
                    ),
                  ),
                );
              },
              loading: () => const SliverToBoxAdapter(
                child: Center(
                  child: Padding(
                    padding: EdgeInsets.all(AppDimensions.paddingXl),
                    child: CircularProgressIndicator(),
                  ),
                ),
              ),
              error: (error, stack) => const SliverToBoxAdapter(
                child: SizedBox.shrink(),
              ),
            ),

            // Quick Actions Section
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(AppDimensions.paddingXl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Acciones Rápidas',
                      style: AppTextStyles.titleLarge.copyWith(
                        color: colorScheme.onBackground,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: AppDimensions.spacingLg),
                    Row(
                      children: [
                        Expanded(
                          child: _QuickActionCard(
                            icon: Icons.history_outlined,
                            title: 'Historial',
                            subtitle: 'Ver sesiones pasadas',
                            onTap: () => context.go('/history'),
                          ),
                        ),
                        const SizedBox(width: AppDimensions.spacingMd),
                        Expanded(
                          child: _QuickActionCard(
                            icon: Icons.trending_up_outlined,
                            title: 'Progreso',
                            subtitle: 'Ver tu evolución',
                            onTap: () => context.go('/progress'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppDimensions.spacing3xl),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _QuickActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppDimensions.paddingLg),
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: BorderRadius.circular(AppDimensions.radiusXl),
          border: Border.all(
            color: colorScheme.outline.withOpacity(0.2),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(AppDimensions.paddingSm),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
              ),
              child: Icon(
                icon,
                color: AppColors.primary,
                size: AppDimensions.iconMd,
              ),
            ),
            const SizedBox(height: AppDimensions.spacingMd),
            Text(
              title,
              style: AppTextStyles.titleSmall.copyWith(
                color: colorScheme.onSurface,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppDimensions.spacingXs),
            Text(
              subtitle,
              style: AppTextStyles.bodySmall.copyWith(
                color: colorScheme.onSurface.withOpacity(0.6),
              ),
            ),
          ],
        ),
      ),
    );
  }
}