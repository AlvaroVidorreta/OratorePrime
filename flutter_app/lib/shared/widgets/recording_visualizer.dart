import 'package:flutter/material.dart';
import 'dart:math' as math;

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';

/// Widget that displays a visual representation of audio recording
/// Shows animated waveform bars that respond to recording state
class RecordingVisualizer extends StatefulWidget {
  final bool isRecording;
  final Duration duration;
  final double amplitude;
  final Color? primaryColor;
  final Color? secondaryColor;
  final int barCount;
  final double barWidth;
  final double maxBarHeight;

  const RecordingVisualizer({
    super.key,
    required this.isRecording,
    required this.duration,
    this.amplitude = 0.5,
    this.primaryColor,
    this.secondaryColor,
    this.barCount = 5,
    this.barWidth = 4.0,
    this.maxBarHeight = 60.0,
  });

  @override
  State<RecordingVisualizer> createState() => _RecordingVisualizerState();
}

class _RecordingVisualizerState extends State<RecordingVisualizer>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  final List<AnimationController> _barControllers = [];
  final List<Animation<double>> _barAnimations = [];

  @override
  void initState() {
    super.initState();
    
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 100),
      vsync: this,
    );

    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _pulseAnimation = Tween<double>(
      begin: 0.8,
      end: 1.2,
    ).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));

    // Create individual controllers for each bar
    for (int i = 0; i < widget.barCount; i++) {
      final controller = AnimationController(
        duration: Duration(milliseconds: 300 + (i * 100)),
        vsync: this,
      );
      
      final animation = Tween<double>(
        begin: 0.1,
        end: 1.0,
      ).animate(CurvedAnimation(
        parent: controller,
        curve: Curves.easeInOut,
      ));

      _barControllers.add(controller);
      _barAnimations.add(animation);
    }

    _startAnimations();
  }

  @override
  void didUpdateWidget(RecordingVisualizer oldWidget) {
    super.didUpdateWidget(oldWidget);
    
    if (widget.isRecording != oldWidget.isRecording) {
      if (widget.isRecording) {
        _startAnimations();
      } else {
        _stopAnimations();
      }
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    _pulseController.dispose();
    for (final controller in _barControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _startAnimations() {
    if (widget.isRecording) {
      _pulseController.repeat(reverse: true);
      
      // Start bar animations with staggered delays
      for (int i = 0; i < _barControllers.length; i++) {
        Future.delayed(Duration(milliseconds: i * 100), () {
          if (mounted && widget.isRecording) {
            _barControllers[i].repeat(reverse: true);
          }
        });
      }
    }
  }

  void _stopAnimations() {
    _pulseController.stop();
    for (final controller in _barControllers) {
      controller.stop();
      controller.reset();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = widget.primaryColor ?? AppColors.primary;
    final secondaryColor = widget.secondaryColor ?? primaryColor.withOpacity(0.3);

    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: widget.isRecording ? _pulseAnimation.value : 1.0,
          child: Container(
            width: 200,
            height: 200,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: primaryColor.withOpacity(0.1),
              border: Border.all(
                color: primaryColor.withOpacity(0.3),
                width: 2,
              ),
            ),
            child: Center(
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: widget.isRecording 
                      ? primaryColor.withOpacity(0.2)
                      : secondaryColor,
                ),
                child: Center(
                  child: widget.isRecording
                      ? _buildWaveform(primaryColor, secondaryColor)
                      : Icon(
                          Icons.mic,
                          size: 48,
                          color: primaryColor,
                        ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildWaveform(Color primaryColor, Color secondaryColor) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: List.generate(widget.barCount, (index) {
        return AnimatedBuilder(
          animation: _barAnimations[index],
          builder: (context, child) {
            final height = widget.maxBarHeight * _barAnimations[index].value;
            final opacity = 0.3 + (0.7 * _barAnimations[index].value);
            
            return Container(
              width: widget.barWidth,
              height: height,
              margin: EdgeInsets.symmetric(
                horizontal: widget.barWidth / 2,
              ),
              decoration: BoxDecoration(
                color: primaryColor.withOpacity(opacity),
                borderRadius: BorderRadius.circular(widget.barWidth / 2),
              ),
            );
          },
        );
      }),
    );
  }
}

/// Simplified recording visualizer for smaller spaces
class CompactRecordingVisualizer extends StatefulWidget {
  final bool isRecording;
  final Color? color;
  final double size;

  const CompactRecordingVisualizer({
    super.key,
    required this.isRecording,
    this.color,
    this.size = 24.0,
  });

  @override
  State<CompactRecordingVisualizer> createState() => _CompactRecordingVisualizerState();
}

class _CompactRecordingVisualizerState extends State<CompactRecordingVisualizer>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _animation = Tween<double>(
      begin: 0.5,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));

    if (widget.isRecording) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(CompactRecordingVisualizer oldWidget) {
    super.didUpdateWidget(oldWidget);
    
    if (widget.isRecording != oldWidget.isRecording) {
      if (widget.isRecording) {
        _controller.repeat(reverse: true);
      } else {
        _controller.stop();
        _controller.reset();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.color ?? AppColors.primary;

    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Container(
          width: widget.size,
          height: widget.size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color.withOpacity(widget.isRecording ? _animation.value : 0.3),
          ),
          child: Icon(
            Icons.mic,
            size: widget.size * 0.6,
            color: Colors.white,
          ),
        );
      },
    );
  }
}