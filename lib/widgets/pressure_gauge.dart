import 'dart:math';
import 'package:flutter/material.dart';
import '../theme/colors.dart';
import '../models/tire_data.dart';

class PressureGauge extends StatelessWidget {
  final double pressure;
  final TireStatus status;
  final double maxPressure;

  final double size;

  const PressureGauge({
    super.key,
    required this.pressure,
    required this.status,
    this.maxPressure = 60.0,
    this.size = 250.0,
  });

  Color get _statusColor {
    switch (status) {
      case TireStatus.safe:
        return DrTireColors.safeGreen;
      case TireStatus.warning:
        return DrTireColors.warningYellow;
      case TireStatus.danger:
        return DrTireColors.dangerRed;
    }
  }

  @override
  Widget build(BuildContext context) {
    final double size = MediaQuery.of(context).size.width * 0.6; // Example dynamic size
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _GaugePainter(
          pressure: pressure,
          maxPressure: maxPressure,
          color: _statusColor,
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                pressure.toStringAsFixed(1),
                style: TextStyle(
                  fontSize: size * 0.22,
                  fontWeight: FontWeight.bold,
                  color: DrTireColors.textPrimary,
                ),
              ),
              Text(
                "PSI",
                style: TextStyle(
                  fontSize: size * 0.06,
                  color: DrTireColors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: _statusColor.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: _statusColor),
                ),
                child: Text(
                  status.name.toUpperCase(),
                  style: TextStyle(
                    color: _statusColor,
                    fontSize: size * 0.05,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GaugePainter extends CustomPainter {
  final double pressure;
  final double maxPressure;
  final Color color;

  _GaugePainter({
    required this.pressure,
    required this.maxPressure,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    const strokeWidth = 20.0;
    
    // Background Arc (Dark Grey)
    final bgPaint = Paint()
      ..color = DrTireColors.surfaceLight
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    // Start from 135 degrees (bottom left) to 45 degrees (bottom right)
    // Create a 270 degree arc
    const startAngle = 3 * pi / 4;
    const sweepAngle = 3 * pi / 2;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius - strokeWidth),
      startAngle,
      sweepAngle,
      false,
      bgPaint,
    );

    // Value Arc (Dynamic Color)
    final valuePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..shader = SweepGradient(
        colors: [color.withOpacity(0.5), color],
        startAngle: startAngle,
        endAngle: startAngle + sweepAngle,
        transform: GradientRotation(startAngle - 0.2), // Adjust gradient rotation
      ).createShader(Rect.fromCircle(center: center, radius: radius));

    // Calculate sweep based on pressure
    final valueSweep = (pressure / maxPressure).clamp(0.0, 1.0) * sweepAngle;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius - strokeWidth),
      startAngle,
      valueSweep,
      false,
      valuePaint,
    );
    
    // Draw tick marks (decoration)
    final tickPaint = Paint()
      ..color = DrTireColors.textMuted.withOpacity(0.3)
      ..strokeWidth = 2;
      
    final tickRadius = radius - strokeWidth - 10;
    for (int i = 0; i <= 20; i++) {
        final angle = startAngle + (i / 20) * sweepAngle;
        final p1 = Offset(
            center.dx + tickRadius * cos(angle),
            center.dy + tickRadius * sin(angle)
        );
        final p2 = Offset(
            center.dx + (tickRadius - 5) * cos(angle),
            center.dy + (tickRadius - 5) * sin(angle)
        );
        canvas.drawLine(p1, p2, tickPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _GaugePainter oldDelegate) {
    return oldDelegate.pressure != pressure || oldDelegate.color != color;
  }
}
