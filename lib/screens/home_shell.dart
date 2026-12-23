import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:flutter/services.dart';

import '../services/gita_controller.dart';
import '../services/shlok_video_engine.dart';
import '../widgets/completion_badge_screen.dart';
import '../widgets/shlok_video_sheet.dart';
import 'chapters_screen.dart';
import 'saved_screen.dart';
import 'shlok_feed_screen.dart';

/// Ultra-minimal 3-tab shell (`Shlok` · `Chapters` · `Saved`), pairing crisp icons
/// with localized labels for instant clarity across all age groups.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.controller});

  final GitaController controller;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tabIndex = 0;
  int _lastExternalJumpRevision = 0;

  @override
  void initState() {
    super.initState();
    _lastExternalJumpRevision = widget.controller.externalJumpRevision;
    widget.controller.addListener(_onControllerCheck);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _presentCompletionBadgeIfPending();
        widget.controller.promptNotificationOnFirstLoginIfNeeded();
      });
    });
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onControllerCheck);
    super.dispose();
  }

  void _presentCompletionBadgeIfPending() {
    if (!mounted) return;
    if (widget.controller.consumeCompletionCelebration()) {
      HapticFeedback.heavyImpact();
      showCompletionBadgeScreen(context, widget.controller);
    }
  }

  void _onControllerCheck() {
    if (widget.controller.pendingCompletionCelebration) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _presentCompletionBadgeIfPending();
      });
    }
    if (widget.controller.externalJumpRevision != _lastExternalJumpRevision) {
      _lastExternalJumpRevision = widget.controller.externalJumpRevision;
      if (!mounted) return;
      Navigator.of(context).popUntil((route) => route.isFirst);
      if (_tabIndex != 0) {
        setState(() => _tabIndex = 0);
      }
    }
    if (widget.controller.pendingWatchShlokId != null) {
      final watchId = widget.controller.consumePendingWatchShlokId();
      if (watchId != null && mounted) {
        final shlok = widget.controller.allShloks
            .where((s) => s.id == watchId)
            .firstOrNull;
        if (shlok != null && widget.controller.hasVideoFor(shlok)) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              showShlokVideoSheet(context, widget.controller, shlok);
            }
          });
        }
      }
    }
  }

  void _openShlokInFeed(String shlokId) {
    widget.controller.jumpToShlok(shlokId);
    setState(() => _tabIndex = 0);
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    return ListenableBuilder(
      listenable: c,
      builder: (context, _) {
        final p = c.palette;
        final s = c.strings;

        return AnnotatedRegion<SystemUiOverlayStyle>(
      value: p.isDark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      child: Scaffold(
        extendBody: true,
        body: Stack(
          fit: StackFit.expand,
          children: [
            IndexedStack(
              index: _tabIndex,
              children: [
                ShlokFeedScreen(
                  controller: c,
                  isTabActive: _tabIndex == 0,
                ),
                ChaptersScreen(
                  controller: c,
                  onSelectShlok: _openShlokInFeed,
                ),
                SavedScreen(
                  controller: c,
                  onSelectShlok: _openShlokInFeed,
                ),
              ],
            ),

            // 1x1 zero-opacity background host keeping the persistent YouTube
            // IFrame API WebView attached & unthrottled while the user reads,
            // detaching automatically the instant fullscreen Watch opens.
            ListenableBuilder(
              listenable: ShlokVideoEngine.instance,
              builder: (context, _) {
                final engine = ShlokVideoEngine.instance;
                if (!engine.shouldParkInBackground ||
                    engine.controller == null) {
                  return const SizedBox.shrink();
                }
                return Positioned(
                  left: 0,
                  bottom: 0,
                  width: 1,
                  height: 1,
                  child: IgnorePointer(
                    child: Opacity(
                      opacity: 0.01,
                      child: WebViewWidget(controller: engine.controller!),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 10),
            child: Center(
              heightFactor: 1.0,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 360),
                child: Container(
                  height: 62,
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  decoration: BoxDecoration(
                    color: p.isDark
                        ? p.bgTop.withValues(alpha: 0.92)
                        : Colors.white.withValues(alpha: 0.95),
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(color: p.surfaceBorder),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(
                          alpha: p.isDark ? 0.42 : 0.1,
                        ),
                        blurRadius: 24,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      _NavTab(
                        tooltip: 'Shlok',
                        icon: Icons.auto_awesome_rounded,
                        label: s.navShlok,
                        selected: _tabIndex == 0,
                        accent: p.accent,
                        muted: p.textMuted,
                        onTap: () => _selectTab(0),
                      ),
                      _NavTab(
                        tooltip: 'Chapters',
                        icon: Icons.menu_book_rounded,
                        label: s.navChapters,
                        selected: _tabIndex == 1,
                        accent: p.accent,
                        muted: p.textMuted,
                        onTap: () => _selectTab(1),
                      ),
                      _NavTab(
                        tooltip: 'Saved',
                        icon: Icons.bookmark_rounded,
                        label: s.navSaved,
                        selected: _tabIndex == 2,
                        accent: p.accent,
                        muted: p.textMuted,
                        onTap: () => _selectTab(2),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
      },
    );
  }

  void _selectTab(int index) {
    if (_tabIndex == index) return;
    HapticFeedback.selectionClick();
    setState(() => _tabIndex = index);
  }
}

class _NavTab extends StatelessWidget {
  const _NavTab({
    required this.tooltip,
    required this.icon,
    required this.label,
    required this.selected,
    required this.accent,
    required this.muted,
    required this.onTap,
  });

  final String tooltip;
  final IconData icon;
  final String label;
  final bool selected;
  final Color accent;
  final Color muted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Tooltip(
        message: tooltip,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.symmetric(horizontal: 3, vertical: 6),
            decoration: BoxDecoration(
              color: selected
                  ? accent.withValues(alpha: 0.14)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 21, color: selected ? accent : muted),
                const SizedBox(height: 2),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: selected ? accent : muted,
                    fontSize: 11,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
