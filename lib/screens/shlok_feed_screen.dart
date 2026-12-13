import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/gita_models.dart';
import '../services/gita_controller.dart';
import '../widgets/ambient_canvas.dart';
import '../widgets/language_picker_sheet.dart';
import '../widgets/share_card_sheet.dart';
import '../widgets/shlok_video_backdrop.dart';
import '../widgets/shlok_video_sheet.dart';
import '../widgets/streak_sheet.dart';
import 'detailed_shlok_screen.dart';

/// Max-minimalism vertical shlok feed:
/// - Embedded 9:16 video plays seamlessly behind the active shlok (ambient or custom)
/// - Ultra-clean 2-pill top bar: Daily Streak (left) + Language Switcher (right)
/// - Social-media style right-hand action rail (Save · Meaning · Watch · Share)
///   eliminating the double bottom bar and giving full vertical breathing room
class ShlokFeedScreen extends StatefulWidget {
  const ShlokFeedScreen({
    super.key,
    required this.controller,
    this.isTabActive = true,
  });

  final GitaController controller;
  final bool isTabActive;

  @override
  State<ShlokFeedScreen> createState() => _ShlokFeedScreenState();
}

class _ShlokFeedScreenState extends State<ShlokFeedScreen>
    with SingleTickerProviderStateMixin {
  late PageController _pageController;
  int _lastJumpRevision = -1;

  // Calm golden bookmark bloom on double-tap
  late AnimationController _bloomController;
  late Animation<double> _bloomScale;
  late Animation<double> _bloomOpacity;

  @override
  void initState() {
    super.initState();
    _lastJumpRevision = widget.controller.jumpRevision;
    _pageController = PageController(
      initialPage: widget.controller.currentFeedIndex,
    );
    widget.controller.addListener(_onControllerUpdate);

    _bloomController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 620),
    );
    _bloomScale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 0.45, end: 1.2).chain(
          CurveTween(curve: Curves.easeOutBack),
        ),
        weight: 45,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 1.2, end: 1.0),
        weight: 55,
      ),
    ]).animate(_bloomController);
    _bloomOpacity = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.0), weight: 20),
      TweenSequenceItem(tween: ConstantTween(1.0), weight: 45),
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.0), weight: 35),
    ]).animate(_bloomController);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onControllerUpdate);
    _pageController.dispose();
    _bloomController.dispose();
    super.dispose();
  }

  void _onControllerUpdate() {
    if (widget.controller.jumpRevision != _lastJumpRevision) {
      _lastJumpRevision = widget.controller.jumpRevision;
      final target = widget.controller.currentFeedIndex;
      if (_pageController.hasClients) {
        _pageController.jumpToPage(target);
      } else {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (_pageController.hasClients) {
            _pageController.jumpToPage(target);
          }
        });
      }
    }
  }

  Future<void> _handleDoubleTap(GitaShlok shlok) async {
    HapticFeedback.mediumImpact();
    final wasSaved = widget.controller.isBookmarked(shlok.id);
    if (!wasSaved) {
      await widget.controller.toggleBookmark(shlok.id);
    }
    _bloomController.forward(from: 0);
    if (!wasSaved && mounted) {
      _showSaveSnackBar(shlok, added: true);
    }
  }

  void _showQuickTagSheet(GitaShlok shlok) {
    final c = widget.controller;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      constraints: const BoxConstraints(maxWidth: 480),
      builder: (ctx) {
        return AnimatedBuilder(
          animation: c,
          builder: (_, _) {
            final p = c.palette;
            final activeTag = c.tagForBookmark(shlok.id);
            return Container(
              decoration: BoxDecoration(
                color: p.bgMiddle,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(26),
                ),
                border: Border.all(color: p.surfaceBorder),
              ),
              padding: EdgeInsets.fromLTRB(
                22,
                12,
                22,
                MediaQuery.of(ctx).padding.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: p.textMuted.withValues(alpha: 0.45),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'BG ${shlok.id} · ${c.strings.actionSaved}',
                    style: TextStyle(
                      color: p.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: BookmarkTag.values.map((tag) {
                      final selected = activeTag == tag;
                      return ChoiceChip(
                        label: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 4,
                          ),
                          child: Text(tag.displayLabel(c.language)),
                        ),
                        selected: selected,
                        onSelected: (_) async {
                          HapticFeedback.selectionClick();
                          await c.setBookmarkTag(
                            shlok.id,
                            selected ? null : tag,
                          );
                          if (ctx.mounted) Navigator.of(ctx).pop();
                        },
                        selectedColor: p.accentSoft,
                        backgroundColor: p.surface,
                        side: BorderSide(
                          color: selected ? p.accent : p.surfaceBorder,
                        ),
                        labelStyle: TextStyle(
                          color: selected ? p.accent : p.textPrimary,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showSaveSnackBar(GitaShlok shlok, {required bool added}) {
    final c = widget.controller;
    final p = c.palette;
    final s = c.strings;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.fromLTRB(20, 0, 82, 88),
          duration: const Duration(seconds: 3),
          backgroundColor: p.bgMiddle,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: p.accent.withValues(alpha: 0.45)),
          ),
          content: Row(
            children: [
              Icon(
                added ? Icons.bookmark_rounded : Icons.bookmark_remove_outlined,
                color: p.accent,
                size: 18,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  added
                      ? 'BG ${shlok.id} saved to bookmarks'
                      : 'BG ${shlok.id} removed from bookmarks',
                  style: TextStyle(
                    color: p.textPrimary,
                    fontWeight: FontWeight.w600,
                    fontSize: 13.5,
                  ),
                ),
              ),
              if (added)
                GestureDetector(
                  onTap: () {
                    ScaffoldMessenger.of(context).hideCurrentSnackBar();
                    _showQuickTagSheet(shlok);
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    child: Text(
                      s.actionTag,
                      style: TextStyle(
                        color: p.accent,
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
  }

  Future<void> _toggleSaveWithFeedback(GitaShlok shlok) async {
    HapticFeedback.lightImpact();
    final added = await widget.controller.toggleBookmark(shlok.id);
    if (!mounted) return;
    _showSaveSnackBar(shlok, added: added);
  }

  Future<void> _copyShlok(GitaShlok shlok) async {
    HapticFeedback.lightImpact();
    final c = widget.controller;
    final tr = c.language == GitaLanguage.sanskrit
        ? shlok.transliteration
        : c.translationFor(shlok);
    await Clipboard.setData(
      ClipboardData(text: 'ॐ BG ${shlok.id}\n\n${shlok.sanskrit}\n\n$tr'),
    );
    if (!mounted) return;
    final p = c.palette;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.fromLTRB(20, 0, 82, 88),
          duration: const Duration(seconds: 2),
          backgroundColor: p.bgMiddle,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: p.accent.withValues(alpha: 0.45)),
          ),
          content: Text(
            'BG ${shlok.id} copied to clipboard',
            style: TextStyle(color: p.textPrimary, fontWeight: FontWeight.w600),
          ),
        ),
      );
  }

  void _goNextShlok() {
    if (!_pageController.hasClients) return;
    final next = widget.controller.currentFeedIndex + 1;
    if (next < widget.controller.feed.length) {
      HapticFeedback.selectionClick();
      _pageController.animateToPage(
        next,
        duration: const Duration(milliseconds: 340),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final p = c.palette;
    final s = c.strings;
    final feed = c.feed;
    if (feed.isEmpty) return const SizedBox.shrink();

    final current = c.currentShlok;
    final isSaved = c.isBookmarked(current.id);

    return AmbientCanvas(
      palette: p,
      chapterSeed: current.chapter,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Embedded 9:16 video layer seamlessly playing behind the active shlok
          ShlokVideoBackdrop(
            entry: c.videoFor(current),
            palette: p,
            enabled: c.ambientVideoEnabled,
            isActivePage: widget.isTabActive,
          ),

          // Full-screen vertical snapping PageView
          PageView.builder(
            key: const ValueKey('shlok_vertical_pageview'),
            controller: _pageController,
            scrollDirection: Axis.vertical,
            physics: const PageScrollPhysics(parent: BouncingScrollPhysics()),
            itemCount: feed.length,
            onPageChanged: (index) {
              HapticFeedback.selectionClick();
              c.onPageChanged(index);
            },
            itemBuilder: (context, index) {
              final shlok = feed[index];
              return _ShlokSlide(
                controller: c,
                shlok: shlok,
                hasNext: index < feed.length - 1,
                onTapVerse: () {
                  HapticFeedback.selectionClick();
                  openDetailedShlokScreen(context, c, shlok);
                },
                onDoubleTap: () => _handleDoubleTap(shlok),
                onLongPress: () => _copyShlok(shlok),
                onNextTap: _goNextShlok,
              );
            },
          ),

          // Double-tap golden bookmark bloom
          IgnorePointer(
            child: Center(
              child: AnimatedBuilder(
                animation: _bloomController,
                builder: (_, _) {
                  if (_bloomOpacity.value <= 0.01) {
                    return const SizedBox.shrink();
                  }
                  return Opacity(
                    opacity: _bloomOpacity.value,
                    child: Transform.scale(
                      scale: _bloomScale.value,
                      child: Icon(
                        Icons.bookmark_rounded,
                        size: 92,
                        color: p.accent.withValues(alpha: 0.92),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),

          // Max-Minimal Top Bar: ONLY Daily Streak (left) + Language Switcher (right)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              bottom: false,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 680),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Calm Daily Streak pill
                        Tooltip(
                          message: s.dailyStreak,
                          child: GestureDetector(
                            onTap: () {
                              HapticFeedback.selectionClick();
                              showStreakSheet(context, c);
                            },
                            child: _MinimalPill(
                              surface: p.surface,
                              border: p.surfaceBorder,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.local_fire_department_rounded,
                                    size: 16,
                                    color: p.accent,
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    '${c.streakCount}',
                                    style: TextStyle(
                                      color: p.textPrimary,
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),

                        // Instant 9-Language Switcher pill
                        Tooltip(
                          message: 'Switch Language',
                          child: GestureDetector(
                            onTap: () {
                              HapticFeedback.selectionClick();
                              showLanguagePickerSheet(context, c);
                            },
                            child: _MinimalPill(
                              surface: p.accentSoft,
                              border: p.accent.withValues(alpha: 0.45),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.translate_rounded,
                                    size: 15,
                                    color: p.accent,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    c.language.shortBadge,
                                    style: TextStyle(
                                      color: p.accent,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Ultra-minimal Right-Hand Action Rail: ONLY 3 iconic actions (Save · Watch · Share)
          Positioned(
            right: 12,
            bottom: MediaQuery.of(context).padding.bottom + 84,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _SocialRailButton(
                  tooltip: 'Save Shlok',
                  icon: isSaved
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_border_rounded,
                  label: isSaved ? s.actionSaved : s.actionSave,
                  highlighted: isSaved,
                  accent: p.accent,
                  iconColor: p.textPrimary,
                  labelColor: p.textSecondary,
                  surface: p.surface,
                  border: p.surfaceBorder,
                  onTap: () => _toggleSaveWithFeedback(current),
                ),
                const SizedBox(height: 18),
                _SocialRailButton(
                  tooltip: 'Watch Shlok Video',
                  icon: Icons.play_circle_outline_rounded,
                  label: s.actionWatch,
                  highlighted: c.hasDedicatedVideo(current),
                  accent: p.accent,
                  iconColor: p.textPrimary,
                  labelColor: p.textSecondary,
                  surface: p.surface,
                  border: p.surfaceBorder,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    showShlokVideoSheet(context, c, current);
                  },
                ),
                const SizedBox(height: 18),
                _SocialRailButton(
                  tooltip: 'Share Shlok Card',
                  icon: Icons.ios_share_rounded,
                  label: s.actionShare,
                  highlighted: false,
                  accent: p.accent,
                  iconColor: p.textPrimary,
                  labelColor: p.textSecondary,
                  surface: p.surface,
                  border: p.surfaceBorder,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    showShareCardSheet(context, c, current);
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ShlokSlide extends StatelessWidget {
  const _ShlokSlide({
    required this.controller,
    required this.shlok,
    required this.hasNext,
    required this.onTapVerse,
    required this.onDoubleTap,
    required this.onLongPress,
    required this.onNextTap,
  });

  final GitaController controller;
  final GitaShlok shlok;
  final bool hasNext;
  final VoidCallback onTapVerse;
  final VoidCallback onDoubleTap;
  final VoidCallback onLongPress;
  final VoidCallback onNextTap;

  @override
  Widget build(BuildContext context) {
    final p = controller.palette;
    final s = controller.strings;
    final isSanskritOnly = controller.language == GitaLanguage.sanskrit;
    final translation = controller.translationFor(shlok);

    // Adaptive typography scale so even the longest verses (e.g. BG 16.1 at 845 chars)
    // and 130% elder font scaling display unclipped without an inner SingleChildScrollView.
    final totalChars = (controller.showSanskrit ? shlok.sanskrit.length : 0) +
        (controller.showTransliteration ? shlok.transliteration.length : 0) +
        translation.length;
    final lengthDampener = totalChars > 740
        ? 0.64
        : totalChars > 600
            ? 0.72
            : totalChars > 480
                ? 0.80
                : totalChars > 360
                    ? 0.88
                    : 1.0;

    return SafeArea(
      child: Padding(
        // Generous left/vertical breathing room, clear lane for right-hand social rail
        padding: const EdgeInsets.fromLTRB(24, 62, 78, 90),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final heightFactor =
                (constraints.maxHeight / 560.0).clamp(0.74, 1.04);
            final scale =
                (controller.fontScale * lengthDampener * heightFactor)
                    .clamp(0.56, 1.35);
            return Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: 580,
                  maxHeight: constraints.maxHeight,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Flexible(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: onTapVerse,
                        onDoubleTap: onDoubleTap,
                        onLongPress: onLongPress,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Quiet verse badge + micro-chevron cue for deeper study + speaker
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.fromLTRB(
                                    10,
                                    4,
                                    6,
                                    4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: p.accentSoft,
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: p.accent.withValues(alpha: 0.35),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        '${s.navShlok.toUpperCase()} ${shlok.id}',
                                        style: TextStyle(
                                          color: p.accent,
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: 1.0,
                                        ),
                                      ),
                                      const SizedBox(width: 2),
                                      Icon(
                                        Icons.chevron_right_rounded,
                                        size: 15,
                                        color: p.accent.withValues(alpha: 0.85),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Flexible(
                                  child: Text(
                                    shlok.speakerLabel(controller.language),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: p.textSecondary,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 16),

                            // Original Sanskrit Devanagari
                            if (controller.showSanskrit || isSanskritOnly) ...[
                              Flexible(
                                flex: isSanskritOnly ? 6 : 3,
                                child: Text(
                                  shlok.sanskrit,
                                  maxLines: isSanskritOnly ? 12 : 6,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: p.sanskritColor,
                                    fontSize:
                                        (isSanskritOnly ? 22.5 : 18.5) * scale,
                                    height: 1.56,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),
                            ],

                            // Clean IAST transliteration
                            if (controller.showTransliteration &&
                                shlok.transliteration.isNotEmpty) ...[
                              Flexible(
                                flex: 2,
                                child: Text(
                                  shlok.transliteration,
                                  maxLines: 4,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: p.textMuted,
                                    fontSize: 13 * scale,
                                    height: 1.44,
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 14),
                            ],

                            // Golden hairline + Full Unclipped Translation
                            if (!isSanskritOnly) ...[
                              Container(
                                width: 44,
                                height: 2,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      p.accent,
                                      p.accent.withValues(alpha: 0.0),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                              const SizedBox(height: 14),
                              Flexible(
                                flex: 6,
                                child: Text(
                                  translation,
                                  maxLines: 18,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: p.textPrimary,
                                    fontSize: 19.5 * scale,
                                    height: 1.5,
                                    fontWeight: FontWeight.w500,
                                    letterSpacing: -0.1,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),

                    // Subtle Next Shlok affordance (full 44pt accessible tap target for 60+ readers)
                    if (hasNext) ...[
                      const SizedBox(height: 8),
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: onNextTap,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 44),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: 8,
                              horizontal: 4,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  s.nextShlok,
                                  style: TextStyle(
                                    color: p.textMuted,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  size: 18,
                                  color: p.textMuted,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _MinimalPill extends StatelessWidget {
  const _MinimalPill({
    required this.surface,
    required this.border,
    required this.child,
  });

  final Color surface;
  final Color border;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 38),
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: border),
      ),
      child: child,
    );
  }
}

class _SocialRailButton extends StatelessWidget {
  const _SocialRailButton({
    required this.tooltip,
    required this.icon,
    required this.label,
    required this.highlighted,
    required this.accent,
    required this.iconColor,
    required this.labelColor,
    required this.surface,
    required this.border,
    required this.onTap,
  });

  final String tooltip;
  final IconData icon;
  final String label;
  final bool highlighted;
  final Color accent;
  final Color iconColor;
  final Color labelColor;
  final Color surface;
  final Color border;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          width: 56,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: highlighted
                      ? accent.withValues(alpha: 0.22)
                      : surface,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: highlighted ? accent : border,
                    width: highlighted ? 1.5 : 1.0,
                  ),
                ),
                child: Icon(
                  icon,
                  size: 22,
                  color: highlighted ? accent : iconColor,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: highlighted ? accent : labelColor,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
