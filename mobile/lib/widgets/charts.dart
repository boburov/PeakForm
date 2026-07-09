import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Kaloriya / Suv uchun ochiq (≈270°) doiraviy gauge.
class ArcGauge extends StatelessWidget {
  final double progress; // 0..1
  final Color color;
  final Color trackColor;
  final double size;
  final double stroke;

  /// Ochiqlik burchagini aylantirish (Suv gauge'ini oyna aksi qilish uchun)
  final double rotationDeg;

  const ArcGauge({
    super.key,
    required this.progress,
    required this.color,
    required this.trackColor,
    this.size = 74,
    this.stroke = 11,
    this.rotationDeg = 0,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _ArcGaugePainter(
          progress: progress.clamp(0, 1),
          color: color,
          trackColor: trackColor,
          stroke: stroke,
          rotation: rotationDeg * math.pi / 180,
        ),
      ),
    );
  }
}

class _ArcGaugePainter extends CustomPainter {
  final double progress;
  final Color color;
  final Color trackColor;
  final double stroke;
  final double rotation;

  // Pastda bo'shliq qoldiramiz: 270° yoy
  static const _startBase = 135.0; // gradus
  static const _sweep = 270.0;

  _ArcGaugePainter({
    required this.progress,
    required this.color,
    required this.trackColor,
    required this.stroke,
    required this.rotation,
  });

  double _deg(double d) => d * math.pi / 180;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - stroke) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);
    final start = _deg(_startBase) + rotation;

    // Track
    final trackPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..color = trackColor;
    canvas.drawArc(rect, start, _deg(_sweep), false, trackPaint);

    // Progress — och tomondan to'q tomonga gradient bilan
    final progressSweep = _deg(_sweep * progress);
    final shader = SweepGradient(
      startAngle: start,
      endAngle: start + _deg(_sweep),
      colors: [color.withValues(alpha: 0.15), color],
      stops: const [0.0, 1.0],
      transform: GradientRotation(start),
    ).createShader(rect);

    final progressPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..shader = shader;
    canvas.drawArc(rect, start, progressSweep, false, progressPaint);
  }

  @override
  bool shouldRepaint(covariant _ArcGaugePainter old) =>
      old.progress != progress ||
      old.color != color ||
      old.rotation != rotation;
}

/// Uyqu kartasidagi ko'tarilib boruvchi tik ustunlar (equalizer ko'rinishi).
class SleepBars extends StatelessWidget {
  final Color color;
  final double width;
  final double height;
  const SleepBars({
    super.key,
    this.color = const Color(0xFFF5A623),
    this.width = 92,
    this.height = 44,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: CustomPaint(painter: _SleepBarsPainter(color)),
    );
  }
}

class _SleepBarsPainter extends CustomPainter {
  final Color color;
  _SleepBarsPainter(this.color);

  static const _heights = [0.35, 0.5, 0.42, 0.62, 0.55, 0.75, 0.68, 0.9, 1.0];

  @override
  void paint(Canvas canvas, Size size) {
    final n = _heights.length;
    final gap = size.width * 0.05;
    final barW = (size.width - gap * (n - 1)) / n;
    final paint = Paint()..color = color;

    for (var i = 0; i < n; i++) {
      final h = size.height * _heights[i];
      final x = i * (barW + gap);
      final rrect = RRect.fromRectAndRadius(
        Rect.fromLTWH(x, size.height - h, barW, h),
        Radius.circular(barW / 2),
      );
      canvas.drawRRect(rrect, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Vazn kartasidagi yumshoq deyarli tekis yashil chiziq.
class WeightLine extends StatelessWidget {
  final Color color;
  final double width;
  final double height;
  const WeightLine({
    super.key,
    this.color = const Color(0xFF34A853),
    this.width = 110,
    this.height = 40,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: CustomPaint(painter: _WeightLinePainter(color)),
    );
  }
}

class _WeightLinePainter extends CustomPainter {
  final Color color;
  _WeightLinePainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.4
      ..strokeCap = StrokeCap.round
      ..color = color;

    final midY = size.height * 0.55;
    final path = Path()
      ..moveTo(0, midY + 4)
      ..cubicTo(
        size.width * 0.3,
        midY + 6,
        size.width * 0.5,
        midY - 2,
        size.width * 0.7,
        midY - 4,
      )
      ..cubicTo(
        size.width * 0.85,
        midY - 5,
        size.width * 0.95,
        midY - 5,
        size.width,
        midY - 6,
      );
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
