import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/models/enums.dart';
import '../providers/progress_providers.dart';
import '../widgets/progress_chart.dart';
import '../widgets/progress_stats_card.dart';

class ProgressScreen extends ConsumerStatefulWidget {
  const ProgressScreen({super.key});

  @override
  ConsumerState<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends ConsumerState<ProgressScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final progressSummary = ref.watch(progressSummaryProvider);
    final selectedPeriod = ref.watch(selectedTimePeriodProvider);

    return Scaffold(
      backgroundColor: colorScheme.background,
      appBar: AppBar(
        title: Text(
          'Mi Progreso',
          style: AppTextStyles.titleLarge.copyWith(
            color: colorScheme.onBackground,
          ),
        ),
        backgroundColor: colorScheme.background,
        elevation: 0,
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: Icon(
            Icons.arrow_back_ios,
            color: colorScheme.onBackground,
          ),
        ),
        actions: [
          PopupMenuButton<TimePeriod>(
            icon: Icon(
              Icons.date_range_outlined,
              color: colorScheme.onBackground,
            ),
            itemBuilder: (context) => TimePeriod.values.map((period) {
              return PopupMenuItem(
                value: period,
                child: Row(
                  children: [
                    Icon(
                      _getPeriodIcon(period),
                      size: AppDimensions.iconSm,
                    ),
                    const SizedBox(width: AppDimensions.spacingSm),
                    Text(_getPeriodLabel(period)),
                  ],
                ),
              );
            }).toList(),
            onSelected: (period) {
              ref.read(selectedTimePeriodProvider.notifier).state = period;
            },
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.primary,
          unselectedLabelColor: colorScheme.onBackground.withOpacity(0.6),
          indicatorColor: AppColors.primary,
          indicatorWeight: 3,
          labelStyle: AppTextStyles.labelLarge.copyWith(
            fontWeight: FontWeight.w600,
          ),
          unselectedLabelStyle: AppTextStyles.labelLarge,
          tabs: const [
            Tab(text: 'Resumen'),
            Tab(text: 'Tendencias'),
            Tab(text: 'Detalles'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildOverviewTab(progressSummary),
          _buildTrendsTab(),
          _buildDetailsTab(),
        ],
      ),
    );
  }

  Widget _buildOverviewTab(AsyncValue<ProgressSummary> progressSummary) {
    return progressSummary.when(
      data: (summary) => RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(progressSummaryProvider);
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppDimensions.paddingXl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Overall Progress Card
              _buildOverallProgressCard(summary),
              const SizedBox(height: AppDimensions.spacing2xl),

              // Quick Stats Grid
              Text(
                'Estadísticas Rápidas',
                style: AppTextStyles.titleMedium.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: AppDimensions.spacingMd),
              _buildQuickStatsGrid(summary),
              const SizedBox(height: AppDimensions.spacing2xl),

              // Recent Achievements
              Text(
                'Logros Recientes',
                style: AppTextStyles.titleMedium.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: AppDimensions.spacingMd),
              _buildAchievementsSection(summary),
              const SizedBox(height: AppDimensions.spacing2xl),

              // Practice Modes Breakdown
              Text(
                'Distribución por Modo',
                style: AppTextStyles.titleMedium.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: AppDimensions.spacingMd),
              _buildModeBreakdown(summary),
            ],
          ),
        ),
      ),
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => _buildErrorView(error),
    );
  }

  Widget _buildTrendsTab() {
    final trendsData = ref.watch(progressTrendsProvider);

    return trendsData.when(
      data: (trends) => SingleChildScrollView(
        padding: const EdgeInsets.all(AppDimensions.paddingXl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Score Trend Chart
            Text(
              'Evolución de Puntuación',
              style: AppTextStyles.titleMedium.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppDimensions.spacingMd),
            ProgressChart(
              data: trends.scoreHistory,
              title: 'Puntuación Promedio',
              color: AppColors.primary,
            ),
            const SizedBox(height: AppDimensions.spacing2xl),

            // Session Frequency Chart
            Text(
              'Frecuencia de Práctica',
              style: AppTextStyles.titleMedium.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppDimensions.spacingMd),
            ProgressChart(
              data: trends.sessionFrequency,
              title: 'Sesiones por Período',
              color: AppColors.accent,
            ),
            const SizedBox(height: AppDimensions.spacing2xl),

            // Improvement Areas
            Text(
              'Áreas de Mejora',
              style: AppTextStyles.titleMedium.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppDimensions.spacingMd),
            _buildImprovementAreas(trends),
          ],
        ),
      ),
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => _buildErrorView(error),
    );
  }

  Widget _buildDetailsTab() {
    final detailsData = ref.watch(progressDetailsProvider);

    return detailsData.when(
      data: (details) => SingleChildScrollView(
        padding: const EdgeInsets.all(AppDimensions.paddingXl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Performance by Difficulty
            Text(
              'Rendimiento por Dificultad',
              style: AppTextStyles.titleMedium.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppDimensions.spacingMd),
            ...DifficultyLevel.values.map((difficulty) {
              final stats = details.difficultyStats[difficulty];
              if (stats == null) return const SizedBox.shrink();
              
              return Padding(
                padding: const EdgeInsets.only(bottom: AppDimensions.spacingSm),
                child: ProgressStatsCard(
                  title: difficulty.label,
                  value: stats.averageScore.toStringAsFixed(1),
                  subtitle: '${stats.sessionCount} sesiones',
                  color: _getDifficultyColor(difficulty),
                  progress: stats.averageScore / 100,
                ),
              );
            }),
            const SizedBox(height: AppDimensions.spacing2xl),

            // Performance by Mode
            Text(
              'Rendimiento por Modo',
              style: AppTextStyles.titleMedium.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppDimensions.spacingMd),
            ...PracticeMode.values.map((mode) {
              final stats = details.modeStats[mode];
              if (stats == null) return const SizedBox.shrink();
              
              return Padding(
                padding: const EdgeInsets.only(bottom: AppDimensions.spacingSm),
                child: ProgressStatsCard(
                  title: mode.title,
                  value: stats.averageScore.toStringAsFixed(1),
                  subtitle: '${stats.sessionCount} sesiones',
                  color: _getModeColor(mode),
                  progress: stats.averageScore / 100,
                ),
              );
            }),
            const SizedBox(height: AppDimensions.spacing2xl),

            // Time Analysis
            Text(
              'Análisis Temporal',
              style: AppTextStyles.titleMedium.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppDimensions.spacingMd),
            _buildTimeAnalysis(details),
          ],
        ),
      ),
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => _buildErrorView(error),
    );
  }

  Widget _buildOverallProgressCard(ProgressSummary summary) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(AppDimensions.paddingXl),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primary, AppColors.primary.withOpacity(0.8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppDimensions.radiusXl),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.trending_up,
                color: Colors.white,
                size: AppDimensions.iconLg,
              ),
              const SizedBox(width: AppDimensions.spacingMd),
              Text(
                'Progreso General',
                style: AppTextStyles.titleLarge.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.spacingXl),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${summary.averageScore.toStringAsFixed(1)}',
                      style: AppTextStyles.displayLarge.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Puntuación Promedio',
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: Colors.white.withOpacity(0.9),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${summary.totalSessions}',
                      style: AppTextStyles.displayMedium.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Sesiones Totales',
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: Colors.white.withOpacity(0.9),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.spacingLg),
          LinearProgressIndicator(
            value: summary.averageScore / 100,
            backgroundColor: Colors.white.withOpacity(0.3),
            valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
            minHeight: 6,
          ),
        ],
      ),
    );
  }

  Widget _buildQuickStatsGrid(ProgressSummary summary) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      childAspectRatio: 1.5,
      crossAxisSpacing: AppDimensions.spacingMd,
      mainAxisSpacing: AppDimensions.spacingMd,
      children: [
        ProgressStatsCard(
          title: 'Esta Semana',
          value: '${summary.thisWeekSessions}',
          subtitle: 'sesiones',
          color: AppColors.success,
          icon: Icons.calendar_today,
        ),
        ProgressStatsCard(
          title: 'Racha Actual',
          value: '${summary.currentStreak}',
          subtitle: 'días',
          color: AppColors.accent,
          icon: Icons.local_fire_department,
        ),
        ProgressStatsCard(
          title: 'Mejor Puntuación',
          value: '${summary.bestScore}',
          subtitle: 'puntos',
          color: AppColors.warning,
          icon: Icons.star,
        ),
        ProgressStatsCard(
          title: 'Tiempo Total',
          value: Formatters.formatDuration(summary.totalMinutes),
          subtitle: 'practicando',
          color: AppColors.info,
          icon: Icons.timer,
        ),
      ],
    );
  }

  Widget _buildAchievementsSection(ProgressSummary summary) {
    final achievements = [
      if (summary.totalSessions >= 10) 
        _buildAchievementBadge('Practicante', Icons.mic, AppColors.primary),
      if (summary.averageScore >= 80) 
        _buildAchievementBadge('Orador Experto', Icons.star, AppColors.warning),
      if (summary.currentStreak >= 7) 
        _buildAchievementBadge('Constante', Icons.local_fire_department, AppColors.accent),
      if (summary.thisWeekSessions >= 5) 
        _buildAchievementBadge('Dedicado', Icons.calendar_today, AppColors.success),
    ];

    if (achievements.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(AppDimensions.paddingLg),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
        ),
        child: Row(
          children: [
            Icon(
              Icons.emoji_events_outlined,
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
            ),
            const SizedBox(width: AppDimensions.spacingMd),
            Text(
              'Sigue practicando para desbloquear logros',
              style: AppTextStyles.bodyMedium.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
              ),
            ),
          ],
        ),
      );
    }

    return Wrap(
      spacing: AppDimensions.spacingMd,
      runSpacing: AppDimensions.spacingMd,
      children: achievements,
    );
  }

  Widget _buildAchievementBadge(String title, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.paddingMd,
        vertical: AppDimensions.paddingSm,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: AppDimensions.iconSm),
          const SizedBox(width: AppDimensions.spacingXs),
          Text(
            title,
            style: AppTextStyles.labelMedium.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModeBreakdown(ProgressSummary summary) {
    return Column(
      children: PracticeMode.values.map((mode) {
        final count = summary.sessionsByMode[mode] ?? 0;
        final percentage = summary.totalSessions > 0 
            ? (count / summary.totalSessions) * 100 
            : 0.0;

        return Padding(
          padding: const EdgeInsets.only(bottom: AppDimensions.spacingSm),
          child: Row(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: _getModeColor(mode),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: AppDimensions.spacingMd),
              Expanded(
                child: Text(
                  mode.title,
                  style: AppTextStyles.bodyMedium,
                ),
              ),
              Text(
                '$count (${percentage.toStringAsFixed(1)}%)',
                style: AppTextStyles.bodySmall.copyWith(
                  color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildImprovementAreas(ProgressTrends trends) {
    return Column(
      children: trends.improvementAreas.map((area) {
        return Container(
          margin: const EdgeInsets.only(bottom: AppDimensions.spacingSm),
          padding: const EdgeInsets.all(AppDimensions.paddingMd),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
          ),
          child: Row(
            children: [
              Icon(
                Icons.lightbulb_outline,
                color: AppColors.accent,
                size: AppDimensions.iconMd,
              ),
              const SizedBox(width: AppDimensions.spacingMd),
              Expanded(
                child: Text(
                  area,
                  style: AppTextStyles.bodyMedium,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildTimeAnalysis(ProgressDetails details) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.paddingLg),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Mejor día de la semana:', style: AppTextStyles.bodyMedium),
              Text(details.bestDayOfWeek, style: AppTextStyles.titleSmall),
            ],
          ),
          const SizedBox(height: AppDimensions.spacingSm),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Mejor hora del día:', style: AppTextStyles.bodyMedium),
              Text(details.bestTimeOfDay, style: AppTextStyles.titleSmall),
            ],
          ),
          const SizedBox(height: AppDimensions.spacingSm),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Duración promedio:', style: AppTextStyles.bodyMedium),
              Text(
                Formatters.formatDuration(details.averageSessionDuration),
                style: AppTextStyles.titleSmall,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildErrorView(Object error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.paddingXl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: AppColors.error,
            ),
            const SizedBox(height: AppDimensions.spacingLg),
            Text(
              'Error al cargar progreso',
              style: AppTextStyles.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppDimensions.spacingMd),
            Text(
              'No pudimos cargar tu información de progreso. Por favor, inténtalo de nuevo.',
              style: AppTextStyles.bodyMedium.copyWith(
                color: Theme.of(context).colorScheme.onBackground.withOpacity(0.7),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppDimensions.spacing2xl),
            ElevatedButton(
              onPressed: () {
                ref.invalidate(progressSummaryProvider);
                ref.invalidate(progressTrendsProvider);
                ref.invalidate(progressDetailsProvider);
              },
              child: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getPeriodIcon(TimePeriod period) {
    switch (period) {
      case TimePeriod.week:
        return Icons.view_week;
      case TimePeriod.month:
        return Icons.calendar_view_month;
      case TimePeriod.quarter:
        return Icons.calendar_view_day;
      case TimePeriod.year:
        return Icons.calendar_today;
    }
  }

  String _getPeriodLabel(TimePeriod period) {
    switch (period) {
      case TimePeriod.week:
        return 'Esta semana';
      case TimePeriod.month:
        return 'Este mes';
      case TimePeriod.quarter:
        return 'Este trimestre';
      case TimePeriod.year:
        return 'Este año';
    }
  }

  Color _getDifficultyColor(DifficultyLevel difficulty) {
    switch (difficulty) {
      case DifficultyLevel.relaxed:
        return AppColors.success;
      case DifficultyLevel.moderate:
        return AppColors.accent;
      case DifficultyLevel.demanding:
        return AppColors.error;
    }
  }

  Color _getModeColor(PracticeMode mode) {
    switch (mode) {
      case PracticeMode.free:
        return AppColors.primary;
      case PracticeMode.random:
        return AppColors.secondary;
      case PracticeMode.bullet:
        return AppColors.accent;
      case PracticeMode.debate:
        return AppColors.error;
      case PracticeMode.explanation:
        return AppColors.info;
    }
  }
}