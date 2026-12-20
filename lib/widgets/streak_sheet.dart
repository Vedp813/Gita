import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/gita_controller.dart';
import 'completion_badge_screen.dart';

/// Calm, guilt-free Daily Open Streak Sanctuary showing a 7-day golden rhythm
/// alongside current streak, best streak, and total days opened.
Future<void> showStreakSheet(
  BuildContext context,
  GitaController controller,
) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    constraints: const BoxConstraints(maxWidth: 520),
    builder: (ctx) => _StreakSheet(controller: controller),
  );
}

class _StreakSheet extends StatelessWidget {
  const _StreakSheet({required this.controller});

  final GitaController controller;

  static const _weekdayShort = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  @override
  Widget build(BuildContext context) {
    final p = controller.palette;
    final s = controller.strings;
    final days = controller.last7DaysRhythm;

    return Container(
      decoration: BoxDecoration(
        color: p.bgMiddle,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        border: Border.all(color: p.surfaceBorder),
      ),
      padding: EdgeInsets.fromLTRB(
        22,
        12,
        22,
        MediaQuery.of(context).padding.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: p.textMuted.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(
                  s.dailyStreak,
                  style: TextStyle(
                    color: p.textPrimary,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Close',
                onPressed: () => Navigator.of(context).pop(),
                icon: Icon(Icons.close_rounded, color: p.textMuted, size: 22),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Hero Little Krishna mascot + streak emblem
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                'assets/images/little_krishna_mascot.png',
                width: 96,
                height: 96,
                fit: BoxFit.contain,
                filterQuality: FilterQuality.high,
              ),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: p.accentSoft,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: p.accent.withValues(alpha: 0.55),
                    width: 1.5,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.local_fire_department_rounded,
                      color: p.accent,
                      size: 28,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${controller.streakCount}',
                      style: TextStyle(
                        color: p.textPrimary,
                        fontSize: 26,
                        fontWeight: FontWeight.w900,
                        height: 1.0,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            '${controller.streakCount} ${s.daysStreakSuffix}',
            style: TextStyle(
              color: p.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            s.streakQuote,
            textAlign: TextAlign.center,
            style: TextStyle(color: p.textMuted, fontSize: 13.5),
          ),

          const SizedBox(height: 22),

          // 7-day calm rhythm strip
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
            decoration: BoxDecoration(
              color: p.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: p.surfaceBorder),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List.generate(days.length, (i) {
                final item = days[i];
                final isToday = i == days.length - 1;
                final dayLetter = _weekdayShort[item.date.weekday - 1];
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 240),
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: item.opened
                            ? p.accent
                            : p.bgBottom.withValues(alpha: 0.4),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isToday
                              ? p.accent
                              : item.opened
                                  ? p.accent
                                  : p.surfaceBorder,
                          width: isToday ? 2.0 : 1.0,
                        ),
                      ),
                      child: Center(
                        child: item.opened
                            ? Icon(
                                Icons.check_rounded,
                                size: 17,
                                color: p.isDark
                                    ? const Color(0xFF140D07)
                                    : Colors.white,
                              )
                            : Text(
                                '${item.date.day}',
                                style: TextStyle(
                                  color: p.textMuted,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      dayLetter,
                      style: TextStyle(
                        color: isToday ? p.accent : p.textMuted,
                        fontSize: 11.5,
                        fontWeight:
                            isToday ? FontWeight.w800 : FontWeight.w600,
                      ),
                    ),
                  ],
                );
              }),
            ),
          ),

          const SizedBox(height: 14),

          // 3 calm metric tiles
          Row(
            children: [
              Expanded(
                child: _MetricTile(
                  value: '${controller.longestStreak}d',
                  label: s.bestStreak,
                  surface: p.surface,
                  border: p.surfaceBorder,
                  primary: p.textPrimary,
                  muted: p.textMuted,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _MetricTile(
                  value: '${controller.totalDaysOpened}',
                  label: s.totalDays,
                  surface: p.surface,
                  border: p.surfaceBorder,
                  primary: p.textPrimary,
                  muted: p.textMuted,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _MetricTile(
                  value: '${controller.todayReadCount}',
                  label: s.readToday,
                  surface: p.surface,
                  border: p.surfaceBorder,
                  primary: p.textPrimary,
                  muted: p.textMuted,
                ),
              ),
            ],
          ),

          if (controller.isAllChaptersCompleted) ...[
            const SizedBox(height: 14),
            InkWell(
              key: const ValueKey('streak_sheet_completion_badge_tile'),
              borderRadius: BorderRadius.circular(18),
              onTap: () {
                HapticFeedback.selectionClick();
                Navigator.of(context).pop();
                showCompletionBadgeScreen(context, controller);
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: p.accentSoft,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: p.accent.withValues(alpha: 0.65)),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.workspace_premium_rounded,
                      color: p.accent,
                      size: 22,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        s.completionBadgeBannerTitle,
                        style: TextStyle(
                          color: p.textPrimary,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.chevron_right_rounded,
                      color: p.accent,
                      size: 20,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.value,
    required this.label,
    required this.surface,
    required this.border,
    required this.primary,
    required this.muted,
  });

  final String value;
  final String label;
  final Color surface;
  final Color border;
  final Color primary;
  final Color muted;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              color: primary,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: muted,
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
