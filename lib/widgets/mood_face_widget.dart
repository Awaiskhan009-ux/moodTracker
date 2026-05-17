import 'package:flutter/material.dart';
import '../models/mood_model.dart';
import '../painters/mood_face_painter.dart';

/// A simple wrapper that renders a MoodFacePainter inside a sized box.
/// [animating] triggers a pulse animation when true.
class MoodFaceWidget extends StatefulWidget {
  final MoodType mood;
  final double size;
  final bool animating;

  const MoodFaceWidget({
    super.key,
    required this.mood,
    this.size = 80,
    this.animating = false,
  });

  @override
  State<MoodFaceWidget> createState() => _MoodFaceWidgetState();
}

class _MoodFaceWidgetState extends State<MoodFaceWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scale;
  late Animation<double> _glow;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _scale = TweenSequence([
      TweenSequenceItem(
          tween: Tween(begin: 1.0, end: 1.25)
              .chain(CurveTween(curve: Curves.easeOut)),
          weight: 40),
      TweenSequenceItem(
          tween: Tween(begin: 1.25, end: 1.0)
              .chain(CurveTween(curve: Curves.elasticOut)),
          weight: 60),
    ]).animate(_controller);

    _glow = Tween(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    if (widget.animating) {
      _controller.forward(from: 0);
    }
  }

  @override
  void didUpdateWidget(MoodFaceWidget old) {
    super.didUpdateWidget(old);
    if (widget.animating && !old.animating) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Transform.scale(
          scale: _scale.value,
          child: CustomPaint(
            painter: MoodFacePainter(
              mood: widget.mood,
              color: widget.mood.color,
              animationValue: _glow.value,
            ),
            size: Size(widget.size, widget.size),
          ),
        );
      },
    );
  }
}
