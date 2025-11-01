import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../models/practice_session.dart';
import '../models/enums.dart';

/// Compact tile widget for displaying practice session information in lists
/// Shows session summary with mode, score, date, and interactive elements
class SessionHistoryTile extends StatefulWidget {
  final PracticeSession session;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;
  final bool showDeleteButton;
  final bool isSelected;

  const SessionHistoryTile({
    super.key,
    required this.session,
    this.onTap,
    this.onDelete,
    this.showDeleteButton = false,
    this.isSelected = false,
  });

  @override
  State<SessionHistoryTile> createState() => _SessionHistoryTileState();
}

class _SessionHistoryTileState extends State<SessionHistoryTile>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 100),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.98,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _handleTapDown(TapDownDetails details) {
    setState(() {
      _isPressed = true;
    });
    _animationController.forward();
  }

  void _handleTapUp(TapUpDetails details) {
    setState(() {
      _isPressed = false;
    });
    _animationController.reverse();
  }

  void _handleTapCancel() {
    setState(() {
      _isPressed = false;
    });
    _animationController.reverse();
  }

  IconData _getModeIcon() {
    switch (widget.session.mode) {
      case PracticeMode.free:
        return Icons.chat_bubble_outline;
      case PracticeMode.random:
        return Icons.shuffle;
      case PracticeMode.bullet:
        return Icons.quiz_outlined;
      case PracticeMode.debate:
        return Icons.balance;
      case PracticeMode.explanation:
        return Icons.school_outlined;
    }
  }

  Color _getModeColor() {
    switch (widget.session.mode) {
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

  Color _getScoreColor(int? score) {
    if (score == null) return AppColors.neutral400;
    if (score >= 80) return AppColors.success;
    if (score >= 60) return AppColors.accent;
    if (score >= 40) return AppColors.warning;
    return AppColors.error;
  }

  String _getDifficultyLabel() {
    switch (widget.session.difficulty) {
      case DifficultyLevel.relaxed:
        return 'Relajado';
      case DifficultyLevel.moderate:
        return 'Moderado';
      case DifficultyLevel.demanding:
        return 'Exigente';
    }
  }

  Color _getDifficultyColor() {
    switch (widget.session.difficulty) {
      case DifficultyLevel.relaxed:
        return AppColors.success;
      case DifficultyLevel.moderate:
        return AppColors.accent;
      case DifficultyLevel.demanding:
        return AppColors.error;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final modeColor = _getModeColor();
    final overallScore = widget.session.feedback?.overallScore;
    final scoreColor = _getScoreColor(overallScore);
    final isCompleted = widget.session.isCompleted;

    return AnimatedBuilder(
      animation: _scaleAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: GestureDetector(
            onTapDown: _handleTapDown,
            onTapUp: _handleTapUp,
            onTapCancel: _handleTapCancel,
            onTap: widget.onTap,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.symmetric(
                horizontal: AppDimensions.marginLg,
                vertical: AppDimensions.marginSm,
              ),
              decoration: BoxDecoration(
                color: widget.isSelected
                    ? modeColor.withOpacity(0.1)
                    : colorScheme.surface,
                borderRadius: BorderRadius.circular(AppDimensions.radiusXl),
                border: Border.all(
                  color: widget.isSelected
                      ? modeColor
                      : colorScheme.outline.withOpacity(0.2),
                  width: widget.isSelected ? 2 : 1,
                ),
                boxShadow: [
                  if (widget.isSelected || _isPressed)
                    BoxShadow(
                      color: modeColor.withOpacity(0.1),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(AppDimensions.paddingLg),
                child: Row(
                  children: [
                    // Mode Icon
                    Container(
                      padding: const EdgeInsets.all(AppDimensions.paddingSm),
                      decoration: BoxDecoration(
                        color: modeColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
                      ),
                      child: Icon(
                        _getModeIcon(),
                        color: modeColor,
                        size: AppDimensions.iconLg,
                      ),
                    ),
                    const SizedBox(width: AppDimensions.spacingMd),

                    // Session Info
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Title and Status
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  widget.session.mode.title,
                                  style: AppTextStyles.titleMedium.copyWith(
                                    color: colorScheme.onSurface,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              if (!isCompleted)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppDimensions.paddingSm,
                                    vertical: AppDimensions.paddingXs,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.warning.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                                  ),
                                  child: Text(
                                    'Incompleto',
                                    style: AppTextStyles.labelSmall.copyWith(
                                      color: AppColors.warning,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: AppDimensions.spacingXs),

                          // Topic (if available)
                          if (widget.session.topic != null) ...[
                            Text(
                              widget.session.topic!,
                              style: AppTextStyles.bodySmall.copyWith(
                                color: colorScheme.onSurface.withOpacity(0.7),
                                fontStyle: FontStyle.italic,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: AppDimensions.spacingXs),
                          ],

                          // Session Details
                          Row(
                            children: [
                              // Duration
                              Icon(
                                Icons.timer_outlined,
                                size: AppDimensions.iconSm,
                                color: colorScheme.onSurface.withOpacity(0.6),
                              ),
                              const SizedBox(width: AppDimensions.spacingXs),
                              Text(
                                widget.session.formattedDuration,
                                style: AppTextStyles.labelSmall.copyWith(
                                  color: colorScheme.onSurface.withOpacity(0.6),
                                ),
                              ),
                              const SizedBox(width: AppDimensions.spacingMd),

                              // Difficulty
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppDimensions.paddingXs,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: _getDifficultyColor().withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(AppDimensions.radiusXs),
                                ),
                                child: Text(
                                  _getDifficultyLabel(),
                                  style: AppTextStyles.labelSmall.copyWith(
                                    color: _getDifficultyColor(),
                                    fontSize: 10,
                                  ),
                                ),
                              ),
                              const Spacer(),

                              // Date
                              Text(
                                Formatters.formatRelativeDate(widget.session.createdAt),
                                style: AppTextStyles.labelSmall.copyWith(
                                  color: colorScheme.onSurface.withOpacity(0.6),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    // Score and Actions
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        // Score
                        if (isCompleted && overallScore != null) ...[
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppDimensions.paddingSm,
                              vertical: AppDimensions.paddingXs,
                            ),
                            decoration: BoxDecoration(
                              color: scoreColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                            ),
                            child: Text(
                              '$overallScore',
                              style: AppTextStyles.titleSmall.copyWith(
                                color: scoreColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ] else ...[
                          Icon(
                            Icons.pending_outlined,
                            color: colorScheme.onSurface.withOpacity(0.4),
                            size: AppDimensions.iconMd,
                          ),
                        ],
                        
                        if (widget.showDeleteButton) ...[
                          const SizedBox(height: AppDimensions.spacingSm),
                          GestureDetector(
                            onTap: widget.onDelete,
                            child: Container(
                              padding: const EdgeInsets.all(AppDimensions.paddingXs),
                              decoration: BoxDecoration(
                                color: AppColors.error.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                              ),
                              child: Icon(
                                Icons.delete_outline,
                                color: AppColors.error,
                                size: AppDimensions.iconSm,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}