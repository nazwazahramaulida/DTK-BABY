import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/format.dart';
import '../data/models.dart';
import '../theme.dart';

/// Grafik bilirubin menurut umur bayi. TcB/TSB dihubungkan garis; hasil
/// kamera hanya titik karena tidak setara dengan pemeriksaan.
class BiliChart extends StatelessWidget {
  const BiliChart({super.key, required this.exams, required this.baby});

  /// Harus sudah urut menurut waktu.
  final List<Exam> exams;
  final Baby baby;

  @override
  Widget build(BuildContext context) {
    final points = [
      for (final e in exams) (e, baby.ageHoursAt(e.time).toDouble()),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text.rich(
          TextSpan(
            text: 'Bilirubin menurut umur bayi ',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
            children: [
              TextSpan(
                text: '(mg/dL)',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColors.muted,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Semantics(
          image: true,
          label: [
            'Grafik bilirubin',
            for (final (e, age) in points)
              '${e.type.label} ${formatMgDl(e.mgDl)} pada umur ${age.round()} jam',
          ].join(', '),
          child: SizedBox(
            height: 168,
            width: double.infinity,
            child: CustomPaint(painter: _ChartPainter(points)),
          ),
        ),
        const SizedBox(height: 8),
        const Wrap(
          spacing: 18,
          runSpacing: 4,
          children: [
            _Legend('TcB/TSB dari nakes', filled: true),
            _Legend('Cek kamera', filled: false),
          ],
        ),
      ],
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend(this.text, {required this.filled});
  final String text;
  final bool filled;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 12,
        height: 12,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: filled ? AppColors.pink : Colors.white,
          border: filled
              ? null
              : Border.all(color: AppColors.cameraDot, width: 3),
        ),
      ),
      const SizedBox(width: 6),
      Text(text, style: AppText.small.copyWith(fontSize: 13)),
    ],
  );
}

class _ChartPainter extends CustomPainter {
  _ChartPainter(this.points);
  final List<(Exam, double)> points;

  @override
  void paint(Canvas canvas, Size size) {
    const left = 28.0, right = 14.0, top = 14.0, bottom = 28.0;
    final plotW = size.width - left - right;
    final plotH = size.height - top - bottom;

    final maxAge = points.fold(72.0, (m, p) => math.max(m, p.$2));
    final maxX = (maxAge / 24).ceil() * 24.0;
    final maxValue = points.fold(15.0, (m, p) => math.max(m, p.$1.mgDl));
    final maxY = (maxValue / 5).ceil() * 5.0;
    double x(double age) => left + age / maxX * plotW;
    double y(double v) => top + (1 - v / maxY) * plotH;

    final grid = Paint()
      ..color = AppColors.line
      ..strokeWidth = 1.5;
    final stepY = maxY > 20 ? 10.0 : 5.0;
    for (var v = 0.0; v <= maxY; v += stepY) {
      canvas.drawLine(Offset(left, y(v)), Offset(size.width, y(v)), grid);
      _text(canvas, v.toStringAsFixed(0), Offset(left - 8, y(v)), 1);
    }

    // Paling banyak 4 label umur supaya tidak bertumpuk.
    final stepX = (maxX / 24 / 3).ceil() * 24.0;
    for (var h = 0.0; h <= maxX; h += stepX) {
      final last = h + stepX > maxX;
      _text(
        canvas,
        h == 0 || last ? '${h.round()} jam' : '${h.round()}',
        Offset(last ? math.min(x(h) + 12, size.width) : x(h), size.height - 9),
        h == 0 ? 0 : (last ? 1 : 0.5),
      );
    }

    final lab = [
      for (final (e, age) in points)
        if (e.type.isLab) Offset(x(age), y(e.mgDl)),
    ];
    final line = Paint()
      ..color = AppColors.pink
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    for (var i = 1; i < lab.length; i++) {
      canvas.drawLine(lab[i - 1], lab[i], line);
    }

    for (final (e, age) in points) {
      final at = Offset(x(age), y(e.mgDl));
      if (e.type.isLab) {
        canvas.drawCircle(at, 6, Paint()..color = AppColors.pink);
      } else {
        canvas.drawCircle(at, 6.5, Paint()..color = Colors.white);
        canvas.drawCircle(
          at,
          6,
          Paint()
            ..color = AppColors.cameraDot
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3,
        );
      }
    }

    // Angka hanya kalau titiknya sedikit; daftar di bawah grafik memuat semua.
    if (points.length <= 5) {
      for (final (e, age) in points) {
        final at = Offset(x(age), y(e.mgDl));
        _text(
          canvas,
          formatMgDl(e.mgDl),
          e.type.isLab ? at + const Offset(0, -17) : at + const Offset(0, 17),
          0.5,
          strong: true,
        );
      }
    }
  }

  void _text(
    Canvas canvas,
    String text,
    Offset at,
    double align, {
    bool strong = false,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontFamily: 'Nunito',
          fontSize: strong ? 13 : 12,
          fontWeight: strong ? FontWeight.w800 : FontWeight.w700,
          color: strong ? AppColors.ink : AppColors.muted,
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
  bool shouldRepaint(covariant _ChartPainter old) => old.points != points;
}
