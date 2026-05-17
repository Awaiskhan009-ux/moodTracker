import 'package:flutter/material.dart';
import '../models/mood_model.dart';
import 'mood_face_widget.dart';

class MoodSelector extends StatefulWidget {
  final void Function(MoodType mood) onMoodSelected;

  const MoodSelector({super.key, required this.onMoodSelected});

  @override
  State<MoodSelector> createState() => _MoodSelectorState();
}

class _MoodSelectorState extends State<MoodSelector> {
  MoodType? _hoveredMood;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          'How are you feeling?',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w300,
            color: Colors.white.withOpacity(0.8),
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: MoodType.values.map((mood) {
            final isHovered = _hoveredMood == mood;
            return MouseRegion(
              onEnter: (_) => setState(() => _hoveredMood = mood),
              onExit: (_) => setState(() => _hoveredMood = null),
              child: GestureDetector(
                onTap: () => widget.onMoodSelected(mood),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  curve: Curves.easeOutCubic,
                  margin: const EdgeInsets.symmetric(horizontal: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isHovered
                        ? mood.color.withOpacity(0.2)
                        : Colors.transparent,
                    border: Border.all(
                      color: isHovered
                          ? mood.color.withOpacity(0.8)
                          : Colors.transparent,
                      width: 2,
                    ),
                    boxShadow: isHovered
                        ? [
                            BoxShadow(
                              color: mood.color.withOpacity(0.3),
                              blurRadius: 16,
                              spreadRadius: 2,
                            )
                          ]
                        : [],
                  ),
                  transform: isHovered
                      ? (Matrix4.identity()..scale(1.12))
                      : Matrix4.identity(),
                  child: Column(
                    children: [
                      MoodFaceWidget(
                        mood: mood,
                        size: 64,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        mood.label,
                        style: TextStyle(
                          color: isHovered
                              ? mood.color
                              : Colors.white.withOpacity(0.5),
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
