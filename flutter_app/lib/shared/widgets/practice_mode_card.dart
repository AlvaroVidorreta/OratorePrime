import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_text_styles.dart';
import '../models/enums.dart';

/// Interactive card widget for practice mode selection
/// Displays mode information with visual feedback and tap handling
class PracticeModeCard extends StatefulWidget {
  final PracticeMode mode;
  final bool isSelected;
  final VoidCallback? onTap;
  final bool isEnabled;

  const PracticeModeCard({
    super.key,
    required this.mode,
    this.isSelected = false,
    this.onTap,
    this.isEnabled = true,
  });

  @override
  State<PracticeModeCard> createState() => _PracticeModeCardState();
}

class _PracticeModeCardState extends State<PracticeModeCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.95,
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
    if (!widget.isEnabled) return;
    setState(() {
      _isPressed = true;
    });
    _animationController.forward();
  }

  void _handleTapUp(TapUpDetails details) {
    if (!widget.isEnabled) return;
    setState(() {
      _isPressed = false;
    });
    _animationController.reverse();
  }

  void _handleTapCancel() {
    if (!widget.isEnabled) return;
    setState(() {
      _isPressed = false;
    });
    _animationController.reverse();
  }

  IconData _getModeIcon() {
    switch (widget.mode) {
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

  Color _getAccentColor() {
    switch (widget.mode) {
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final accentColor = _getAccentColor();
    
    return AnimatedBuilder(
      animation: _scaleAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: GestureDetector(
            onTapDown: _handleTapDown,
            onTapUp: _handleTapUp,
            onTapCancel: _handleTapCancel,
            onTap: widget.isEnabled ? widget.onTap : null,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeInOut,
              decoration: BoxDecoration(
                color: widget.isSelected
                    ? accentColor.withOpacity(0.1)
                    : colorScheme.surface,
                borderRadius: BorderRadius.circular(AppDimensions.radiusXl),
                border: Border.all(
                  color: widget.isSelected
                      ? accentColor
                      : colorScheme.outline.withOpacity(0.2),
                  width: widget.isSelected ? 2 : 1,
                ),
                boxShadow: [
                  if (widget.isSelected || _isPressed)
                    BoxShadow(
                      color: accentColor.withOpacity(0.2),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                ],
              ),
              child: Opacity(
                opacity: widget.isEnabled ? 1.0 : 0.6,
                child: Padding(
                  padding: const EdgeInsets.all(AppDimensions.paddingLg),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(AppDimensions.paddingSm),
                            decoration: BoxDecoration(
                              color: accentColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
                            ),
                            child: Icon(
                              _getModeIcon(),
                              color: accentColor,
                              size: AppDimensions.iconLg,
                            ),
                          ),
                          const Spacer(),
                          if (widget.isSelected)
                            Container(
                              padding: const EdgeInsets.all(AppDimensions.paddingXs),
                              decoration: BoxDecoration(
                                color: accentColor,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.check,
                                color: Colors.white,
                                size: AppDimensions.iconSm,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: AppDimensions.spacingMd),
                      Text(
                        widget.mode.title,
                        style: AppTextStyles.titleLarge.copyWith(
                          color: widget.isSelected
                              ? accentColor
                              : colorScheme.onSurface,
                          fontWeight: widget.isSelected
                              ? FontWeight.w600
                              : FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: AppDimensions.spacingXs),
                      Text(
                        widget.mode.description,
                        style: AppTextStyles.bodySmall.copyWith(
                          color: colorScheme.onSurface.withOpacity(0.7),
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (widget.mode.requiresTopic) ...[
                        const SizedBox(height: AppDimensions.spacingSm),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppDimensions.paddingSm,
                            vertical: AppDimensions.paddingXs,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.accent.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                          ),
                          child: Text(
                            'Requiere tema',
                            style: AppTextStyles.labelSmall.copyWith(
                              color: AppColors.accent,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}