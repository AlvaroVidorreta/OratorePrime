import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/models/enums.dart';
import '../../../../shared/widgets/practice_mode_card.dart';
import '../../../home/presentation/providers/home_providers.dart';
import '../providers/practice_setup_providers.dart';

class PracticeSetupScreen extends ConsumerWidget {
  const PracticeSetupScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final selectedMode = ref.watch(selectedPracticeModeProvider);
    final selectedDuration = ref.watch(selectedDurationProvider);
    final selectedDifficulty = ref.watch(selectedDifficultyProvider);
    final topicController = ref.watch(topicControllerProvider);
    final isFormValid = ref.watch(isFormValidProvider);

    return Scaffold(
      backgroundColor: colorScheme.background,
      appBar: AppBar(
        title: Text(
          'Configurar Práctica',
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
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppDimensions.paddingXl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Mode Selection
                    Text(
                      'Modo de Práctica',
                      style: AppTextStyles.titleMedium.copyWith(
                        color: colorScheme.onBackground,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: AppDimensions.spacingMd),
                    if (selectedMode != null) ...[
                      PracticeModeCard(
                        mode: selectedMode,
                        isSelected: true,
                        onTap: () {
                          // Show mode selection dialog
                          _showModeSelectionDialog(context, ref);
                        },
                      ),
                    ] else ...[
                      GestureDetector(
                        onTap: () => _showModeSelectionDialog(context, ref),
                        child: Container(
                          padding: const EdgeInsets.all(AppDimensions.paddingXl),
                          decoration: BoxDecoration(
                            color: colorScheme.surface,
                            borderRadius: BorderRadius.circular(AppDimensions.radiusXl),
                            border: Border.all(
                              color: colorScheme.outline.withOpacity(0.3),
                              style: BorderStyle.solid,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.add_circle_outline,
                                color: AppColors.primary,
                                size: AppDimensions.iconLg,
                              ),
                              const SizedBox(width: AppDimensions.spacingMd),
                              Text(
                                'Seleccionar modo de práctica',
                                style: AppTextStyles.bodyLarge.copyWith(
                                  color: AppColors.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: AppDimensions.spacing2xl),

                    // Topic Input (if required)
                    if (selectedMode?.requiresTopic == true) ...[
                      Text(
                        'Tema de Práctica',
                        style: AppTextStyles.titleMedium.copyWith(
                          color: colorScheme.onBackground,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: AppDimensions.spacingMd),
                      TextField(
                        controller: topicController,
                        decoration: InputDecoration(
                          hintText: 'Ingresa el tema sobre el que quieres hablar',
                          hintStyle: AppTextStyles.bodyMedium.copyWith(
                            color: colorScheme.onSurface.withOpacity(0.6),
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
                            borderSide: BorderSide(
                              color: colorScheme.outline.withOpacity(0.3),
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
                            borderSide: BorderSide(
                              color: AppColors.primary,
                              width: 2,
                            ),
                          ),
                          contentPadding: const EdgeInsets.all(AppDimensions.paddingLg),
                        ),
                        maxLines: 3,
                        textCapitalization: TextCapitalization.sentences,
                      ),
                      const SizedBox(height: AppDimensions.spacing2xl),
                    ],

                    // Duration Selection
                    Text(
                      'Duración',
                      style: AppTextStyles.titleMedium.copyWith(
                        color: colorScheme.onBackground,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: AppDimensions.spacingMd),
                    Row(
                      children: SessionDuration.values.map((duration) {
                        final isSelected = selectedDuration == duration;
                        return Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(
                              right: duration != SessionDuration.values.last 
                                  ? AppDimensions.spacingSm 
                                  : 0,
                            ),
                            child: GestureDetector(
                              onTap: () {
                                ref.read(selectedDurationProvider.notifier).state = duration;
                              },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.symmetric(
                                  vertical: AppDimensions.paddingMd,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected 
                                      ? AppColors.primary.withOpacity(0.1)
                                      : colorScheme.surface,
                                  borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
                                  border: Border.all(
                                    color: isSelected 
                                        ? AppColors.primary
                                        : colorScheme.outline.withOpacity(0.3),
                                    width: isSelected ? 2 : 1,
                                  ),
                                ),
                                child: Column(
                                  children: [
                                    Text(
                                      duration.label,
                                      style: AppTextStyles.titleSmall.copyWith(
                                        color: isSelected 
                                            ? AppColors.primary
                                            : colorScheme.onSurface,
                                        fontWeight: isSelected 
                                            ? FontWeight.w600 
                                            : FontWeight.normal,
                                      ),
                                    ),
                                    const SizedBox(height: AppDimensions.spacingXs),
                                    Text(
                                      '${duration.seconds ~/ 60} min',
                                      style: AppTextStyles.bodySmall.copyWith(
                                        color: colorScheme.onSurface.withOpacity(0.6),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: AppDimensions.spacing2xl),

                    // Difficulty Selection
                    Text(
                      'Nivel de Exigencia',
                      style: AppTextStyles.titleMedium.copyWith(
                        color: colorScheme.onBackground,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: AppDimensions.spacingMd),
                    Column(
                      children: DifficultyLevel.values.map((difficulty) {
                        final isSelected = selectedDifficulty == difficulty;
                        Color difficultyColor;
                        switch (difficulty) {
                          case DifficultyLevel.relaxed:
                            difficultyColor = AppColors.success;
                            break;
                          case DifficultyLevel.moderate:
                            difficultyColor = AppColors.accent;
                            break;
                          case DifficultyLevel.demanding:
                            difficultyColor = AppColors.error;
                            break;
                        }

                        return Padding(
                          padding: EdgeInsets.only(
                            bottom: difficulty != DifficultyLevel.values.last 
                                ? AppDimensions.spacingSm 
                                : 0,
                          ),
                          child: GestureDetector(
                            onTap: () {
                              ref.read(selectedDifficultyProvider.notifier).state = difficulty;
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.all(AppDimensions.paddingLg),
                              decoration: BoxDecoration(
                                color: isSelected 
                                    ? difficultyColor.withOpacity(0.1)
                                    : colorScheme.surface,
                                borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
                                border: Border.all(
                                  color: isSelected 
                                      ? difficultyColor
                                      : colorScheme.outline.withOpacity(0.3),
                                  width: isSelected ? 2 : 1,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(AppDimensions.paddingXs),
                                    decoration: BoxDecoration(
                                      color: difficultyColor.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                                    ),
                                    child: Icon(
                                      _getDifficultyIcon(difficulty),
                                      color: difficultyColor,
                                      size: AppDimensions.iconMd,
                                    ),
                                  ),
                                  const SizedBox(width: AppDimensions.spacingMd),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          difficulty.label,
                                          style: AppTextStyles.titleSmall.copyWith(
                                            color: isSelected 
                                                ? difficultyColor
                                                : colorScheme.onSurface,
                                            fontWeight: isSelected 
                                                ? FontWeight.w600 
                                                : FontWeight.normal,
                                          ),
                                        ),
                                        const SizedBox(height: AppDimensions.spacingXs),
                                        Text(
                                          difficulty.description,
                                          style: AppTextStyles.bodySmall.copyWith(
                                            color: colorScheme.onSurface.withOpacity(0.6),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (isSelected)
                                    Icon(
                                      Icons.check_circle,
                                      color: difficultyColor,
                                      size: AppDimensions.iconMd,
                                    ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ),

            // Start Practice Button
            Container(
              padding: const EdgeInsets.all(AppDimensions.paddingXl),
              decoration: BoxDecoration(
                color: colorScheme.surface,
                border: Border(
                  top: BorderSide(
                    color: colorScheme.outline.withOpacity(0.2),
                  ),
                ),
              ),
              child: SafeArea(
                top: false,
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: isFormValid ? () => _startPractice(context, ref) : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        vertical: AppDimensions.paddingLg,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppDimensions.radiusXl),
                      ),
                      elevation: 0,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.mic,
                          size: AppDimensions.iconMd,
                        ),
                        const SizedBox(width: AppDimensions.spacingSm),
                        Text(
                          'Comenzar Práctica',
                          style: AppTextStyles.titleMedium.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showModeSelectionDialog(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.7,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(AppDimensions.radiusXl),
          ),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(AppDimensions.paddingXl),
              child: Row(
                children: [
                  Text(
                    'Seleccionar Modo',
                    style: AppTextStyles.titleLarge.copyWith(
                      color: Theme.of(context).colorScheme.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.paddingXl,
                ),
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
                    onTap: () {
                      ref.read(selectedPracticeModeProvider.notifier).state = mode;
                      Navigator.of(context).pop();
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

  IconData _getDifficultyIcon(DifficultyLevel difficulty) {
    switch (difficulty) {
      case DifficultyLevel.relaxed:
        return Icons.sentiment_satisfied;
      case DifficultyLevel.moderate:
        return Icons.sentiment_neutral;
      case DifficultyLevel.demanding:
        return Icons.sentiment_very_dissatisfied;
    }
  }

  void _startPractice(BuildContext context, WidgetRef ref) {
    final mode = ref.read(selectedPracticeModeProvider);
    final duration = ref.read(selectedDurationProvider);
    final difficulty = ref.read(selectedDifficultyProvider);
    final topic = ref.read(topicControllerProvider).text.trim();

    if (mode == null || duration == null || difficulty == null) {
      return;
    }

    context.go('/practice', extra: {
      'mode': mode.value,
      'duration': duration.seconds,
      'difficulty': difficulty.value,
      'topic': topic.isNotEmpty ? topic : null,
    });
  }
}