import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/mood_model.dart';
import 'mood_face_widget.dart';

class TimelineEntryCard extends StatefulWidget {
  final MoodEntry entry;

  const TimelineEntryCard({super.key, required this.entry});

  @override
  State<TimelineEntryCard> createState() => _TimelineEntryCardState();
}

class _TimelineEntryCardState extends State<TimelineEntryCard> {
  bool _isAnimating = false;

  void _triggerAnimation() {
    setState(() => _isAnimating = true);
    Future.delayed(const Duration(milliseconds: 700), () {
      if (mounted) setState(() => _isAnimating = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final mood = widget.entry.mood;
    final color = mood.color;
    final dateStr = DateFormat('MMM d').format(widget.entry.timestamp);
    final timeStr = DateFormat('h:mm a').format(widget.entry.timestamp);

    return GestureDetector(
      onTap: _triggerAnimation,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 110,
        margin: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              color.withOpacity(0.18),
              color.withOpacity(0.08),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withOpacity(0.45), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.2),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(height: 10),
            // Color accent bar at top
            Container(
              width: 40,
              height: 3,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 10),
            // The drawn face
            MoodFaceWidget(
              mood: mood,
              size: 58,
              animating: _isAnimating,
            ),
            const SizedBox(height: 8),
            // Mood label
            Text(
              mood.label,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w700,
                fontSize: 11,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 4),
            // Date
            Text(
              dateStr,
              style: TextStyle(
                color: Colors.white.withOpacity(0.7),
                fontSize: 10,
                fontWeight: FontWeight.w500,
              ),
            ),
            Text(
              timeStr,
              style: TextStyle(
                color: Colors.white.withOpacity(0.4),
                fontSize: 9,
              ),
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }
}
