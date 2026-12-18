import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/gita_models.dart';
import '../services/direct_share_service.dart';
import '../services/gita_controller.dart';
import '../widgets/ambient_canvas.dart';
import '../widgets/shlok_video_sheet.dart';

/// Focused, zero-clutter Deeper Insight Reader:
/// - No redundant Meaning / Sanskrit / Compare tabs (already on the Home screen)
/// - No transliteration
/// - Presents a clear "In Simple Words" interpretation + a relatable "Short Story"
///   + a 1-line "Today's Takeaway" in the user's chosen language, with instant A-/A+ controls.
Future<void> openDetailedShlokScreen(
  BuildContext context,
  GitaController controller,
  GitaShlok shlok,
) {
  return Navigator.of(context).push<void>(
    MaterialPageRoute(
      builder: (_) => DetailedShlokScreen(
        controller: controller,
        initialShlok: shlok,
      ),
    ),
  );
}

class DetailedShlokScreen extends StatefulWidget {
  const DetailedShlokScreen({
    super.key,
    required this.controller,
    required this.initialShlok,
  });

  final GitaController controller;
  final GitaShlok initialShlok;

  @override
  State<DetailedShlokScreen> createState() => _DetailedShlokScreenState();
}

class _DetailedShlokScreenState extends State<DetailedShlokScreen> {
  late GitaShlok _shlok;

  @override
  void initState() {
    super.initState();
    _shlok = widget.initialShlok;
  }

