import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/mood_model.dart';

/// Draws a mood face using only Flutter's Canvas drawing primitives.
/// No images, emojis, or icon fonts — pure CustomPainter.
class MoodFacePainter extends CustomPainter {
  final MoodType mood;
  final Color color;
  final double animationValue; // 0.0 → 1.0, used for the "pulse" effect

  MoodFacePainter({
    required this.mood,
    required this.color,
    this.animationValue = 1.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final radius = math.min(cx, cy) * 0.85;

    // --- Glow / shadow ---
    final glowPaint = Paint()
      ..color = color.withOpacity(0.25 * animationValue)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12);
    canvas.drawCircle(Offset(cx, cy), radius * 1.1, glowPaint);

    // --- Face background ---
    final facePaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.3, -0.3),
        colors: [
          color.withOpacity(0.95),
          color.withOpacity(0.6),
        ],
      ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: radius));
    canvas.drawCircle(Offset(cx, cy), radius, facePaint);

    // --- Face border ---
    final borderPaint = Paint()
      ..color = Colors.white.withOpacity(0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawCircle(Offset(cx, cy), radius, borderPaint);

    // --- Draw features based on mood ---
    switch (mood) {
      case MoodType.ecstatic:
        _drawEcstatic(canvas, cx, cy, radius);
        break;
      case MoodType.happy:
        _drawHappy(canvas, cx, cy, radius);
        break;
      case MoodType.neutral:
        _drawNeutral(canvas, cx, cy, radius);
        break;
      case MoodType.sad:
        _drawSad(canvas, cx, cy, radius);
        break;
      case MoodType.awful:
        _drawAwful(canvas, cx, cy, radius);
        break;
    }
  }

  Paint get _featurePaint => Paint()
    ..color = Colors.white.withOpacity(0.95)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2.2
    ..strokeCap = StrokeCap.round;

  Paint get _fillPaint => Paint()
    ..color = Colors.white.withOpacity(0.95)
    ..style = PaintingStyle.fill;

  // ─── ECSTATIC ───────────────────────────────────────────────
  void _drawEcstatic(Canvas c, double cx, double cy, double r) {
    final eyeY = cy - r * 0.22;
    final eyeXOffset = r * 0.32;

    // Arched (closed) happy eyes — drawn as upward arcs
    final eyePaint = _featurePaint..strokeWidth = 2.5;
    for (final sign in [-1.0, 1.0]) {
      final ex = cx + sign * eyeXOffset;
      final eyeRect = Rect.fromCenter(
          center: Offset(ex, eyeY), width: r * 0.32, height: r * 0.22);
      c.drawArc(eyeRect, math.pi, math.pi, false, eyePaint);
    }

    // Big open smile — wide arc going downward
    final mouthRect = Rect.fromCenter(
      center: Offset(cx, cy + r * 0.08),
      width: r * 1.0,
      height: r * 0.7,
    );
    c.drawArc(mouthRect, 0, math.pi, false, _featurePaint..strokeWidth = 2.5);

    // Rosy cheeks
    final cheekPaint = Paint()
      ..color = Colors.white.withOpacity(0.2)
      ..style = PaintingStyle.fill;
    c.drawCircle(Offset(cx - r * 0.5, cy + r * 0.1), r * 0.18, cheekPaint);
    c.drawCircle(Offset(cx + r * 0.5, cy + r * 0.1), r * 0.18, cheekPaint);

    // Star sparkles around face
    _drawSparkle(c, cx + r * 0.9, cy - r * 0.6, r * 0.08);
    _drawSparkle(c, cx - r * 0.85, cy - r * 0.5, r * 0.06);
  }

  void _drawSparkle(Canvas c, double x, double y, double size) {
    final p = Paint()
      ..color = Colors.white.withOpacity(0.8)
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    for (int i = 0; i < 4; i++) {
      final angle = i * math.pi / 2;
      c.drawLine(
        Offset(x + math.cos(angle) * size * 0.3,
            y + math.sin(angle) * size * 0.3),
        Offset(x + math.cos(angle) * size, y + math.sin(angle) * size),
        p,
      );
    }
  }

  // ─── HAPPY ──────────────────────────────────────────────────
  void _drawHappy(Canvas c, double cx, double cy, double r) {
    final eyeY = cy - r * 0.2;
    final eyeXOffset = r * 0.3;
    final eyeRadius = r * 0.07;

    // Simple filled eye circles
    c.drawCircle(Offset(cx - eyeXOffset, eyeY), eyeRadius, _fillPaint);
    c.drawCircle(Offset(cx + eyeXOffset, eyeY), eyeRadius, _fillPaint);

    // Small eyebrow arches (slightly upward)
    final browPaint = _featurePaint..strokeWidth = 2.0;
    for (final sign in [-1.0, 1.0]) {
      final bx = cx + sign * eyeXOffset;
      final browRect = Rect.fromCenter(
          center: Offset(bx, eyeY - r * 0.18),
          width: r * 0.28,
          height: r * 0.12);
      c.drawArc(browRect, math.pi, math.pi, false, browPaint);
    }

    // Moderate smile
    final mouthRect = Rect.fromCenter(
      center: Offset(cx, cy + r * 0.15),
      width: r * 0.75,
      height: r * 0.45,
    );
    c.drawArc(mouthRect, 0, math.pi, false, _featurePaint..strokeWidth = 2.3);
  }

  // ─── NEUTRAL ────────────────────────────────────────────────
  void _drawNeutral(Canvas c, double cx, double cy, double r) {
    final eyeY = cy - r * 0.2;
    final eyeXOffset = r * 0.3;
    final eyeRadius = r * 0.07;

    c.drawCircle(Offset(cx - eyeXOffset, eyeY), eyeRadius, _fillPaint);
    c.drawCircle(Offset(cx + eyeXOffset, eyeY), eyeRadius, _fillPaint);

    // Flat horizontal eyebrows
    final browPaint = _featurePaint..strokeWidth = 2.0;
    for (final sign in [-1.0, 1.0]) {
      c.drawLine(
        Offset(cx + sign * (eyeXOffset - r * 0.12), eyeY - r * 0.17),
        Offset(cx + sign * (eyeXOffset + r * 0.12), eyeY - r * 0.17),
        browPaint,
      );
    }

    // Straight mouth line
    c.drawLine(
      Offset(cx - r * 0.3, cy + r * 0.25),
      Offset(cx + r * 0.3, cy + r * 0.25),
      _featurePaint..strokeWidth = 2.3,
    );
  }

  // ─── SAD ────────────────────────────────────────────────────
  void _drawSad(Canvas c, double cx, double cy, double r) {
    final eyeY = cy - r * 0.2;
    final eyeXOffset = r * 0.3;
    final eyeRadius = r * 0.07;

    c.drawCircle(Offset(cx - eyeXOffset, eyeY), eyeRadius, _fillPaint);
    c.drawCircle(Offset(cx + eyeXOffset, eyeY), eyeRadius, _fillPaint);

    // Downward slanting eyebrows (inner higher, outer lower)
    final browPaint = _featurePaint..strokeWidth = 2.0;
    for (final sign in [-1.0, 1.0]) {
      c.drawLine(
        Offset(cx + sign * (eyeXOffset - r * 0.13), eyeY - r * 0.22),
        Offset(cx + sign * (eyeXOffset + r * 0.13), eyeY - r * 0.13),
        browPaint,
      );
    }

    // Frown — arc curving downward
    final mouthRect = Rect.fromCenter(
      center: Offset(cx, cy + r * 0.52),
      width: r * 0.65,
      height: r * 0.38,
    );
    c.drawArc(mouthRect, math.pi, math.pi, false, _featurePaint..strokeWidth = 2.3);

    // Tear drop on one side
    final tearPath = Path();
    final tx = cx + eyeXOffset + r * 0.05;
    final ty = eyeY + eyeRadius;
    tearPath.moveTo(tx, ty);
    tearPath.quadraticBezierTo(tx + r * 0.08, ty + r * 0.12, tx, ty + r * 0.2);
    tearPath.quadraticBezierTo(tx - r * 0.08, ty + r * 0.12, tx, ty);
    c.drawPath(
      tearPath,
      Paint()
        ..color = Colors.white.withOpacity(0.6)
        ..style = PaintingStyle.fill,
    );
  }

  // ─── AWFUL ──────────────────────────────────────────────────
  void _drawAwful(Canvas c, double cx, double cy, double r) {
    final eyeY = cy - r * 0.2;
    final eyeXOffset = r * 0.3;

    // X-shaped eyes
    final xPaint = _featurePaint..strokeWidth = 2.2;
    for (final sign in [-1.0, 1.0]) {
      final ex = cx + sign * eyeXOffset;
      final d = r * 0.09;
      c.drawLine(Offset(ex - d, eyeY - d), Offset(ex + d, eyeY + d), xPaint);
      c.drawLine(Offset(ex + d, eyeY - d), Offset(ex - d, eyeY + d), xPaint);
    }

    // Heavy V-shaped scowling brows
    final browPaint = _featurePaint..strokeWidth = 2.5;
    for (final sign in [-1.0, 1.0]) {
      final ex = cx + sign * eyeXOffset;
      c.drawLine(
        Offset(ex - r * 0.13, eyeY - r * 0.13),
        Offset(ex + r * 0.13, eyeY - r * 0.24),
        browPaint,
      );
    }

    // Jagged / wavy frown using path
    final mouthPath = Path();
    final mouthY = cy + r * 0.38;
    final mouthStartX = cx - r * 0.35;
    final mouthEndX = cx + r * 0.35;
    mouthPath.moveTo(mouthStartX, mouthY);
    mouthPath.quadraticBezierTo(
        cx - r * 0.17, mouthY + r * 0.18, cx, mouthY);
    mouthPath.quadraticBezierTo(
        cx + r * 0.17, mouthY - r * 0.18, mouthEndX, mouthY);
    c.drawPath(mouthPath, _featurePaint..strokeWidth = 2.3);

    // Sweat drops
    _drawSweatDrop(c, cx - r * 0.7, cy - r * 0.05, r * 0.07);
  }

  void _drawSweatDrop(Canvas c, double x, double y, double size) {
    final path = Path();
    path.moveTo(x, y - size);
    path.quadraticBezierTo(x + size * 0.8, y, x, y + size);
    path.quadraticBezierTo(x - size * 0.8, y, x, y - size);
    c.drawPath(
        path,
        Paint()
          ..color = Colors.white.withOpacity(0.5)
          ..style = PaintingStyle.fill);
  }

  @override
  bool shouldRepaint(MoodFacePainter oldDelegate) {
    return oldDelegate.mood != mood ||
        oldDelegate.animationValue != animationValue;
  }
}
