import 'package:flutter/material.dart';
import 'dart:math' as math;

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../providers/progress_providers.dart';

/// Widget that displays a line chart for progress data
class ProgressChart extends StatefulWidget {
  final List<ChartDataPoint> data;
  final String title;
  final Color color;
  final double height;
  final bool showGrid;
  final bool showLabels;

  const ProgressChart({
    super.key,
    required this.data,
    required this.title,
    required this.color,
    this.height = 200,
    this.showGrid = true,
    this.showLabels = true,
  });

  @override
  State<ProgressChart> createState() => _ProgressChartState();
}

class _ProgressChartState extends State<ProgressChart>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _animation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    if (widget.data.isEmpty) {
      return Container(
        height: widget.height,
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
          border: Border.all(
            color: colorScheme.outline.withOpacity(0.2),
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.show_chart,
                size: 48,
                color: colorScheme.onSurface.withOpacity(0.5),
              ),
              const SizedBox(height: AppDimensions.spacingMd),
              Text(
                'No hay datos suficientes',
                style: AppTextStyles.bodyMedium.copyWith(
                  color: colorScheme.onSurface.withOpacity(0.7),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      height: widget.height,
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
        border: Border.all(
          color: colorScheme.outline.withOpacity(0.2),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.paddingLg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.showLabels) ...[
              Text(
                widget.title,
                style: AppTextStyles.titleSmall.copyWith(
                  color: colorScheme.onSurface,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: AppDimensions.spacingMd),
            ],
            Expanded(
              child: AnimatedBuilder(
                animation: _animation,
                builder: (context, child) {
                  return CustomPaint(
                    size: Size.infinite,
                    painter: ChartPainter(
                      data: widget.data,
                      color: widget.color,
                      backgroundColor: colorScheme.background,
                      gridColor: colorScheme.outline.withOpacity(0.2),
                      showGrid: widget.showGrid,
                      animationValue: _animation.value,
                    ),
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

/// Custom painter for drawing the chart
class ChartPainter extends CustomPainter {
  final List<ChartDataPoint> data;
  final Color color;
  final Color backgroundColor;
  final Color gridColor;
  final bool showGrid;
  final double animationValue;

  ChartPainter({
    required this.data,
    required this.color,
    required this.backgroundColor,
    required this.gridColor,
    required this.showGrid,
    required this.animationValue,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;

    final paint = Paint()
      ..color = color
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final fillPaint = Paint()
      ..color = color.withOpacity(0.1)
      ..style = PaintingStyle.fill;

    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    // Calculate bounds
    final minX = data.map((p) => p.x).reduce(math.min);
    final maxX = data.map((p) => p.x).reduce(math.max);
    final minY = data.map((p) => p.y).reduce(math.min);
    final maxY = data.map((p) => p.y).reduce(math.max);

    // Add padding to Y range
    final yRange = maxY - minY;
    final paddedMinY = minY - (yRange * 0.1);
    final paddedMaxY = maxY + (yRange * 0.1);

    // Draw grid
    if (showGrid) {
      _drawGrid(canvas, size, gridPaint, paddedMinY, paddedMaxY);
    }

    // Convert data points to screen coordinates
    final points = data.map((point) {
      final x = (point.x - minX) / (maxX - minX) * size.width;
      final y = size.height - ((point.y - paddedMinY) / (paddedMaxY - paddedMinY) * size.height);
      return Offset(x, y);
    }).toList();

    // Apply animation
    final animatedPointCount = (points.length * animationValue).round();
    final animatedPoints = points.take(animatedPointCount).toList();

    if (animatedPoints.length < 2) return;

    // Draw filled area
    final fillPath = Path();
    fillPath.moveTo(animatedPoints.first.dx, size.height);
    for (final point in animatedPoints) {
      fillPath.lineTo(point.dx, point.dy);
    }
    fillPath.lineTo(animatedPoints.last.dx, size.height);
    fillPath.close();
    canvas.drawPath(fillPath, fillPaint);

    // Draw line
    final linePath = Path();
    linePath.moveTo(animatedPoints.first.dx, animatedPoints.first.dy);
    for (int i = 1; i < animatedPoints.length; i++) {
      linePath.lineTo(animatedPoints[i].dx, animatedPoints[i].dy);
    }
    canvas.drawPath(linePath, paint);

    // Draw points
    final pointPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    for (final point in animatedPoints) {
      canvas.drawCircle(point, 4, pointPaint);
      canvas.drawCircle(point, 4, Paint()
        ..color = backgroundColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2);
    }
  }

  void _drawGrid(Canvas canvas, Size size, Paint gridPaint, double minY, double maxY) {
    // Horizontal grid lines
    for (int i = 0; i <= 4; i++) {
      final y = (size.height / 4) * i;
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        gridPaint,
      );
    }

    // Vertical grid lines
    for (int i = 0; i <= 4; i++) {
      final x = (size.width / 4) * i;
      canvas.drawLine(
        Offset(x, 0),
        Offset(x, size.height),
        gridPaint,
      );
    }
  }

  @override
  bool shouldRepaint(ChartPainter oldDelegate) {
    return oldDelegate.data != data ||
           oldDelegate.color != color ||
           oldDelegate.animationValue != animationValue;
  }
}

/// Simplified bar chart widget for smaller displays
class MiniBarChart extends StatelessWidget {
  final List<double> values;
  final Color color;
  final double height;
  final double barWidth;

  const MiniBarChart({
    super.key,
    required this.values,
    required this.color,
    this.height = 40,
    this.barWidth = 4,
  });

  @override
  Widget build(BuildContext context) {
    if (values.isEmpty) {
      return SizedBox(
        height: height,
        child: Center(
          child: Container(
            width: 20,
            height: 2,
            color: color.withOpacity(0.3),
          ),
        ),
      );
    }

    final maxValue = values.reduce(math.max);
    if (maxValue == 0) {
      return SizedBox(height: height);
    }

    return SizedBox(
      height: height,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: values.map((value) {
          final barHeight = (value / maxValue) * height;
          return Container(
            width: barWidth,
            height: barHeight,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(barWidth / 2),
            ),
          );
        }).toList(),
      ),
    );
  }
}

/// Circular progress indicator with custom styling
class CircularProgressChart extends StatefulWidget {
  final double progress;
  final Color color;
  final double size;
  final double strokeWidth;
  final Widget? center;

  const CircularProgressChart({
    super.key,
    required this.progress,
    required this.color,
    this.size = 100,
    this.strokeWidth = 8,
    this.center,
  });

  @override
  State<CircularProgressChart> createState() => _CircularProgressChartState();
}

class _CircularProgressChartState extends State<CircularProgressChart>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _animation = Tween<double>(
      begin: 0,
      end: widget.progress,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
    _animationController.forward();
  }

  @override
  void didUpdateWidget(CircularProgressChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.progress != widget.progress) {
      _animation = Tween<double>(
        begin: _animation.value,
        end: widget.progress,
      ).animate(CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeInOut,
      ));
      _animationController.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: Stack(
        children: [
          AnimatedBuilder(
            animation: _animation,
            builder: (context, child) {
              return CircularProgressIndicator(
                value: _animation.value,
                strokeWidth: widget.strokeWidth,
                backgroundColor: colorScheme.outline.withOpacity(0.2),
                valueColor: AlwaysStoppedAnimation<Color>(widget.color),
              );
            },
          ),
          if (widget.center != null)
            Center(child: widget.center!),
        ],
      ),
    );
  }
}