import 'dart:ui';
import 'package:flutter/material.dart';

class BrushStroke {
  final List<Offset> points;
  final Color color;
  final double strokeWidth;

  BrushStroke({required this.points, required this.color, required this.strokeWidth});

  BrushStroke copyWith({
    List<Offset>? points,
    Color? color,
    double? strokeWidth,
  }) {
    return BrushStroke(
      points: points ?? this.points,
      color: color ?? this.color,
      strokeWidth: strokeWidth ?? this.strokeWidth,
    );
  }
}

class BrushPainter extends CustomPainter {
  final List<BrushStroke> strokes;

  BrushPainter(this.strokes);

  @override
  void paint(Canvas canvas, Size size) {
    for (final stroke in strokes) {
      final paint = Paint()
        ..color = stroke.color
        ..strokeWidth = stroke.strokeWidth
        ..strokeCap = StrokeCap.round
        ..isAntiAlias = true;

      for (int i = 0; i < stroke.points.length - 1; i++) {
        if (stroke.points[i] != Offset.zero && stroke.points[i + 1] != Offset.zero) {
          canvas.drawLine(stroke.points[i], stroke.points[i + 1], paint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant BrushPainter oldDelegate) => true;
}
