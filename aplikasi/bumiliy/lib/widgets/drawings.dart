import 'package:flutter/material.dart';

import '../theme.dart';

/// Bayi dalam bedongan (layar pembuka).
class BabyDrawing extends StatelessWidget {
  const BabyDrawing({super.key, this.size = 300});
  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
    image: true,
    label: 'Bayi tidur dalam bedongan',
    child: CustomPaint(size: Size.square(size), painter: _BabyPainter()),
  );
}

class _BabyPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 300);
    Paint fill(Color c) => Paint()..color = c;
    Paint line(Color c, double w) => Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = w
      ..strokeCap = StrokeCap.round;
    const cloth = Color(0xFFE0709A);

    canvas.drawCircle(
      const Offset(150, 150),
      146,
      fill(const Color(0xFFFFF3F7)),
    );
    canvas.drawPath(
      Path()
        ..moveTo(150, 268)
        ..cubicTo(96, 268, 64, 234, 64, 184)
        ..cubicTo(64, 152, 82, 126, 104, 114)
        ..lineTo(196, 114)
        ..cubicTo(218, 126, 236, 152, 236, 184)
        ..cubicTo(236, 234, 204, 268, 150, 268)
        ..close(),
      fill(cloth),
    );
    canvas.drawPath(
      Path()
        ..moveTo(76, 146)
        ..cubicTo(112, 198, 168, 228, 226, 218)
        ..moveTo(224, 146)
        ..cubicTo(204, 176, 178, 196, 150, 208),
      line(AppColors.pink, 5),
    );
    canvas.drawOval(const Rect.fromLTWH(80, 34, 140, 128), fill(cloth));
    canvas.drawOval(
      const Rect.fromLTWH(96, 56, 108, 96),
      fill(const Color(0xFFF3C3A6)),
    );
    canvas.drawPath(
      Path()
        ..moveTo(120, 104)
        ..quadraticBezierTo(130, 113, 140, 104)
        ..moveTo(160, 104)
        ..quadraticBezierTo(170, 113, 180, 104)
        ..moveTo(142, 126)
        ..quadraticBezierTo(150, 134, 158, 126),
      line(AppColors.ink, 4),
    );
    canvas.drawPath(
      Path()
        ..moveTo(146, 57)
        ..cubicTo(138, 65, 148, 73, 154, 66),
      line(const Color(0xFF6B3A2A), 4),
    );
    final cheek = fill(const Color(0xFFEB9E93));
    canvas.drawCircle(const Offset(113, 118), 8, cheek);
    canvas.drawCircle(const Offset(187, 118), 8, cheek);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Cara memosisikan HP, kulit, dan kartu putih (layar panduan).
class PhotoSetupDrawing extends StatelessWidget {
  const PhotoSetupDrawing({super.key});

  @override
  Widget build(BuildContext context) => Semantics(
    image: true,
    label:
        'HP di atas kulit bayi, kartu putih di sampingnya, '
        'jarak 10 sampai 15 cm',
    child: ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: AspectRatio(
        aspectRatio: 350 / 210,
        child: CustomPaint(painter: _SetupPainter()),
      ),
    ),
  );
}

class _SetupPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 350);
    Paint fill(Color c) => Paint()..color = c;
    Paint line(Color c) => Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;

    canvas.drawRect(
      const Rect.fromLTWH(0, 0, 350, 212),
      fill(AppColors.pinkSoft),
    );
    canvas.drawPath(
      Path()
        ..moveTo(0, 158)
        ..cubicTo(60, 136, 130, 132, 200, 140)
        ..cubicTo(260, 147, 310, 146, 350, 136)
        ..lineTo(350, 212)
        ..lineTo(0, 212)
        ..close(),
      fill(const Color(0xFFE3A98A)),
    );
    final card = RRect.fromLTRBR(196, 132, 282, 148, const Radius.circular(4));
    canvas.drawRRect(card, fill(Colors.white));
    canvas.drawRRect(card, line(AppColors.muted));
    _dash(canvas, const Offset(150, 58), const Offset(104, 138));
    _dash(canvas, const Offset(196, 58), const Offset(238, 130));
    canvas.drawRRect(
      RRect.fromLTRBR(116, 36, 234, 58, const Radius.circular(8)),
      fill(AppColors.ink),
    );
    canvas.drawCircle(const Offset(175, 58), 6, fill(const Color(0xFFFFD27A)));
    canvas.drawPath(
      Path()
        ..moveTo(312, 58)
        ..lineTo(312, 134)
        ..moveTo(306, 58)
        ..lineTo(318, 58)
        ..moveTo(306, 134)
        ..lineTo(318, 134),
      line(AppColors.muted),
    );
    _label(canvas, '10–15 cm', const Offset(304, 95), 1);
    _label(canvas, 'Kulit bayi', const Offset(40, 183), 0);
    _label(canvas, 'Kartu putih', const Offset(239, 166), 0.5);
  }

  void _dash(Canvas canvas, Offset a, Offset b) {
    final paint = Paint()
      ..color = AppColors.pink
      ..strokeWidth = 2;
    final total = (b - a).distance;
    final dir = (b - a) / total;
    for (var d = 0.0; d < total; d += 11) {
      canvas.drawLine(
        a + dir * d,
        a + dir * (d + 5).clamp(0, total).toDouble(),
        paint,
      );
    }
  }

  /// [align]: 0 kiri, 0.5 tengah, 1 kanan.
  void _label(Canvas canvas, String text, Offset at, double align) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: const TextStyle(
          fontFamily: 'Nunito',
          fontSize: 14,
          fontWeight: FontWeight.w800,
          color: AppColors.ink,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(
      canvas,
      at - Offset(painter.width * align, painter.height / 2),
    );
    painter.dispose();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
