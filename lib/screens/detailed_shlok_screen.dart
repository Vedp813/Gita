import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/gita_models.dart';
import '../services/gita_controller.dart';
import '../widgets/ambient_canvas.dart';
import '../widgets/language_picker_sheet.dart';
import '../widgets/share_card_sheet.dart';
import '../widgets/shlok_video_sheet.dart';

/// Accessibility-first full-screen Detailed Verse Reader designed for both
/// 60+ readers (large 48dp+ controls, instant A-/A+ buttons, segmented calm sections,
/// linear Previous/Next verse buttons) and curious younger learners (side-by-side
/// language comparison, native commentary, video watch).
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
  int _selectedTab = 0; // 0 = Meaning, 1 = Sanskrit, 2 = Compare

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
        final scale = c.fontScale;
        final isSaved = c.isBookmarked(_shlok.id);
        final prev = c.previousSequentialShlok(_shlok);
        final next = c.nextSequentialShlok(_shlok);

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
                      // Accessible Top Bar: Back + BG ID + A- / A+ + Bookmark + Share
                      Padding(
                        padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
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
                                    'BG ${_shlok.id}',
                                    style: TextStyle(
                                      color: p.accent,
                                      fontSize: 16,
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
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            // Instant A- / A+ Accessibility Controls
                            _FontStepButton(
                              label: 'A−',
                              tooltip: 'Decrease text size',
                              surface: p.surface,
                              border: p.surfaceBorder,
                              color: p.textPrimary,
                              onTap: () {
                                HapticFeedback.selectionClick();
                                c.stepFontScale(-0.08);
                              },
                            ),
                            const SizedBox(width: 6),
                            _FontStepButton(
                              label: 'A+',
                              tooltip: 'Increase text size',
                              surface: p.surface,
                              border: p.surfaceBorder,
                              color: p.textPrimary,
                              onTap: () {
                                HapticFeedback.selectionClick();
                                c.stepFontScale(0.08);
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
                                size: 24,
                              ),
                              constraints: const BoxConstraints(
                                minWidth: 48,
                                minHeight: 48,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Calm 3-Tab Segmented Control (Low cognitive load)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: p.surface,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: p.surfaceBorder),
                          ),
                          child: Row(
                            children: [
                              _SegmentTab(
                                label: s.tabMeaning,
                                selected: _selectedTab == 0,
                                accent: p.accent,
                                isDark: p.isDark,
                                muted: p.textSecondary,
                                onTap: () => setState(() => _selectedTab = 0),
                              ),
                              _SegmentTab(
                                label: s.tabSanskrit,
                                selected: _selectedTab == 1,
                                accent: p.accent,
                                isDark: p.isDark,
                                muted: p.textSecondary,
                                onTap: () => setState(() => _selectedTab = 1),
                              ),
                              _SegmentTab(
                                label: s.tabCompare,
                                selected: _selectedTab == 2,
                                accent: p.accent,
                                isDark: p.isDark,
                                muted: p.textSecondary,
                                onTap: () => setState(() => _selectedTab = 2),
                              ),
                            ],
                          ),
                        ),
                      ),

                      // Active Tab Content (generous whitespace & high contrast)
                      Expanded(
                        child: ListView(
                          key: const ValueKey('detailed_shlok_list'),
                          padding: const EdgeInsets.fromLTRB(22, 6, 22, 24),
                          children: [
                            if (_selectedTab == 0)
                              ..._buildMeaningTab(c, scale)
                            else if (_selectedTab == 1)
                              ..._buildSanskritTab(c, scale)
                            else
                              ..._buildCompareTab(c, scale),
                          ],
                        ),
                      ),

                      // Sticky Accessible Footer: Prev Shlok | Watch & Share | Next Shlok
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
                                height: 48,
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
                            IconButton(
                              tooltip: s.actionWatch,
                              onPressed: () =>
                                  showShlokVideoSheet(context, c, _shlok),
                              icon: Icon(
                                Icons.play_circle_outline_rounded,
                                color: p.accent,
                                size: 26,
                              ),
                              constraints: const BoxConstraints(
                                minWidth: 48,
                                minHeight: 48,
                              ),
                            ),
                            IconButton(
                              tooltip: s.actionShare,
                              onPressed: () =>
                                  showShareCardSheet(context, c, _shlok),
                              icon: Icon(
                                Icons.ios_share_rounded,
                                color: p.textPrimary,
                                size: 22,
                              ),
                              constraints: const BoxConstraints(
                                minWidth: 48,
                                minHeight: 48,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: SizedBox(
                                height: 48,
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

  List<Widget> _buildMeaningTab(GitaController c, double scale) {
    final p = c.palette;
    final s = c.strings;
    final commentary = c.commentaryFor(_shlok);
    final chapterSummary = c.chapterSummaryFor(_shlok.chapter);

    return [
      // Speaker + Language pill
      Row(
        children: [
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
              decoration: BoxDecoration(
                color: p.accentSoft,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${_shlok.speakerLabel(c.language)} · ${c.language.nativeName}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: p.accent,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
      const SizedBox(height: 18),

      // Large, high-contrast translation in the user's selected language
      Text(
        c.translationFor(_shlok),
        style: TextStyle(
          color: p.textPrimary,
          fontSize: 21 * scale,
          height: 1.62,
          fontWeight: FontWeight.w500,
        ),
      ),

      // Optional Bookmark Mood Tag quick-picker when bookmarked
      if (c.isBookmarked(_shlok.id)) ...[
        const SizedBox(height: 22),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: BookmarkTag.values.map((tag) {
            final active = c.tagForBookmark(_shlok.id) == tag;
            return ChoiceChip(
              label: Text(tag.displayLabel(c.language)),
              selected: active,
              onSelected: (_) {
                HapticFeedback.selectionClick();
                c.setBookmarkTag(_shlok.id, active ? null : tag);
              },
              selectedColor: p.accentSoft,
              backgroundColor: p.surface,
              side: BorderSide(color: active ? p.accent : p.surfaceBorder),
              labelStyle: TextStyle(
                color: active ? p.accent : p.textSecondary,
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
              ),
            );
          }).toList(),
        ),
      ],

      // Native-language Deeper Insight (strictly in chosen language, never leaking English!)
      if (commentary != null && commentary.isNotEmpty) ...[
        const SizedBox(height: 26),
        Text(
          s.deeperInsight.toUpperCase(),
          style: TextStyle(
            color: p.accent,
            fontSize: 12,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: p.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: p.surfaceBorder),
          ),
          child: Text(
            commentary,
            style: TextStyle(
              color: p.textPrimary,
              fontSize: 16 * scale,
              height: 1.65,
            ),
          ),
        ),
      ],

      // Localized Chapter Overview (now translated in ALL 9 languages!)
      if (chapterSummary.isNotEmpty) ...[
        const SizedBox(height: 24),
        Text(
          s.chapterContext.toUpperCase(),
          style: TextStyle(
            color: p.textMuted,
            fontSize: 12,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: p.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: p.surfaceBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${_shlok.chapter}. ${c.chapterTitleFor(_shlok.chapter)}',
                style: TextStyle(
                  color: p.textPrimary,
                  fontSize: 15.5 * scale,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                chapterSummary,
                style: TextStyle(
                  color: p.textSecondary,
                  fontSize: 15 * scale,
                  height: 1.6,
                ),
              ),
            ],
          ),
        ),
      ],
    ];
  }

  List<Widget> _buildSanskritTab(GitaController c, double scale) {
    final p = c.palette;
    return [
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: p.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: p.surfaceBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'संस्कृतम् · BG ${_shlok.id}',
              style: TextStyle(
                color: p.accent,
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.0,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              _shlok.sanskrit,
              style: TextStyle(
                color: p.sanskritColor,
                fontSize: 21 * scale,
                height: 1.75,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
      if (_shlok.transliteration.isNotEmpty) ...[
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: p.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: p.surfaceBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                c.strings.pronunciationHeading,
                style: TextStyle(
                  color: p.textMuted,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.1,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                _shlok.transliteration,
                style: TextStyle(
                  color: p.textPrimary,
                  fontSize: 16.5 * scale,
                  height: 1.65,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
        ),
      ],
    ];
  }

  List<Widget> _buildCompareTab(GitaController c, double scale) {
    final p = c.palette;
    final secondary = c.secondaryLanguage;

    return [
      // Primary Language Card
      Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: p.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: p.accent.withValues(alpha: 0.45)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    c.language.nativeName,
                    style: TextStyle(
                      color: p.accent,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => showLanguagePickerSheet(context, c),
                  child: Text(
                    c.strings.actionChange,
                    style: TextStyle(
                      color: p.accent,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              c.translationFor(_shlok, c.language),
              style: TextStyle(
                color: p.textPrimary,
                fontSize: 17.5 * scale,
                height: 1.6,
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 14),

      // Second Comparison Language Card
      Container(
        padding: const EdgeInsets.all(18),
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
                    secondary.nativeName,
                    style: TextStyle(
                      color: p.textPrimary,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                TextButton.icon(
                  onPressed: () => showLanguagePickerSheet(
                    context,
                    c,
                    isSecondary: true,
                  ),
                  icon: Icon(
                    Icons.translate_rounded,
                    size: 16,
                    color: p.accent,
                  ),
                  label: Text(
                    c.strings.actionChange,
                    style: TextStyle(
                      color: p.accent,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              c.translationFor(_shlok, secondary),
              style: TextStyle(
                color: p.textSecondary,
                fontSize: 17 * scale,
                height: 1.6,
              ),
            ),
          ],
        ),
      ),
    ];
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

class _SegmentTab extends StatelessWidget {
  const _SegmentTab({
    required this.label,
    required this.selected,
    required this.accent,
    required this.isDark,
    required this.muted,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color accent;
  final bool isDark;
  final Color muted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? accent : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: selected
                  ? (isDark ? const Color(0xFF140D07) : Colors.white)
                  : muted,
              fontSize: 13.5,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
    );
  }
}
