import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../models/gita_models.dart';
import '../services/gita_controller.dart';
import '../widgets/ambient_canvas.dart';
import '../widgets/display_settings_sheet.dart';
import '../widgets/language_picker_sheet.dart';
import '../widgets/shlok_insight_sheet.dart';

/// Full-screen TikTok-style vertical swipe feed — one Bhagavad Gita shlok at a time.
class ShlokFeedScreen extends StatefulWidget {
  const ShlokFeedScreen({
    super.key,
    required this.controller,
    required this.onOpenChapters,
  });

  final GitaController controller;
  final VoidCallback onOpenChapters;

  @override
  State<ShlokFeedScreen> createState() => _ShlokFeedScreenState();
}

class _ShlokFeedScreenState extends State<ShlokFeedScreen>
    with SingleTickerProviderStateMixin {
  late PageController _pageController;
  int _lastJumpRevision = -1;
  bool _showSwipeHint = true;

  // Double-tap heart burst animation
  late AnimationController _heartController;
  late Animation<double> _heartScale;
  late Animation<double> _heartOpacity;

  @override
  void initState() {
    super.initState();
    _lastJumpRevision = widget.controller.jumpRevision;
    _pageController = PageController(
      initialPage: widget.controller.currentFeedIndex,
    );
    widget.controller.addListener(_onControllerUpdate);

    _heartController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );
    _heartScale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 0.4, end: 1.25).chain(
          CurveTween(curve: Curves.easeOutBack),
        ),
        weight: 45,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 1.25, end: 1.0),
        weight: 55,
      ),
    ]).animate(_heartController);
    _heartOpacity = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.0), weight: 20),
      TweenSequenceItem(tween: ConstantTween(1.0), weight: 45),
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.0), weight: 35),
    ]).animate(_heartController);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onControllerUpdate);
    _pageController.dispose();
    _heartController.dispose();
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
    if (!widget.controller.isBookmarked(shlok.id)) {
      await widget.controller.toggleBookmark(shlok.id);
    }
    _heartController.forward(from: 0);
  }

  String _formattedShareText(GitaShlok shlok) {
    final c = widget.controller;
    final translation = c.language == GitaLanguage.sanskrit
        ? shlok.transliteration
        : c.translationFor(shlok);
    return [
      'ॐ  Bhagavad Gita · Chapter ${shlok.chapter}, Shlok ${shlok.verse}',
      '',
      shlok.sanskrit,
      '',
      translation,
      '',
      '— Bhagavad Gita, one shlok at a time',
    ].join('\n');
  }

  Future<void> _copyShlok(GitaShlok shlok) async {
    HapticFeedback.lightImpact();
    await Clipboard.setData(ClipboardData(text: _formattedShareText(shlok)));
    if (!mounted) return;
    _showToast(
      icon: Icons.check_circle_rounded,
      message: 'BG ${shlok.id} copied to clipboard',
    );
  }

  Future<void> _shareShlok(GitaShlok shlok) async {
    HapticFeedback.lightImpact();
    await SharePlus.instance.share(
      ShareParams(text: _formattedShareText(shlok)),
    );
  }

  Future<void> _pinToWidget(GitaShlok shlok) async {
    HapticFeedback.mediumImpact();
    await widget.controller.pinShlokToWidget(shlok.id);
    if (!mounted) return;
    _showToast(
      icon: Icons.widgets_rounded,
      message: 'BG ${shlok.id} pinned to your Home Screen widget',
    );
  }

  void _showToast({required IconData icon, required String message}) {
    final p = widget.controller.palette;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.fromLTRB(20, 0, 20, 84),
          duration: const Duration(seconds: 2),
          backgroundColor: p.bgMiddle,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: p.accent.withValues(alpha: 0.45)),
          ),
          content: Row(
            children: [
              Icon(icon, color: p.accent, size: 18),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  message,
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

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final p = c.palette;
    final feed = c.feed;
    if (feed.isEmpty) return const SizedBox.shrink();

    final current = c.currentShlok;

    return AmbientCanvas(
      palette: p,
      chapterSeed: current.chapter,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Vertical TikTok-style snapping PageView (no inner competing scroll gesture)
          PageView.builder(
            key: const ValueKey('shlok_vertical_pageview'),
            controller: _pageController,
            scrollDirection: Axis.vertical,
            physics: const PageScrollPhysics(parent: BouncingScrollPhysics()),
            itemCount: feed.length,
            onPageChanged: (index) {
              HapticFeedback.selectionClick();
              if (_showSwipeHint) {
                setState(() => _showSwipeHint = false);
              }
              c.onPageChanged(index);
            },
            itemBuilder: (context, index) {
              final shlok = feed[index];
              return _ShlokPageCard(
                controller: c,
                shlok: shlok,
                onDoubleTap: () => _handleDoubleTap(shlok),
                onLongPress: () => _copyShlok(shlok),
                onOpenInsight: () => showShlokInsightSheet(context, c, shlok),
              );
            },
          ),

          // Double-tap heart burst overlay
          IgnorePointer(
            child: Center(
              child: AnimatedBuilder(
                animation: _heartController,
                builder: (_, _) {
                  if (_heartOpacity.value <= 0.01) {
                    return const SizedBox.shrink();
                  }
                  return Opacity(
                    opacity: _heartOpacity.value,
                    child: Transform.scale(
                      scale: _heartScale.value,
                      child: Icon(
                        Icons.favorite_rounded,
                        size: 96,
                        color: p.accent.withValues(alpha: 0.92),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),

          // Top HUD overlay (Chapter pill + Streak + Language selector)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                child: Row(
                  children: [
                    // Chapter pill
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Semantics(
                          button: true,
                          label: 'Open Chapters',
                          child: GestureDetector(
                            onTap: () {
                              HapticFeedback.selectionClick();
                              widget.onOpenChapters();
                            },
                            child: _GlassPill(
                              surface: p.surface,
                              border: p.surfaceBorder,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'ॐ',
                                    style: TextStyle(
                                      color: p.accent,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(width: 7),
                                  Flexible(
                                    child: Text(
                                      'Ch ${current.chapter} · ${c.chapterTitleFor(current.chapter)}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: p.textPrimary,
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 3),
                                  Icon(
                                    Icons.keyboard_arrow_down_rounded,
                                    size: 16,
                                    color: p.textMuted,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),

                    // Streak pill
                    _GlassPill(
                      surface: p.surface,
                      border: p.surfaceBorder,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 7,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.local_fire_department_rounded,
                            size: 15,
                            color: p.accent,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            '${c.streakCount}',
                            style: TextStyle(
                              color: p.textPrimary,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),

                    // Instant Language Switcher pill
                    Semantics(
                      button: true,
                      label: 'Switch Language',
                      child: GestureDetector(
                        onTap: () {
                          HapticFeedback.selectionClick();
                          showLanguagePickerSheet(context, c);
                        },
                        child: _GlassPill(
                          surface: p.accentSoft,
                          border: p.accent.withValues(alpha: 0.45),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 11,
                            vertical: 7,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.translate_rounded,
                                size: 14,
                                color: p.accent,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                c.language.shortBadge,
                                style: TextStyle(
                                  color: p.accent,
                                  fontSize: 12.5,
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

          // Right-hand TikTok-style floating action rail
          Positioned(
            right: 12,
            bottom: MediaQuery.of(context).padding.bottom + 94,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _RailActionButton(
                  tooltip: 'Save Shlok',
                  icon: c.isBookmarked(current.id)
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  label: 'Save',
                  isActive: c.isBookmarked(current.id),
                  activeColor: p.accent,
                  iconColor: p.textPrimary,
                  labelColor: p.textMuted,
                  surface: p.surface,
                  border: p.surfaceBorder,
                  onTap: () {
                    HapticFeedback.lightImpact();
                    c.toggleBookmark(current.id);
                  },
                ),
                const SizedBox(height: 13),
                _RailActionButton(
                  tooltip: 'Meaning & Insight',
                  icon: Icons.auto_stories_rounded,
                  label: 'Meaning',
                  isActive: false,
                  activeColor: p.accent,
                  iconColor: p.textPrimary,
                  labelColor: p.textMuted,
                  surface: p.surface,
                  border: p.surfaceBorder,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    showShlokInsightSheet(context, c, current);
                  },
                ),
                const SizedBox(height: 13),
                _RailActionButton(
                  tooltip: 'Pin to Home Widget',
                  icon: c.widgetMode == WidgetSyncMode.pinnedShlok &&
                          c.pinnedShlokId == current.id
                      ? Icons.push_pin_rounded
                      : Icons.widgets_outlined,
                  label: 'Widget',
                  isActive: c.widgetMode == WidgetSyncMode.pinnedShlok &&
                      c.pinnedShlokId == current.id,
                  activeColor: p.accent,
                  iconColor: p.textPrimary,
                  labelColor: p.textMuted,
                  surface: p.surface,
                  border: p.surfaceBorder,
                  onTap: () => _pinToWidget(current),
                ),
                const SizedBox(height: 13),
                _RailActionButton(
                  tooltip: 'Copy or Share Shlok',
                  icon: Icons.ios_share_rounded,
                  label: 'Share',
                  isActive: false,
                  activeColor: p.accent,
                  iconColor: p.textPrimary,
                  labelColor: p.textMuted,
                  surface: p.surface,
                  border: p.surfaceBorder,
                  onTap: () => _shareShlok(current),
                  onLongPress: () => _copyShlok(current),
                ),
                const SizedBox(height: 13),
                _RailActionButton(
                  tooltip: 'Reading Style & Themes',
                  icon: Icons.tune_rounded,
                  label: 'Style',
                  isActive: false,
                  activeColor: p.accent,
                  iconColor: p.textPrimary,
                  labelColor: p.textMuted,
                  surface: p.surface,
                  border: p.surfaceBorder,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    showDisplaySettingsSheet(context, c);
                  },
                ),
              ],
            ),
          ),

          // Subtle swipe-up cue on first load
          if (_showSwipeHint)
            Positioned(
              left: 0,
              right: 48,
              bottom: MediaQuery.of(context).padding.bottom + 76,
              child: IgnorePointer(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.keyboard_arrow_up_rounded,
                      color: p.textMuted.withValues(alpha: 0.72),
                      size: 19,
                    ),
                    Text(
                      'Swipe up for next shlok',
                      style: TextStyle(
                        color: p.textMuted.withValues(alpha: 0.75),
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ShlokPageCard extends StatelessWidget {
  const _ShlokPageCard({
    required this.controller,
    required this.shlok,
    required this.onDoubleTap,
    required this.onLongPress,
    required this.onOpenInsight,
  });

  final GitaController controller;
  final GitaShlok shlok;
  final VoidCallback onDoubleTap;
  final VoidCallback onLongPress;
  final VoidCallback onOpenInsight;

  @override
  Widget build(BuildContext context) {
    final p = controller.palette;
    final isSanskritOnly = controller.language == GitaLanguage.sanskrit;
    final translation = controller.translationFor(shlok);

    // Gentle auto-fit factor for unusually long verses so every shlok breathes
    // comfortably on a single screen without stealing the vertical PageView swipe.
    final totalChars = (controller.showSanskrit ? shlok.sanskrit.length : 0) +
        (controller.showTransliteration ? shlok.transliteration.length : 0) +
        translation.length;
    final lengthDampener = totalChars > 560
        ? 0.84
        : totalChars > 440
            ? 0.91
            : 1.0;
    final scale = controller.fontScale * lengthDampener;

    return SafeArea(
      child: Padding(
        // Leave clean space for top HUD, right action rail, and bottom dock
        padding: const EdgeInsets.fromLTRB(24, 62, 70, 108),
        child: LayoutBuilder(
          builder: (context, constraints) {
            return Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: 620,
                  maxHeight: constraints.maxHeight,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Double-tap to bookmark & long-press to copy wrap the shlok body only,
                    // so the Insight button below responds in 0ms without double-tap delay.
                    Flexible(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onDoubleTap: onDoubleTap,
                        onLongPress: onLongPress,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Verse & speaker header
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: p.accentSoft,
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: p.accent.withValues(alpha: 0.35),
                                    ),
                                  ),
                                  child: Text(
                                    'SHLOK ${shlok.id}',
                                    style: TextStyle(
                                      color: p.accent,
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 1.1,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Flexible(
                                  child: Text(
                                    shlok.speakerLabel(controller.language),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: p.textMuted,
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: 0.3,
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 18),

                            // Flexible middle stage prevents overflow even at 130% scale on small phones
                            Flexible(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (controller.showSanskrit ||
                                      isSanskritOnly) ...[
                                    Flexible(
                                      flex: isSanskritOnly ? 5 : 3,
                                      child: Text(
                                        shlok.sanskrit,
                                        maxLines: isSanskritOnly ? 10 : 6,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: p.sanskritColor,
                                          fontSize:
                                              (isSanskritOnly ? 22.5 : 18.5) *
                                                  scale,
                                          height: 1.58,
                                          fontWeight: FontWeight.w600,
                                          letterSpacing: 0.15,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                  ],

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
                                          fontSize: 13.0 * scale,
                                          height: 1.45,
                                          fontStyle: FontStyle.italic,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 14),
                                  ],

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
                                      flex: 5,
                                      child: Text(
                                        translation,
                                        maxLines: 9,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: p.textPrimary,
                                          fontSize: 20.0 * scale,
                                          height: 1.48,
                                          fontWeight: FontWeight.w500,
                                          letterSpacing: -0.15,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Tap for full text, commentary & side-by-side comparison (instant 0ms tap)
                    GestureDetector(
                      onTap: onOpenInsight,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 9,
                        ),
                        decoration: BoxDecoration(
                          color: p.surface,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: p.surfaceBorder),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.auto_awesome_rounded,
                              size: 15,
                              color: p.accent,
                            ),
                            const SizedBox(width: 7),
                            Flexible(
                              child: Text(
                                'Insight & Compare Languages',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: p.textSecondary,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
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

class _GlassPill extends StatelessWidget {
  const _GlassPill({
    required this.surface,
    required this.border,
    required this.child,
    this.padding = const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
  });

  final Color surface;
  final Color border;
  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: border),
      ),
      child: child,
    );
  }
}

class _RailActionButton extends StatelessWidget {
  const _RailActionButton({
    required this.tooltip,
    required this.icon,
    required this.label,
    required this.isActive,
    required this.activeColor,
    required this.iconColor,
    required this.labelColor,
    required this.surface,
    required this.border,
    required this.onTap,
    this.onLongPress,
  });

  final String tooltip;
  final IconData icon;
  final String label;
  final bool isActive;
  final Color activeColor;
  final Color iconColor;
  final Color labelColor;
  final Color surface;
  final Color border;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        onTap: onTap,
        onLongPress: onLongPress,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: isActive ? activeColor.withValues(alpha: 0.2) : surface,
                shape: BoxShape.circle,
                border: Border.all(
                  color: isActive ? activeColor : border,
                  width: isActive ? 1.4 : 1.0,
                ),
              ),
              child: Icon(
                icon,
                size: 20,
                color: isActive ? activeColor : iconColor,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: isActive ? activeColor : labelColor,
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
