import 'dart:math';

import 'package:flutter/material.dart';

class Sparkline extends StatelessWidget {
  const Sparkline({
    super.key,
    required this.values,
    required this.color,
    this.width = 64,
    this.height = 24,
    this.baseline,
  });

  final List<double> values;
  final Color color;
  final double width;
  final double height;

  /// Optional previous-close reference line so traders can see at a glance
  /// whether price is trading above or below yesterday's close.
  final double? baseline;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: CustomPaint(
        painter: _SparklinePainter(
          values: values,
          color: color,
          baseline: baseline,
        ),
      ),
    );
  }
}

class _SparklinePainter extends CustomPainter {
  const _SparklinePainter({
    required this.values,
    required this.color,
    this.baseline,
  });

  final List<double> values;
  final Color color;
  final double? baseline;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2) return;
    final allMin = baseline == null
        ? values.reduce(min)
        : min(values.reduce(min), baseline!);
    final allMax = baseline == null
        ? values.reduce(max)
        : max(values.reduce(max), baseline!);
    final range = (allMax - allMin) == 0 ? 1.0 : (allMax - allMin);
    const padY = 2.0;
    final usableHeight = size.height - padY * 2;
    final dx = size.width / (values.length - 1);

    if (baseline != null) {
      final normBase = (baseline! - allMin) / range;
      final baseY = size.height - padY - (normBase * usableHeight);
      final dashPaint = Paint()
        ..color = Colors.white.withValues(alpha: 0.16)
        ..strokeWidth = 0.8;
      for (double x = 0; x < size.width; x += 5) {
        canvas.drawLine(
          Offset(x, baseY),
          Offset(min(x + 2.5, size.width), baseY),
          dashPaint,
        );
      }
    }

    final path = Path();
    for (var i = 0; i < values.length; i++) {
      final x = i * dx;
      final normalized = (values[i] - allMin) / range;
      final y = size.height - padY - (normalized * usableHeight);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    final linePaint = Paint()
      ..color = color.withValues(alpha: 0.92)
      ..strokeWidth = 1.6
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(path, linePaint);
  }

  @override
  bool shouldRepaint(covariant _SparklinePainter oldDelegate) {
    return oldDelegate.values != values ||
        oldDelegate.color != color ||
        oldDelegate.baseline != baseline;
  }
}
