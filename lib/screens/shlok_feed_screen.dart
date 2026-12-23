import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/gita_models.dart';
import '../services/direct_share_service.dart';
import '../services/gita_controller.dart';
import '../theme/gita_themes.dart';
import '../widgets/ambient_canvas.dart';
import '../widgets/language_picker_sheet.dart';
import '../widgets/shlok_video_sheet.dart';
import '../widgets/streak_sheet.dart';
import 'detailed_shlok_screen.dart';

/// Research-backed minimalist vertical Shlok feed:
/// - Top Bar: Daily Streak pill (left) + Language pill & compact Theme switcher icon (right)
/// - Verse Header: Shlok badge + Speaker (left) + low-profile secondary utilities Save & 1-Tap Share (right)
/// - Full-width balanced verse typography: Sanskrit + Native-script pronunciation + Translation
/// - Primary Learning Row (thumb zone right below verse): Filled "Story & Insight" CTA + "Watch" CTA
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

  void _goToNextPage() {
    HapticFeedback.selectionClick();
    final feedLen = widget.controller.feed.length;
    if (feedLen <= 1 || !_pageController.hasClients) return;
    final nextIdx = (widget.controller.currentFeedIndex + 1) % feedLen;
    _pageController.animateToPage(
      nextIdx,
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    );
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

  void _showSaveSnackBar(GitaShlok shlok, {required bool added}) {
    final c = widget.controller;
    final p = c.palette;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.fromLTRB(32, 0, 32, 160),
          duration: const Duration(milliseconds: 1500),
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
                      ? 'BG ${shlok.id} · ${c.strings.actionSaved}'
                      : 'BG ${shlok.id} removed',
                  style: TextStyle(
                    color: p.textPrimary,
                    fontWeight: FontWeight.w600,
                    fontSize: 13.5,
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
    final tr = c.translationFor(shlok);
    await Clipboard.setData(
      ClipboardData(
        text: c.language == GitaLanguage.sanskrit
            ? 'ॐ BG ${shlok.id}\n\n${shlok.sanskrit}'
            : 'ॐ BG ${shlok.id}\n\n${shlok.sanskrit}\n\n$tr',
      ),
    );
    if (!mounted) return;
    final p = c.palette;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.fromLTRB(32, 0, 32, 160),
          duration: const Duration(milliseconds: 1500),
          backgroundColor: p.bgMiddle,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: p.accent.withValues(alpha: 0.45)),
          ),
          content: Text(
            'BG ${shlok.id} copied',
            style: TextStyle(color: p.textPrimary, fontWeight: FontWeight.w600),
          ),
        ),
      );
  }

  void _showQuickThemePicker() {
    final c = widget.controller;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      constraints: const BoxConstraints(maxWidth: 540),
      builder: (ctx) {
        return AnimatedBuilder(
          animation: c,
          builder: (_, _) {
            final p = c.palette;
            final s = c.strings;
            return Container(
              decoration: BoxDecoration(
                color: p.bgMiddle,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(26),
                ),
                border: Border.all(color: p.surfaceBorder),
              ),
              padding: EdgeInsets.fromLTRB(
                20,
                12,
                20,
                MediaQuery.of(ctx).padding.bottom + 22,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 38,
                      height: 4,
                      decoration: BoxDecoration(
                        color: p.textMuted.withValues(alpha: 0.45),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          s.atmosphereHeading,
                          style: TextStyle(
                            color: p.textPrimary,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.4,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Close',
                        onPressed: () => Navigator.of(ctx).pop(),
                        icon: Icon(
                          Icons.close_rounded,
                          color: p.textMuted,
                          size: 20,
                        ),
                        visualDensity: VisualDensity.compact,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 76,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: GitaThemePreset.values.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 10),
                      itemBuilder: (context, index) {
                        final preset = GitaThemePreset.values[index];
                        final swatch = GitaThemes.of(preset);
                        final selected = preset == c.themePreset;
                        return GestureDetector(
                          onTap: () {
                            HapticFeedback.selectionClick();
                            c.setThemePreset(preset);
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: 118,
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [swatch.bgTop, swatch.bgMiddle],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: selected
                                    ? swatch.accent
                                    : swatch.surfaceBorder,
                                width: selected ? 2.0 : 1.0,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Container(
                                      width: 14,
                                      height: 14,
                                      decoration: BoxDecoration(
                                        color: swatch.accent,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    if (selected)
                                      Icon(
                                        Icons.check_circle_rounded,
                                        size: 16,
                                        color: swatch.accent,
                                      ),
                                  ],
                                ),
                                Text(
                                  preset.label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: swatch.textPrimary,
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final p = c.palette;
    final s = c.strings;
    final feed = c.feed;
    if (feed.isEmpty) return const SizedBox.shrink();

    final current = c.currentShlok;

    return AmbientCanvas(
      palette: p,
      chapterSeed: current.chapter,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Full-screen vertical snapping PageView
          PageView.builder(
            key: const ValueKey('shlok_vertical_pageview'),
            controller: _pageController,
            scrollDirection: Axis.vertical,
            allowImplicitScrolling: true,
            physics: const PageScrollPhysics(parent: BouncingScrollPhysics()),
            itemCount: feed.length,
            onPageChanged: (index) {
              HapticFeedback.selectionClick();
              c.onPageChanged(index);
            },
            itemBuilder: (context, index) {
              final shlok = feed[index];
              return RepaintBoundary(
                child: _ShlokSlide(
                  controller: c,
                  shlok: shlok,
                  onOpenStoryInsight: () {
                  HapticFeedback.selectionClick();
                  openDetailedShlokScreen(context, c, shlok);
                },
                onWatchVideo: () {
                  HapticFeedback.selectionClick();
                  showShlokVideoSheet(context, c, shlok);
                },
                onToggleSave: () => _toggleSaveWithFeedback(shlok),
                  onDirectShare: (shareCtx) =>
                      DirectShareService.shareShlokNow(shareCtx, c, shlok),
                  onDoubleTap: () => _handleDoubleTap(shlok),
                  onLongPress: () => _copyShlok(shlok),
                ),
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
                        size: 88,
                        color: p.accent.withValues(alpha: 0.92),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),

          // Minimal Top Bar: Daily Streak (left) + Language Pill & Small Theme Icon (right)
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
                        // Daily Streak pill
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

                        // Language Switcher Pill + Small Theme Switcher Icon right beside it
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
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
                            const SizedBox(width: 8),
                            Tooltip(
                              message: 'Switch Theme',
                              child: GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () {
                                  HapticFeedback.selectionClick();
                                  _showQuickThemePicker();
                                },
                                child: Container(
                                  width: 38,
                                  height: 38,
                                  decoration: BoxDecoration(
                                    color: p.surface,
                                    shape: BoxShape.circle,
                                    border: Border.all(color: p.surfaceBorder),
                                  ),
                                  child: Icon(
                                    Icons.palette_outlined,
                                    size: 17,
                                    color: p.accent,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Quiet 60+ accessible "Next Shlok ⌄" tap-to-advance cue above bottom dock
          Positioned(
            left: 0,
            right: 0,
            bottom: 72,
            child: SafeArea(
              top: false,
              child: Center(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _goToNextPage,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 4,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          s.nextShlok,
                          style: TextStyle(
                            color: p.textMuted.withValues(alpha: 0.85),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.2,
                          ),
                        ),
                        const SizedBox(width: 3),
                        Icon(
                          Icons.keyboard_arrow_down_rounded,
                          size: 16,
                          color: p.accent.withValues(alpha: 0.85),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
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
    required this.onOpenStoryInsight,
    required this.onWatchVideo,
    required this.onToggleSave,
    required this.onDirectShare,
    required this.onDoubleTap,
    required this.onLongPress,
  });

  final GitaController controller;
  final GitaShlok shlok;
  final VoidCallback onOpenStoryInsight;
  final VoidCallback onWatchVideo;
  final VoidCallback onToggleSave;
  final ValueChanged<BuildContext> onDirectShare;
  final VoidCallback onDoubleTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final p = controller.palette;
    final s = controller.strings;
    final isSanskritOnly = controller.language == GitaLanguage.sanskrit;
    final isSaved = controller.isBookmarked(shlok.id);
    final isKeyShlok = controller.isImportantShlok(shlok.id);
    final hasVideo = controller.hasVideoFor(shlok);
    final translation = controller.translationFor(shlok);
    final nativePhonetics =
        controller.showTransliteration ? controller.phoneticFor(shlok) : '';

    final totalChars = (controller.showSanskrit ? shlok.sanskrit.length : 0) +
        nativePhonetics.length +
        (isSanskritOnly ? 0 : translation.length);
    final lengthDampener = totalChars > 740
        ? 0.66
        : totalChars > 600
            ? 0.74
            : totalChars > 480
                ? 0.82
                : totalChars > 360
                    ? 0.90
                    : 1.0;

    return SafeArea(
      child: Padding(
        // Full symmetric 24px horizontal breathing room now that utilities live cleanly on the card header!
        padding: const EdgeInsets.fromLTRB(24, 58, 24, 102),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final heightFactor =
                (constraints.maxHeight / 560.0).clamp(0.74, 1.05);
            final scale =
                (controller.fontScale * lengthDampener * heightFactor)
                    .clamp(0.58, 1.35);

            return Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: 620,
                  maxHeight: constraints.maxHeight,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Clean Serene Verse Top Row: Shlok Badge + Speaker
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: p.accentSoft,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: p.accent.withValues(
                                alpha: isKeyShlok ? 0.65 : 0.32,
                              ),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (isKeyShlok) ...[
                                Container(
                                  width: 6,
                                  height: 6,
                                  decoration: BoxDecoration(
                                    color: p.accent,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 6),
                              ],
                              Text(
                                '${s.navShlok.toUpperCase()} ${shlok.id}',
                                style: TextStyle(
                                  color: p.accent,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.9,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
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

                    // Main Shlok Body (Tapping verse also opens Story & Insight; Double-tap saves)
                    Flexible(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: onOpenStoryInsight,
                        onDoubleTap: onDoubleTap,
                        onLongPress: onLongPress,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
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
                                        (isSanskritOnly ? 23.0 : 19.0) * scale,
                                    height: 1.55,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),
                            ],

                            // Native-script phonetic pronunciation (automatically in user's chosen script, hidden in Devanagari!)
                            if (nativePhonetics.isNotEmpty) ...[
                              Flexible(
                                flex: 2,
                                child: Text(
                                  nativePhonetics,
                                  maxLines: 4,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: p.textMuted,
                                    fontSize: 13.5 * scale,
                                    height: 1.44,
                                    fontStyle:
                                        (controller.language ==
                                                    GitaLanguage.english ||
                                                controller.language ==
                                                    GitaLanguage.spanish)
                                            ? FontStyle.italic
                                            : FontStyle.normal,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 14),
                            ],

                            // Golden hairline + Prominent Commanding Translation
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
                                    fontSize: 20.5 * scale,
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

                    const SizedBox(height: 20),

                    // Ergonomic Bottom Thumb-Zone Action Bar:
                    // Left: Filled Primary "Story & Insight" CTA (+ "Watch" only when a video link is attached)
                    // Right: Easy-reach Save & 1-Tap Share circular utilities right under the thumb!
                    Row(
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              Flexible(
                                child: Tooltip(
                                  message: 'Open Story & Deeper Insight',
                                  child: GestureDetector(
                                    key: const ValueKey(
                                      'primary_story_insight_cta',
                                    ),
                                    onTap: onOpenStoryInsight,
                                    child: Container(
                                      height: 44,
                                      padding: EdgeInsets.symmetric(
                                        horizontal: hasVideo ? 12 : 15,
                                      ),
                                      decoration: BoxDecoration(
                                        color: p.accent,
                                        borderRadius: BorderRadius.circular(22),
                                        boxShadow: [
                                          BoxShadow(
                                            color: p.accent.withValues(
                                              alpha: 0.22,
                                            ),
                                            blurRadius: 12,
                                            offset: const Offset(0, 4),
                                          ),
                                        ],
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            Icons.auto_stories_rounded,
                                            size: hasVideo ? 16 : 17,
                                            color: p.isDark
                                                ? const Color(0xFF101915)
                                                : Colors.white,
                                          ),
                                          SizedBox(width: hasVideo ? 6 : 7),
                                          Flexible(
                                            child: Text(
                                              s.storyAndInsightCta,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                color: p.isDark
                                                    ? const Color(0xFF101915)
                                                    : Colors.white,
                                                fontSize:
                                                    hasVideo ? 12.8 : 13.5,
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              if (hasVideo) ...[
                                const SizedBox(width: 6),
                                Tooltip(
                                  message: 'Watch Shlok Video',
                                  child: GestureDetector(
                                    key: const ValueKey('secondary_watch_cta'),
                                    onTap: onWatchVideo,
                                    child: Container(
                                      height: 44,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 11,
                                      ),
                                      decoration: BoxDecoration(
                                        color: p.surface,
                                        borderRadius: BorderRadius.circular(22),
                                        border: Border.all(
                                          color: p.accent.withValues(
                                            alpha: 0.65,
                                          ),
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            Icons.play_circle_outline_rounded,
                                            size: 18,
                                            color: p.accent,
                                          ),
                                          const SizedBox(width: 4.5),
                                          Text(
                                            s.actionWatch,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              color: p.textPrimary,
                                              fontSize: 12.8,
                                              fontWeight: FontWeight.w700,
                                            ),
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
                        SizedBox(width: hasVideo ? 6 : 10),
                        _UtilityIconButton(
                          tooltip: 'Save Shlok',
                          icon: isSaved
                              ? Icons.bookmark_rounded
                              : Icons.bookmark_border_rounded,
                          active: isSaved,
                          accent: p.accent,
                          iconColor: p.textSecondary,
                          surface: p.surface,
                          border: p.surfaceBorder,
                          onTap: onToggleSave,
                        ),
                        SizedBox(width: hasVideo ? 6 : 8),
                        Builder(
                          builder: (btnCtx) => _UtilityIconButton(
                            tooltip: 'Share Shlok',
                            icon: Icons.ios_share_rounded,
                            active: false,
                            accent: p.accent,
                            iconColor: p.textSecondary,
                            surface: p.surface,
                            border: p.surfaceBorder,
                            onTap: () => onDirectShare(btnCtx),
                          ),
                        ),
                      ],
                    ),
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

class _UtilityIconButton extends StatelessWidget {
  const _UtilityIconButton({
    required this.tooltip,
    required this.icon,
    required this.active,
    required this.accent,
    required this.iconColor,
    required this.surface,
    required this.border,
    required this.onTap,
  });

  final String tooltip;
  final IconData icon;
  final bool active;
  final Color accent;
  final Color iconColor;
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
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: active ? accent.withValues(alpha: 0.2) : surface,
            shape: BoxShape.circle,
            border: Border.all(
              color: active ? accent : border,
              width: active ? 1.4 : 1.0,
            ),
          ),
          child: Icon(
            icon,
            size: 19,
            color: active ? accent : iconColor,
          ),
        ),
      ),
    );
  }
}
