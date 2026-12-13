import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/gita_models.dart';
import '../services/gita_controller.dart';
import '../widgets/ambient_canvas.dart';
import '../widgets/streak_sheet.dart';
import '../widgets/widget_guide_sheet.dart';
import 'settings_screen.dart';

/// Sanctuary screen:
/// - Quiet ⚙️ Settings button top-right (one single home for Theme, Language & Widget)
/// - Subtle 1-time dismissible Home Screen Widget invite card
/// - Daily Streak summary + Today's Shlok + tag-filterable Bookmarks
class SavedScreen extends StatefulWidget {
  const SavedScreen({
    super.key,
    required this.controller,
    required this.onSelectShlok,
  });

  final GitaController controller;
  final ValueChanged<String> onSelectShlok;

  @override
  State<SavedScreen> createState() => _SavedScreenState();
}

class _SavedScreenState extends State<SavedScreen> {
  BookmarkTag? _selectedTag;

  void _openSettings() {
    HapticFeedback.selectionClick();
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => AnimatedBuilder(
          animation: widget.controller,
          builder: (_, _) => SettingsScreen(controller: widget.controller),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final p = c.palette;
    final s = c.strings;
    final daily = c.dailyShlok;
    final allSaved = c.bookmarkedShloks;
    final filteredSaved = c.bookmarkedShloksForTag(_selectedTag);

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
                12,
                20,
                MediaQuery.of(context).padding.bottom + 100,
              ),
              children: [
                // Header: Sanctuary + quiet Settings gear
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        s.sanctuaryTitle,
                        style: TextStyle(
                          color: p.textPrimary,
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.6,
                        ),
                      ),
                    ),
                    Tooltip(
                      message: 'Settings',
                      child: GestureDetector(
                        onTap: _openSettings,
                        child: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: p.surface,
                            shape: BoxShape.circle,
                            border: Border.all(color: p.surfaceBorder),
                          ),
                          child: Icon(
                            Icons.settings_outlined,
                            color: p.textPrimary,
                            size: 21,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Stats row
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          HapticFeedback.selectionClick();
                          showStreakSheet(context, c);
                        },
                        child: _StatCard(
                          icon: Icons.local_fire_department_rounded,
                          value: '${c.streakCount}d',
                          label: s.dailyStreak,
                          accent: p.accent,
                          surface: p.surface,
                          border: p.accent.withValues(alpha: 0.35),
                          textPrimary: p.textPrimary,
                          textMuted: p.textMuted,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _StatCard(
                        icon: Icons.visibility_rounded,
                        value: '${c.todayReadCount}',
                        label: s.readToday,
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
                        icon: Icons.bookmark_rounded,
                        value: '${allSaved.length}',
                        label: s.navSaved,
                        accent: p.accent,
                        surface: p.surface,
                        border: p.surfaceBorder,
                        textPrimary: p.textPrimary,
                        textMuted: p.textMuted,
                      ),
                    ),
                  ],
                ),

                // Subtle 1-time dismissible Home Screen Widget invite card
                if (!c.widgetTipDismissed) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
                    decoration: BoxDecoration(
                      color: p.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: p.accent.withValues(alpha: 0.32),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: p.accentSoft,
                            borderRadius: BorderRadius.circular(13),
                          ),
                          child: Icon(
                            Icons.widgets_outlined,
                            color: p.accent,
                            size: 21,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                s.widgetInviteTitle,
                                style: TextStyle(
                                  color: p.textPrimary,
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                s.widgetInviteSubtitle,
                                style: TextStyle(
                                  color: p.textMuted,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),
                        TextButton(
                          onPressed: () => showWidgetGuideSheet(context, c),
                          style: TextButton.styleFrom(
                            foregroundColor: p.accent,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            minimumSize: const Size(48, 36),
                          ),
                          child: Text(
                            s.widgetInviteAction,
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Dismiss widget tip',
                          onPressed: () {
                            HapticFeedback.selectionClick();
                            c.dismissWidgetTip();
                          },
                          icon: Icon(
                            Icons.close_rounded,
                            size: 18,
                            color: p.textMuted,
                          ),
                          visualDensity: VisualDensity.compact,
                        ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 22),

                // Today's Daily Shlok Card
                Text(
                  s.todaysShlok.toUpperCase(),
                  style: TextStyle(
                    color: p.accent,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 10),
                GestureDetector(
                  onTap: () {
                    HapticFeedback.lightImpact();
                    widget.onSelectShlok(daily.id);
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
                                'BG ${daily.id} · ${c.chapterTitleFor(daily.chapter)}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: p.accent,
                                  fontSize: 13,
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
                          c.translationFor(daily),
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

                const SizedBox(height: 24),

                // Saved Bookmarks + Frictionless Mood Tag Filter
                Text(
                  s.savedShloksTitle.toUpperCase(),
                  style: TextStyle(
                    color: p.textMuted,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 10),

                if (allSaved.isNotEmpty) ...[
                  SizedBox(
                    height: 44,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        _TagChip(
                          label: '${s.allTags} (${allSaved.length})',
                          selected: _selectedTag == null,
                          accent: p.accent,
                          surface: p.surface,
                          border: p.surfaceBorder,
                          textSecondary: p.textSecondary,
                          onTap: () => setState(() => _selectedTag = null),
                        ),
                        for (final tag in BookmarkTag.values) ...[
                          const SizedBox(width: 8),
                          _TagChip(
                            label: tag.displayLabel(c.language),
                            selected: _selectedTag == tag,
                            accent: p.accent,
                            surface: p.surface,
                            border: p.surfaceBorder,
                            textSecondary: p.textSecondary,
                            onTap: () => setState(() => _selectedTag = tag),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                ],

                if (filteredSaved.isEmpty)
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
                          Icons.bookmark_border_rounded,
                          size: 34,
                          color: p.textMuted,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          _selectedTag == null
                              ? s.noSavedShloks
                              : 'No shloks tagged "${_selectedTag!.displayLabel(c.language)}"',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: p.textPrimary,
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _selectedTag == null
                              ? s.noSavedShloksHint
                              : 'Open any saved shlok to assign a tag, or switch back to All.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: p.textMuted,
                            fontSize: 13.5,
                            height: 1.45,
                          ),
                        ),
                        if (_selectedTag != null) ...[
                          const SizedBox(height: 10),
                          TextButton(
                            onPressed: () =>
                                setState(() => _selectedTag = null),
                            child: Text(
                              '${s.allTags} (${allSaved.length})',
                              style: TextStyle(
                                color: p.accent,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  )
                else
                  ...filteredSaved.map((shlok) {
                    final tag = c.tagForBookmark(shlok.id);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: GestureDetector(
                        onTap: () {
                          HapticFeedback.lightImpact();
                          widget.onSelectShlok(shlok.id);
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
                                      'BG ${shlok.id} · ${c.chapterTitleFor(shlok.chapter)}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: p.accent,
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  if (tag != null) ...[
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: p.accentSoft,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        tag.displayLabel(c.language),
                                        style: TextStyle(
                                          color: p.accent,
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ],
                                  const SizedBox(width: 6),
                                  GestureDetector(
                                    onTap: () {
                                      HapticFeedback.selectionClick();
                                      c.toggleBookmark(shlok.id);
                                    },
                                    child: Padding(
                                      padding: const EdgeInsets.all(4),
                                      child: Icon(
                                        Icons.bookmark_rounded,
                                        size: 20,
                                        color: p.accent,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                c.translationFor(shlok),
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: p.textPrimary,
                                  fontSize: 15,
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

class _TagChip extends StatelessWidget {
  const _TagChip({
    required this.label,
    required this.selected,
    required this.accent,
    required this.surface,
    required this.border,
    required this.textSecondary,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color accent;
  final Color surface;
  final Color border;
  final Color textSecondary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? accent.withValues(alpha: 0.18) : surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: selected ? accent : border),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: selected ? accent : textSecondary,
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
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
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: border),
      ),
      child: Column(
        children: [
          Icon(icon, color: accent, size: 21),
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
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
