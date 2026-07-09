import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Google "G" logotipining soddalashtirilgan, tanib olsa bo'ladigan varianti
/// (tashqi paketsiz, sof CustomPaint).
class GoogleLogo extends StatelessWidget {
  final double size;
  const GoogleLogo({super.key, this.size = 22});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _GoogleGPainter()),
    );
  }
}

class _GoogleGPainter extends CustomPainter {
  static const _blue = Color(0xFF4285F4);
  static const _red = Color(0xFFEA4335);
  static const _yellow = Color(0xFFFBBC05);
  static const _green = Color(0xFF34A853);

  double _deg(double d) => d * math.pi / 180;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.width * 0.26;
    final radius = (size.width - stroke) / 2;
    final center = Offset(size.width / 2, size.height / 2);
    final rect = Rect.fromCircle(center: center, radius: radius);

    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.butt;

    // Har bir rang bir chorak halqa (0° = sharq, soat mili yo'nalishi)
    canvas.drawArc(rect, _deg(-45), _deg(90), false, p..color = _blue); // o'ng
    canvas.drawArc(rect, _deg(45), _deg(90), false, p..color = _green); // past
    canvas.drawArc(rect, _deg(135), _deg(90), false, p..color = _yellow); // chap
    canvas.drawArc(rect, _deg(225), _deg(90), false, p..color = _red); // yuqori

    // Ko'k ko'ndalang chiziq (G ning ajralib turadigan qismi)
    final bar = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        center.dx - stroke * 0.1,
        center.dy - stroke / 2,
        radius + stroke * 0.6,
        stroke,
      ),
      Radius.circular(stroke / 2),
    );
    canvas.drawRRect(bar, Paint()..color = _blue);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