  void _navigateTo(GitaShlok target) {
    HapticFeedback.selectionClick();
    setState(() => _shlok = target);
    widget.controller.jumpToShlok(target.id);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final c = widget.controller;
        final p = c.palette;
        final s = c.strings;
        final scale = c.insightFontScale;
        final isSaved = c.isBookmarked(_shlok.id);
        final hasVideo = c.hasVideoFor(_shlok);
        final prev = c.previousSequentialShlok(_shlok);
        final next = c.nextSequentialShlok(_shlok);
        final insight = c.deepInsightFor(_shlok);

        return Scaffold(
          body: AmbientCanvas(
            palette: p,
            chapterSeed: _shlok.chapter,
            child: SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 680),
                  child: Column(
                    children: [
                      // Accessible Top Bar: Back + BG ID + A- / A+ + Bookmark
                      Padding(
                        padding: const EdgeInsets.fromLTRB(10, 8, 12, 8),
                        child: Row(
                          children: [
                            IconButton(
                              tooltip: 'Back',
                              onPressed: () => Navigator.of(context).pop(),
                              icon: Icon(
                                Icons.arrow_back_ios_new_rounded,
                                color: p.textPrimary,
                                size: 20,
                              ),
                              constraints: const BoxConstraints(
                                minWidth: 48,
                                minHeight: 48,
                              ),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'BG ${_shlok.id} · ${s.deeperInsight}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: p.accent,
                                      fontSize: 15.5,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  Text(
                                    c.chapterTitleFor(_shlok.chapter),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: p.textMuted,
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            _FontStepButton(
                              label: 'A−',
                              tooltip: 'Decrease text size',
                              surface: p.surface,
                              border: p.surfaceBorder,
                              color: scale <= 0.66
                                  ? p.textMuted.withValues(alpha: 0.45)
                                  : p.textPrimary,
                              onTap: () {
                                HapticFeedback.selectionClick();
                                c.stepInsightFontScale(-0.08);
                              },
                            ),
                            const SizedBox(width: 6),
                            _FontStepButton(
                              label: 'A+',
                              tooltip: 'Increase text size',
                              surface: p.surface,
                              border: p.surfaceBorder,
                              color: scale >= 1.44
                                  ? p.textMuted.withValues(alpha: 0.45)
                                  : p.textPrimary,
                              onTap: () {
                                HapticFeedback.selectionClick();
                                c.stepInsightFontScale(0.08);
                              },
                            ),
                            const SizedBox(width: 4),
                            IconButton(
                              tooltip: isSaved ? s.actionSaved : s.actionSave,
                              onPressed: () {
                                HapticFeedback.lightImpact();
                                c.toggleBookmark(_shlok.id);
                              },
                              icon: Icon(
                                isSaved
                                    ? Icons.bookmark_rounded
                                    : Icons.bookmark_border_rounded,
                                color: isSaved ? p.accent : p.textPrimary,
                                size: 23,
                              ),
                              constraints: const BoxConstraints(
                                minWidth: 48,
                                minHeight: 48,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Single Focused Scroll: In Simple Words + Short Story + Today's Takeaway
                      Expanded(
                        child: ListView(
                          key: const ValueKey('detailed_shlok_list'),
                          padding: const EdgeInsets.fromLTRB(22, 8, 22, 26),
                          children: [
                            // 1) In Simple Words
                            Row(
                              children: [
                                Icon(
                                  Icons.lightbulb_outline_rounded,
                                  size: 16,
                                  color: p.accent,
                                ),
                                const SizedBox(width: 7),
                                Text(
                                  s.inSimpleWordsHeading,
                                  style: TextStyle(
                                    color: p.accent,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 1.1,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.all(18),
                              decoration: BoxDecoration(
                                color: p.surface,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: p.surfaceBorder),
                              ),
                              child: Text(
                                insight.simpleWords,
                                style: TextStyle(
                                  color: p.textPrimary,
                                  fontSize: 14.5 * scale,
                                  height: 1.58,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),

                            const SizedBox(height: 22),

                            // 2) A Short Story
                            Row(
                              children: [
                                Icon(
                                  Icons.auto_stories_rounded,
                                  size: 16,
                                  color: p.accent,
                                ),
                                const SizedBox(width: 7),
                                Text(
                                  s.shortStoryHeading,
                                  style: TextStyle(
                                    color: p.accent,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 1.1,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.all(18),
                              decoration: BoxDecoration(
                                color: p.surface,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: p.surfaceBorder),
                              ),
                              child: Text(
                                insight.shortStory,
                                style: TextStyle(
                                  color: p.textPrimary,
                                  fontSize: 14.5 * scale,
                                  height: 1.60,
                                ),
                              ),
                            ),

                            const SizedBox(height: 20),

                            // 3) Today's Takeaway
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: p.accentSoft,
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: p.accent.withValues(alpha: 0.4),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    s.dailyTakeawayHeading,
                                    style: TextStyle(
                                      color: p.accent,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 1.1,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    insight.lifeTakeaway,
                                    style: TextStyle(
                                      color: p.textPrimary,
                                      fontSize: 13.5 * scale,
                                      height: 1.48,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Sticky Accessible Footer: Prev Shlok | Watch & 1-Tap Share | Next Shlok
                      Container(
                        padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                        decoration: BoxDecoration(
                          color: p.bgTop.withValues(alpha: 0.85),
                          border: Border(
                            top: BorderSide(color: p.surfaceBorder),
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: SizedBox(
                                height: 46,
                                child: OutlinedButton.icon(
                                  onPressed: prev == null
                                      ? null
                                      : () => _navigateTo(prev),
                                  icon: const Icon(
                                    Icons.arrow_back_rounded,
                                    size: 18,
                                  ),
                                  label: Text(
                                    prev == null ? s.prevShlok : prev.id,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: p.textPrimary,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                    ),
                                    side: BorderSide(color: p.surfaceBorder),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            if (hasVideo)
                              IconButton(
                                tooltip: s.actionWatch,
                                onPressed: () =>
                                    showShlokVideoSheet(context, c, _shlok),
                                icon: Icon(
                                  Icons.play_circle_outline_rounded,
                                  color: p.accent,
                                  size: 25,
                                ),
                                constraints: const BoxConstraints(
                                  minWidth: 46,
                                  minHeight: 46,
                                ),
                              ),
                            Builder(
                              builder: (shareCtx) => IconButton(
                                tooltip: s.actionShare,
                                onPressed: () =>
                                    DirectShareService.shareShlokNow(
                                      shareCtx,
                                      c,
                                      _shlok,
                                    ),
                                icon: Icon(
                                  Icons.ios_share_rounded,
                                  color: p.textPrimary,
                                  size: 21,
                                ),
                                constraints: const BoxConstraints(
                                  minWidth: 46,
                                  minHeight: 46,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: SizedBox(
                                height: 46,
                                child: FilledButton.icon(
                                  onPressed: next == null
                                      ? null
                                      : () => _navigateTo(next),
                                  icon: Text(
                                    next == null ? s.nextShlok : next.id,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  label: const Icon(
                                    Icons.arrow_forward_rounded,
                                    size: 18,
                                  ),
                                  style: FilledButton.styleFrom(
                                    backgroundColor: p.accent,
                                    foregroundColor: p.isDark
                                        ? const Color(0xFF140D07)
                                        : Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _FontStepButton extends StatelessWidget {
  const _FontStepButton({
    required this.label,
    required this.tooltip,
    required this.surface,
    required this.border,
    required this.color,
    required this.onTap,
  });

  final String label;
  final String tooltip;
  final Color surface;
  final Color border;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          width: 44,
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: border),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 13.5,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
    );
  }
}
