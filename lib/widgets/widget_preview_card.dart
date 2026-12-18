import 'package:flutter/material.dart';

import '../models/gita_models.dart';
import '../services/gita_controller.dart';

/// Live visual preview of the Duolingo-inspired Bhagavad Gita Streak + Shlok
/// Home Screen Widget featuring Little Krishna and the live daily streak score.
class WidgetPreviewCard extends StatelessWidget {
  const WidgetPreviewCard({
    super.key,
    required this.controller,
    this.shlokOverride,
  });

  final GitaController controller;
  final GitaShlok? shlokOverride;

  @override
  Widget build(BuildContext context) {
    final p = controller.palette;
    final shlok = shlokOverride ?? controller.widgetShlok;
    final translation = controller.translationFor(shlok);
    final streak = controller.streakCount < 1 ? 1 : controller.streakCount;
    const flameAmber = Color(0xFFF59E0B);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [p.bgTop, p.bgMiddle],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: p.accent.withValues(alpha: 0.36),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: p.isDark ? 0.28 : 0.08),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Habit Bar: Little Krishna Mascot + Streak Flame Pill + BG Badge + Next
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: p.accent.withValues(alpha: 0.14),
                  border: Border.all(
                    color: p.accent.withValues(alpha: 0.35),
                    width: 1,
                  ),
                ),
                child: Image.asset(
                  'assets/images/little_krishna_widget_avatar.png',
                  fit: BoxFit.contain,
                  filterQuality: FilterQuality.high,
                ),
              ),
              const SizedBox(width: 9),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: flameAmber.withValues(alpha: p.isDark ? 0.18 : 0.14),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: flameAmber.withValues(alpha: 0.45),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.local_fire_department_rounded,
                      size: 15,
                      color: flameAmber,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      '$streak',
                      style: TextStyle(
                        color: p.isDark
                            ? const Color(0xFFFDE68A)
                            : const Color(0xFFB45309),
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 7),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  color: p.accentSoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'BG ${shlok.id}',
                  style: TextStyle(
                    color: p.accent,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
              const Spacer(),
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: p.accent.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.arrow_forward_rounded,
                  size: 16,
                  color: p.accent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            translation,
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: p.textPrimary,
              fontSize: 14,
              height: 1.46,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(
                  controller.chapterTitleFor(shlok.chapter),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: p.textMuted,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                controller.strings.widgetTapNextHint,
                style: TextStyle(
                  color: p.accent.withValues(alpha: 0.88),
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
