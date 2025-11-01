import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_text_styles.dart';
import '../models/analysis_result.dart';

/// Animated card displaying feedback scores with progress indicators
/// Shows overall score and detailed breakdown with smooth animations
class FeedbackScoreCard extends StatefulWidget {
  final AnalysisResult analysisResult;
  final bool showAnimation;
  final Duration animationDelay;
  final Duration animationDuration;

  const FeedbackScoreCard({
    super.key,
    required this.analysisResult,
    this.showAnimation = true,
    this.animationDelay = const Duration(milliseconds: 500),
    this.animationDuration = const Duration(milliseconds: 1500),
  });

  @override
  State<FeedbackScoreCard> createState() => _FeedbackScoreCardState();
}

class _FeedbackScoreCardState extends State<FeedbackScoreCard>
    with TickerProviderStateMixin {
  late AnimationController _overallController;
  late AnimationController _detailsController;
  late Animation<double> _overallAnimation;
  late Animation<double> _structureAnimation;
  late Animation<double> _clarityAnimation;
  late Animation<double> _fluencyAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    
    _overallController = AnimationController(
      duration: widget.animationDuration,
      vsync: this,
    );
    
    _detailsController = AnimationController(
      duration: widget.animationDuration,
      vsync: this,
    );

    _overallAnimation = Tween<double>(
      begin: 0.0,
      end: widget.analysisResult.overallScore / 100.0,
    ).animate(CurvedAnimation(
      parent: _overallController,
      curve: Curves.easeOutCubic,
    ));

    _structureAnimation = Tween<double>(
      begin: 0.0,
      end: widget.analysisResult.structure.score / 100.0,
    ).animate(CurvedAnimation(
      parent: _detailsController,
      curve: const Interval(0.0, 0.33, curve: Curves.easeOutCubic),
    ));

    _clarityAnimation = Tween<double>(
      begin: 0.0,
      end: widget.analysisResult.clarity.score / 100.0,
    ).animate(CurvedAnimation(
      parent: _detailsController,
      curve: const Interval(0.33, 0.66, curve: Curves.easeOutCubic),
    ));

    _fluencyAnimation = Tween<double>(
      begin: 0.0,
      end: widget.analysisResult.fluency.score / 100.0,
    ).animate(CurvedAnimation(
      parent: _detailsController,
      curve: const Interval(0.66, 1.0, curve: Curves.easeOutCubic),
    ));

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _detailsController,
      curve: Curves.easeIn,
    ));

    if (widget.showAnimation) {
      _startAnimations();
    } else {
      _overallController.value = 1.0;
      _detailsController.value = 1.0;
    }
  }

  void _startAnimations() async {
    await Future.delayed(widget.animationDelay);
    _overallController.forward();
    
    await Future.delayed(const Duration(milliseconds: 800));
    _detailsController.forward();
  }

  @override
  void dispose() {
    _overallController.dispose();
    _detailsController.dispose();
    super.dispose();
  }

  Color _getScoreColor(int score) {
    if (score >= 80) return AppColors.success;
    if (score >= 60) return AppColors.accent;
    if (score >= 40) return AppColors.warning;
    return AppColors.error;
  }

  String _getScoreLabel(int score) {
    if (score >= 90) return 'Excelente';
    if (score >= 80) return 'Muy Bueno';
    if (score >= 70) return 'Bueno';
    if (score >= 60) return 'Regular';
    if (score >= 40) return 'Necesita Mejora';
    return 'Requiere Práctica';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.paddingXl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Icon(
                  Icons.analytics_outlined,
                  color: AppColors.primary,
                  size: AppDimensions.iconLg,
                ),
                const SizedBox(width: AppDimensions.spacingSm),
                Text(
                  'Análisis de Resultados',
                  style: AppTextStyles.titleLarge.copyWith(
                    color: colorScheme.onSurface,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppDimensions.spacingXl),

            // Overall Score Circle
            Center(
              child: SizedBox(
                width: 120,
                height: 120,
                child: AnimatedBuilder(
                  animation: _overallAnimation,
                  builder: (context, child) {
                    final score = (_overallAnimation.value * 100).round();
                    final scoreColor = _getScoreColor(score);
                    
                    return Stack(
                      children: [
                        // Background circle
                        SizedBox(
                          width: 120,
                          height: 120,
                          child: CircularProgressIndicator(
                            value: 1.0,
                            strokeWidth: 8,
                            backgroundColor: colorScheme.outline.withOpacity(0.2),
                            valueColor: AlwaysStoppedAnimation<Color>(
                              colorScheme.outline.withOpacity(0.1),
                            ),
                          ),
                        ),
                        // Progress circle
                        SizedBox(
                          width: 120,
                          height: 120,
                          child: CircularProgressIndicator(
                            value: _overallAnimation.value,
                            strokeWidth: 8,
                            backgroundColor: Colors.transparent,
                            valueColor: AlwaysStoppedAnimation<Color>(scoreColor),
                          ),
                        ),
                        // Score text
                        Positioned.fill(
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  '$score',
                                  style: AppTextStyles.displayMedium.copyWith(
                                    color: scoreColor,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  _getScoreLabel(score),
                                  style: AppTextStyles.labelSmall.copyWith(
                                    color: colorScheme.onSurface.withOpacity(0.7),
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: AppDimensions.spacing3xl),

            // Detailed Scores
            FadeTransition(
              opacity: _fadeAnimation,
              child: Column(
                children: [
                  _buildDetailScore(
                    'Estructura',
                    Icons.account_tree_outlined,
                    widget.analysisResult.structure,
                    _structureAnimation,
                  ),
                  const SizedBox(height: AppDimensions.spacingLg),
                  _buildDetailScore(
                    'Claridad',
                    Icons.visibility_outlined,
                    widget.analysisResult.clarity,
                    _clarityAnimation,
                  ),
                  const SizedBox(height: AppDimensions.spacingLg),
                  _buildDetailScore(
                    'Fluidez',
                    Icons.waves_outlined,
                    widget.analysisResult.fluency,
                    _fluencyAnimation,
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppDimensions.spacing2xl),

            // Additional Metrics
            FadeTransition(
              opacity: _fadeAnimation,
              child: Container(
                padding: const EdgeInsets.all(AppDimensions.paddingLg),
                decoration: BoxDecoration(
                  color: colorScheme.surface,
                  borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
                  border: Border.all(
                    color: colorScheme.outline.withOpacity(0.2),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Métricas Adicionales',
                      style: AppTextStyles.titleSmall.copyWith(
                        color: colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: AppDimensions.spacingSm),
                    Row(
                      children: [
                        Expanded(
                          child: _buildMetricItem(
                            'Muletillas',
                            '${widget.analysisResult.fillerWords.count}',
                            Icons.record_voice_over_outlined,
                          ),
                        ),
                        Expanded(
                          child: _buildMetricItem(
                            'Pausas Largas',
                            '${widget.analysisResult.pauses.longPausesCount}',
                            Icons.pause_circle_outline,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailScore(
    String label,
    IconData icon,
    ScoreDetail scoreDetail,
    Animation<double> animation,
  ) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final theme = Theme.of(context);
        final score = (animation.value * 100).round();
        final scoreColor = _getScoreColor(score);

        return Row(
          children: [
            Icon(
              icon,
              color: scoreColor,
              size: AppDimensions.iconMd,
            ),
            const SizedBox(width: AppDimensions.spacingSm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        label,
                        style: AppTextStyles.titleSmall.copyWith(
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                      Text(
                        '$score/100',
                        style: AppTextStyles.titleSmall.copyWith(
                          color: scoreColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppDimensions.spacingXs),
                  LinearProgressIndicator(
                    value: animation.value,
                    backgroundColor: theme.colorScheme.outline.withOpacity(0.2),
                    valueColor: AlwaysStoppedAnimation<Color>(scoreColor),
                    minHeight: 6,
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildMetricItem(String label, String value, IconData icon) {
    final theme = Theme.of(context);
    
    return Row(
      children: [
        Icon(
          icon,
          size: AppDimensions.iconSm,
          color: theme.colorScheme.onSurface.withOpacity(0.6),
        ),
        const SizedBox(width: AppDimensions.spacingXs),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: AppTextStyles.titleSmall.copyWith(
                color: theme.colorScheme.onSurface,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              label,
              style: AppTextStyles.labelSmall.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.6),
              ),
            ),
          ],
        ),
      ],
    );
  }
}