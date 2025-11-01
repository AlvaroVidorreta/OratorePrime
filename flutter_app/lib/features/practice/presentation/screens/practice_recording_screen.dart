import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/models/enums.dart';
import '../../../../shared/widgets/recording_visualizer.dart';
import '../providers/recording_provider.dart';
import '../providers/recording_session_provider.dart';

class PracticeRecordingScreen extends ConsumerStatefulWidget {
  final String? mode;
  final int? duration;
  final String? difficulty;
  final String? topic;

  const PracticeRecordingScreen({
    super.key,
    this.mode,
    this.duration,
    this.difficulty,
    this.topic,
  });

  @override
  ConsumerState<PracticeRecordingScreen> createState() => _PracticeRecordingScreenState();
}

class _PracticeRecordingScreenState extends ConsumerState<PracticeRecordingScreen>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  bool _hasStarted = false;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _pulseAnimation = Tween<double>(
      begin: 1.0,
      end: 1.2,
    ).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));

    // Check permissions when screen loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkPermissions();
    });
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _checkPermissions() async {
    final recordingNotifier = ref.read(recordingNotifierProvider.notifier);
    final hasPermission = await recordingNotifier.hasPermission();
    
    if (!hasPermission) {
      final granted = await recordingNotifier.requestPermission();
      if (!granted) {
        _showPermissionDialog();
      }
    }
  }

  void _showPermissionDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Permiso de Micrófono'),
        content: const Text(
          'Necesitamos acceso al micrófono para grabar tu práctica de oratoria. '
          'Por favor, otorga el permiso en la configuración de la aplicación.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              context.pop();
            },
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.of(context).pop();
              final granted = await ref.read(recordingNotifierProvider.notifier).requestPermission();
              if (!granted) {
                context.pop();
              }
            },
            child: const Text('Intentar de Nuevo'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final recordingState = ref.watch(recordingNotifierProvider);
    final sessionState = ref.watch(recordingSessionNotifierProvider);
    final sessionNotifier = ref.read(recordingSessionNotifierProvider.notifier);

    // Listen for session completion
    ref.listen(recordingSessionNotifierProvider, (previous, next) {
      if (next.isCompleted && next.sessionId != null) {
        context.go('/results/${next.sessionId}');
      }
    });

    final practiceMode = widget.mode != null ? PracticeMode.fromString(widget.mode!) : null;
    final sessionDuration = widget.duration != null ? Duration(seconds: widget.duration!) : null;
    final difficultyLevel = widget.difficulty != null ? DifficultyLevel.fromString(widget.difficulty!) : null;

    return PopScope(
      canPop: !sessionState.isActive,
      onPopInvoked: (didPop) {
        if (!didPop && sessionState.isActive) {
          _showExitDialog();
        }
      },
      child: Scaffold(
        backgroundColor: colorScheme.background,
        appBar: AppBar(
          title: Text(
            practiceMode?.title ?? 'Práctica',
            style: AppTextStyles.titleLarge.copyWith(
              color: colorScheme.onBackground,
            ),
          ),
          backgroundColor: colorScheme.background,
          elevation: 0,
          leading: IconButton(
            onPressed: sessionState.isActive ? () => _showExitDialog() : () => context.pop(),
            icon: Icon(
              Icons.arrow_back_ios,
              color: colorScheme.onBackground,
            ),
          ),
          actions: [
            if (sessionDuration != null)
              Padding(
                padding: const EdgeInsets.only(right: AppDimensions.paddingMd),
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimensions.paddingSm,
                      vertical: AppDimensions.paddingXs,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(AppDimensions.radiusSm),
                    ),
                    child: Text(
                      Formatters.formatRecordingTime(sessionNotifier.remainingTime ?? sessionDuration),
                      style: AppTextStyles.labelMedium.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppDimensions.paddingXl),
            child: Column(
              children: [
                // Topic Display
                if (widget.topic != null) ...[
                  Container(
                    width: double.infinity,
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
                        Text(
                          'Tema de Práctica',
                          style: AppTextStyles.labelMedium.copyWith(
                            color: colorScheme.onSurface.withOpacity(0.7),
                          ),
                        ),
                        const SizedBox(height: AppDimensions.spacingXs),
                        Text(
                          widget.topic!,
                          style: AppTextStyles.titleMedium.copyWith(
                            color: colorScheme.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppDimensions.spacing2xl),
                ],

                // Recording Visualizer
                Expanded(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Recording Status
                        Text(
                          _getStatusText(sessionState.status, recordingState.status),
                          style: AppTextStyles.headlineMedium.copyWith(
                            color: colorScheme.onBackground,
                            fontWeight: FontWeight.w600,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: AppDimensions.spacingMd),
                        
                        // Status Description
                        Text(
                          _getStatusDescription(sessionState.status, recordingState.status),
                          style: AppTextStyles.bodyLarge.copyWith(
                            color: colorScheme.onBackground.withOpacity(0.7),
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: AppDimensions.spacing3xl),

                        // Recording Visualizer
                        if (sessionState.isActive) ...[
                          RecordingVisualizer(
                            isRecording: recordingState.status == RecordingStatus.recording,
                            duration: recordingState.duration,
                          ),
                          const SizedBox(height: AppDimensions.spacing3xl),
                        ],

                        // Recording Duration
                        if (sessionState.isActive) ...[
                          Text(
                            Formatters.formatRecordingTime(recordingState.duration),
                            style: AppTextStyles.displayMedium.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: AppDimensions.spacingMd),
                          
                          // Progress Bar
                          if (sessionNotifier.progress != null) ...[
                            Container(
                              width: 200,
                              height: 4,
                              decoration: BoxDecoration(
                                color: colorScheme.outline.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(2),
                              ),
                              child: FractionallySizedBox(
                                alignment: Alignment.centerLeft,
                                widthFactor: sessionNotifier.progress!,
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: AppColors.primary,
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: AppDimensions.spacing2xl),
                          ],
                        ],
                      ],
                    ),
                  ),
                ),

                // Control Buttons
                _buildControlButtons(context, sessionState, recordingState),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildControlButtons(
    BuildContext context,
    RecordingSessionState sessionState,
    RecordingState recordingState,
  ) {
    final sessionNotifier = ref.read(recordingSessionNotifierProvider.notifier);

    if (!_hasStarted && sessionState.status == RecordingSessionStatus.idle) {
      // Start button
      return SizedBox(
        width: double.infinity,
        child: AnimatedBuilder(
          animation: _pulseAnimation,
          builder: (context, child) {
            return Transform.scale(
              scale: _pulseAnimation.value,
              child: ElevatedButton(
                onPressed: () => _startRecording(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    vertical: AppDimensions.paddingXl,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppDimensions.radiusXl),
                  ),
                  elevation: 8,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.mic,
                      size: AppDimensions.iconLg,
                    ),
                    const SizedBox(width: AppDimensions.spacingMd),
                    Text(
                      'Comenzar Grabación',
                      style: AppTextStyles.titleLarge.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      );
    }

    if (sessionState.isActive) {
      // Recording controls
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          // Pause/Resume Button
          if (sessionNotifier.canPause || sessionNotifier.canResume) ...[
            FloatingActionButton(
              onPressed: recordingState.status == RecordingStatus.recording
                  ? () => sessionNotifier.pauseSession()
                  : () => sessionNotifier.resumeSession(),
              backgroundColor: AppColors.accent,
              child: Icon(
                recordingState.status == RecordingStatus.recording
                    ? Icons.pause
                    : Icons.play_arrow,
                color: Colors.white,
                size: AppDimensions.iconLg,
              ),
            ),
          ],

          // Stop Button
          if (sessionNotifier.canStop) ...[
            FloatingActionButton.extended(
              onPressed: () => sessionNotifier.stopSession(),
              backgroundColor: AppColors.error,
              icon: Icon(
                Icons.stop,
                color: Colors.white,
                size: AppDimensions.iconMd,
              ),
              label: Text(
                'Finalizar',
                style: AppTextStyles.titleSmall.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],

          // Cancel Button
          if (sessionNotifier.canCancel) ...[
            FloatingActionButton(
              onPressed: () => _showCancelDialog(),
              backgroundColor: Theme.of(context).colorScheme.outline,
              child: Icon(
                Icons.close,
                color: Colors.white,
                size: AppDimensions.iconLg,
              ),
            ),
          ],
        ],
      );
    }

    return const SizedBox.shrink();
  }

  String _getStatusText(RecordingSessionStatus sessionStatus, RecordingStatus recordingStatus) {
    switch (sessionStatus) {
      case RecordingSessionStatus.idle:
        return '¿Listo para practicar?';
      case RecordingSessionStatus.preparing:
        return 'Preparando...';
      case RecordingSessionStatus.recording:
        return 'Grabando';
      case RecordingSessionStatus.paused:
        return 'En Pausa';
      case RecordingSessionStatus.processing:
        return 'Procesando...';
      case RecordingSessionStatus.completed:
        return '¡Completado!';
      case RecordingSessionStatus.error:
        return 'Error';
    }
  }

  String _getStatusDescription(RecordingSessionStatus sessionStatus, RecordingStatus recordingStatus) {
    switch (sessionStatus) {
      case RecordingSessionStatus.idle:
        return 'Toca el botón para comenzar tu sesión de práctica';
      case RecordingSessionStatus.preparing:
        return 'Configurando el micrófono...';
      case RecordingSessionStatus.recording:
        return 'Habla con claridad y naturalidad';
      case RecordingSessionStatus.paused:
        return 'La grabación está pausada';
      case RecordingSessionStatus.processing:
        return 'Analizando tu grabación con IA...';
      case RecordingSessionStatus.completed:
        return 'Tu sesión ha sido completada exitosamente';
      case RecordingSessionStatus.error:
        return 'Ocurrió un error durante la grabación';
    }
  }

  void _startRecording() async {
    if (widget.mode == null || widget.duration == null || widget.difficulty == null) {
      return;
    }

    setState(() {
      _hasStarted = true;
    });

    _pulseController.repeat(reverse: true);

    final config = RecordingSessionConfig(
      mode: PracticeMode.fromString(widget.mode!),
      difficulty: DifficultyLevel.fromString(widget.difficulty!),
      duration: Duration(seconds: widget.duration!),
      topic: widget.topic,
    );

    try {
      await ref.read(recordingSessionNotifierProvider.notifier).startSession(config);
      _pulseController.stop();
    } catch (e) {
      _pulseController.stop();
      _showErrorDialog('Error al iniciar la grabación: $e');
    }
  }

  void _showExitDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Salir de la práctica?'),
        content: const Text(
          'Si sales ahora, perderás tu progreso actual. ¿Estás seguro?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Continuar'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              ref.read(recordingSessionNotifierProvider.notifier).cancelSession();
              context.pop();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
            ),
            child: const Text('Salir'),
          ),
        ],
      ),
    );
  }

  void _showCancelDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Cancelar práctica?'),
        content: const Text(
          'Esto detendrá la grabación y perderás todo el progreso. ¿Estás seguro?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Continuar'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              ref.read(recordingSessionNotifierProvider.notifier).cancelSession();
              context.pop();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
            ),
            child: const Text('Cancelar'),
          ),
        ],
      ),
    );
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Error'),
        content: Text(message),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              context.pop();
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}