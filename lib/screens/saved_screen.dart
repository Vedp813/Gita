import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/gita_controller.dart';
import '../widgets/ambient_canvas.dart';

/// Shows today's dedicated Daily Shlok, reading streak stats, and bookmarked shloks.
class SavedScreen extends StatelessWidget {
  const SavedScreen({
    super.key,
    required this.controller,
    required this.onSelectShlok,
  });

  final GitaController controller;
  final ValueChanged<String> onSelectShlok;

  @override
  Widget build(BuildContext context) {
    final p = controller.palette;
    final daily = controller.dailyShlok;
    final saved = controller.bookmarkedShloks;

    return AmbientCanvas(
      palette: p,
      chapterSeed: 6,
      child: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: ListView(
          padding: EdgeInsets.fromLTRB(
            20,
            14,
            20,
            MediaQuery.of(context).padding.bottom + 100,
          ),
          children: [
            Text(
              'Sanctuary',
              style: TextStyle(
                color: p.textPrimary,
                fontSize: 28,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.6,
              ),
            ),
            const SizedBox(height: 16),

            // Stats row
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    icon: Icons.local_fire_department_rounded,
                    value: '${controller.streakCount}d',
                    label: 'Daily Streak',
                    accent: p.accent,
                    surface: p.surface,
                    border: p.surfaceBorder,
                    textPrimary: p.textPrimary,
                    textMuted: p.textMuted,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _StatCard(
                    icon: Icons.visibility_rounded,
                    value: '${controller.todayReadCount}',
                    label: 'Read Today',
                    accent: p.accent,
                    surface: p.surface,
                    border: p.surfaceBorder,
                    textPrimary: p.textPrimary,
                    textMuted: p.textMuted,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _StatCard(
                    icon: Icons.favorite_rounded,
                    value: '${saved.length}',
                    label: 'Saved',
                    accent: p.accent,
                    surface: p.surface,
                    border: p.surfaceBorder,
                    textPrimary: p.textPrimary,
                    textMuted: p.textMuted,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 22),

            // Today's Daily Shlok Card
            Text(
              "TODAY'S SHLOK",
              style: TextStyle(
                color: p.accent,
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.3,
              ),
            ),
            const SizedBox(height: 10),
            GestureDetector(
              onTap: () {
                HapticFeedback.lightImpact();
                onSelectShlok(daily.id);
              },
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: p.accentSoft,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: p.accent.withValues(alpha: 0.4),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'BG ${daily.id} · ${controller.chapterTitleFor(daily.chapter)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: p.accent,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(
                          Icons.arrow_outward_rounded,
                          size: 16,
                          color: p.accent,
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      controller.translationFor(daily),
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: p.textPrimary,
                        fontSize: 15.5,
                        height: 1.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 26),

            // Saved Bookmarks
            Text(
              'SAVED SHLOKS',
              style: TextStyle(
                color: p.textMuted,
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.3,
              ),
            ),
            const SizedBox(height: 10),

            if (saved.isEmpty)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 34,
                ),
                decoration: BoxDecoration(
                  color: p.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: p.surfaceBorder),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.favorite_border_rounded,
                      size: 32,
                      color: p.textMuted,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'No saved shloks yet',
                      style: TextStyle(
                        color: p.textPrimary,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Double-tap any shlok in the feed or tap the heart icon to save it here.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: p.textMuted,
                        fontSize: 13,
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              )
            else
              ...saved.map((shlok) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: GestureDetector(
                    onTap: () {
                      HapticFeedback.lightImpact();
                      onSelectShlok(shlok.id);
                    },
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: p.surface,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: p.surfaceBorder),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'BG ${shlok.id} · ${controller.chapterTitleFor(shlok.chapter)}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: p.accent,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              GestureDetector(
                                onTap: () {
                                  HapticFeedback.selectionClick();
                                  controller.toggleBookmark(shlok.id);
                                },
                                child: Icon(
                                  Icons.favorite_rounded,
                                  size: 18,
                                  color: p.accent,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            controller.translationFor(shlok),
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: p.textPrimary,
                              fontSize: 14.5,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
          ],
        ),
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.value,
    required this.label,
    required this.accent,
    required this.surface,
    required this.border,
    required this.textPrimary,
    required this.textMuted,
  });

  final IconData icon;
  final String value;
  final String label;
  final Color accent;
  final Color surface;
  final Color border;
  final Color textPrimary;
  final Color textMuted;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: border),
      ),
      child: Column(
        children: [
          Icon(icon, color: accent, size: 20),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              color: textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: textMuted,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
