import 'package:flutter/material.dart';
import 'dart:ui' as ui;

class FootPainter extends CustomPainter {
  final List<Offset> sensorPositions;
  final List<double> sensorValues;
  final Color dotColor;
  final ui.Image? footImage; // إضافة متغير للصورة

  FootPainter({
    required this.sensorPositions,
    required this.sensorValues,
    required this.dotColor,
    this.footImage, // إضافة البارامتر
  });

  @override
  void paint(Canvas canvas, Size size) {
    // رسم صورة القدم إذا كانت متوفرة
    if (footImage != null) {
      final src = Rect.fromLTWH(
        0,
        0,
        footImage!.width.toDouble(),
        footImage!.height.toDouble(),
      );
      final dst = Rect.fromCenter(
        center: Offset(size.width / 2, size.height / 2),
        width: size.width * 0.8,
        height: size.height * 0.8,
      );
      canvas.drawImageRect(footImage!, src, dst, Paint());
    } else {
      // الرسم البياني الاحتياطي إذا لم توجد صورة
      final footPaint = Paint()
        ..color = Colors.grey[300]!
        ..style = PaintingStyle.fill;

      final footPath = Path()
        ..addOval(
          Rect.fromCircle(
            center: Offset(size.width / 2, size.height / 2),
            radius: size.width / 3,
          ),
        );

      canvas.drawPath(footPath, footPaint);
    }

    // رسم النقاط الاستشعارية
    for (int i = 0; i < sensorPositions.length; i++) {
      final position = sensorPositions[i];
      final center = Offset(
        position.dx * size.width,
        position.dy * size.height,
      );
      final radius = 15.0 + (sensorValues[i] / 10);

      final dotPaint = Paint()
        ..color = dotColor
        ..style = PaintingStyle.fill;

      canvas.drawCircle(center, radius, dotPaint);

      // رسم رقم المستشعر
      final textPainter = TextPainter(
        text: TextSpan(
          text: '${i + 1}',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      textPainter.paint(canvas, Offset(center.dx - 5, center.dy - 6));
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => true;
}
