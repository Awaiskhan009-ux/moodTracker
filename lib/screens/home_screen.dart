import 'package:flutter/material.dart';
import '../models/mood_model.dart';
import '../providers/mood_provider.dart';
import '../widgets/mood_selector.dart';
import '../widgets/timeline_entry_card.dart';
import '../widgets/mood_face_widget.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late MoodProvider _provider;
  MoodType? _justLogged;
  late AnimationController _fadeCtrl;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _provider = MoodProvider();
    _provider.addListener(_refresh);

    _fadeCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 500));
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeInOut);
    _fadeCtrl.forward();
  }

  void _refresh() => setState(() {});

  @override
  void dispose() {
    _provider.removeListener(_refresh);
    _provider.dispose();
    _fadeCtrl.dispose();
    super.dispose();
  }

  Future<void> _logMood(MoodType mood) async {
    await _provider.addEntry(mood);
    setState(() => _justLogged = mood);
    await Future.delayed(const Duration(seconds: 2));
    if (mounted) setState(() => _justLogged = null);
  }

  @override
  Widget build(BuildContext context) {
    final entries = _provider.recentEntries;
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: const Color(0xFF0D0D1A),
      body: FadeTransition(
        opacity: _fadeAnim,
        child: Stack(
          children: [
            // Background decorative blobs
            _buildBackground(size),

            SafeArea(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const SizedBox(height: 40),

                      // ── Header ──────────────────────────
                      _buildHeader(),

                      const SizedBox(height: 48),

                      // ── Mood Selector ────────────────────
                      MoodSelector(onMoodSelected: _logMood),

                      const SizedBox(height: 32),

                      // ── Success feedback ─────────────────
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 400),
                        child: _justLogged != null
                            ? _buildSuccessBanner(_justLogged!)
                            : const SizedBox(height: 48),
                      ),

                      const SizedBox(height: 32),

                      // ── Timeline ─────────────────────────
                      if (entries.isNotEmpty) ...[
                        _buildTimelineHeader(entries.length),
                        const SizedBox(height: 16),
                        _buildTimeline(entries),
                        const SizedBox(height: 48),
                      ] else ...[
                        _buildEmptyState(),
                        const SizedBox(height: 48),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBackground(Size size) {
    return Positioned.fill(
      child: CustomPaint(painter: _BackgroundPainter()),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        Text(
          'MOOD',
          style: TextStyle(
            fontSize: 13,
            letterSpacing: 8,
            color: Colors.white.withOpacity(0.3),
            fontWeight: FontWeight.w300,
          ),
        ),
        const SizedBox(height: 4),
        ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            colors: [Color(0xFFB388FF), Color(0xFF64B5F6)],
          ).createShader(bounds),
          child: const Text(
            'tracker',
            style: TextStyle(
              fontSize: 42,
              fontWeight: FontWeight.w700,
              color: Colors.white,
              height: 1.0,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Tap a face to log how you feel right now.',
          style: TextStyle(
            fontSize: 13,
            color: Colors.white.withOpacity(0.4),
            letterSpacing: 0.4,
          ),
        ),
      ],
    );
  }

  Widget _buildSuccessBanner(MoodType mood) {
    return Container(
      key: ValueKey(mood),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            mood.color.withOpacity(0.25),
            mood.color.withOpacity(0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: mood.color.withOpacity(0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          MoodFaceWidget(mood: mood, size: 36, animating: true),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Feeling ${mood.label.toLowerCase()} logged!',
                style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 14),
              ),
              Text(
                'Your mood has been saved.',
                style: TextStyle(
                    color: Colors.white.withOpacity(0.5), fontSize: 11),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineHeader(int count) {
    return Row(
      children: [
        Container(
          width: 3,
          height: 18,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFB388FF), Color(0xFF64B5F6)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          'Last ${count == 1 ? '1 entry' : '$count entries'}',
          style: TextStyle(
            color: Colors.white.withOpacity(0.75),
            fontSize: 15,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          '(tap to animate)',
          style: TextStyle(
            color: Colors.white.withOpacity(0.3),
            fontSize: 11,
          ),
        ),
      ],
    );
  }

  Widget _buildTimeline(List<MoodEntry> entries) {
    return SizedBox(
      height: 175,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: entries.length,
        itemBuilder: (_, i) => TimelineEntryCard(entry: entries[i]),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withOpacity(0.04),
              border: Border.all(
                  color: Colors.white.withOpacity(0.08), width: 1.5),
            ),
            child: Icon(Icons.timeline_rounded,
                size: 36, color: Colors.white.withOpacity(0.2)),
          ),
          const SizedBox(height: 16),
          Text(
            'No entries yet.\nLog your first mood above!',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white.withOpacity(0.3),
              fontSize: 14,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }
}

/// Subtle ambient background with gradient blobs
class _BackgroundPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p1 = Paint()
      ..color = const Color(0xFF6C63FF).withOpacity(0.08)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 80);
    canvas.drawCircle(Offset(size.width * 0.15, size.height * 0.1),
        size.width * 0.4, p1);

    final p2 = Paint()
      ..color = const Color(0xFF64B5F6).withOpacity(0.06)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 100);
    canvas.drawCircle(Offset(size.width * 0.85, size.height * 0.55),
        size.width * 0.45, p2);
  }

  @override
  bool shouldRepaint(_) => false;
}
