import 'dart:math';
import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

class GaugeIndicator extends StatelessWidget {
  final double value; // Current Pressure
  final double min;
  final double max;
  final String unit;

  const GaugeIndicator({
    super.key,
    required this.value,
    this.min = 0,
    this.max = 50,
    this.unit = "PSI",
  });

  Color _getStatusColor(double val) {
    if (val < 20 || val > 45) return AppColors.danger;
    if (val < 28 || val > 36) return AppColors.warning;
    return AppColors.safe;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: 250,
          width: 250,
          child: CustomPaint(
            painter: _GaugePainter(
              value: value,
              min: min,
              max: max,
              color: _getStatusColor(value),
            ),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    value.toStringAsFixed(1),
                    style: TextStyle(
                      fontSize: 64,
                      fontWeight: FontWeight.bold,
                      color: _getStatusColor(value),
                    ),
                  ),
                  Text(
                    unit,
                    style: const TextStyle(
                      fontSize: 20,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _GaugePainter extends CustomPainter {
  final double value;
  final double min;
  final double max;
  final Color color;

  _GaugePainter({
    required this.value,
    required this.min,
    required this.max,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = minValue(size.width, size.height) / 2;
    final strokeWidth = 20.0;

    // Background Arc (Grey)
    final bgPaint = Paint()
      ..color = AppColors.surfaceLight
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    // Start angle: 135 degrees (bottom left) -> End angle: 405 degrees (bottom right)
    // In radians: 135 * pi/180 = 2.356
    const startAngle = 135 * pi / 180;
    const sweepAngle = 270 * pi / 180; // Total 270 degree arc

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius - strokeWidth/2),
      startAngle,
      sweepAngle,
      false,
      bgPaint,
    );

    // Filtered Value to Arc
    final clampedValue = value.clamp(min, max);
    final percentage = (clampedValue - min) / (max - min);
    final currentSweep = sweepAngle * percentage;

    // Foreground Arc (Colored)
    final fgPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      // Simple Glow effect
      ..maskFilter = MaskFilter.blur(BlurStyle.solid, 4);

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius - strokeWidth/2),
      startAngle,
      currentSweep,
      false,
      fgPaint,
    );
  }

  double minValue(double a, double b) => a < b ? a : b;

  @override
  bool shouldRepaint(covariant _GaugePainter oldDelegate) {
    return oldDelegate.value != value || oldDelegate.color != color;
  }
}
