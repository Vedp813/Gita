import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/gita_controller.dart';
import 'chapters_screen.dart';
import 'saved_screen.dart';
import 'settings_screen.dart';
import 'shlok_feed_screen.dart';

/// Main shell with floating glass bottom dock over the full-screen vertical shlok feed.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.controller});

  final GitaController controller;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tabIndex = 0;

  void _openShlokInFeed(String shlokId) {
    widget.controller.jumpToShlok(shlokId);
    setState(() => _tabIndex = 0);
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final p = c.palette;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: p.isDark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      child: Scaffold(
        extendBody: true,
        body: IndexedStack(
          index: _tabIndex,
          children: [
            ShlokFeedScreen(
              controller: c,
              onOpenChapters: () => setState(() => _tabIndex = 1),
            ),
            ChaptersScreen(
              controller: c,
              onSelectShlok: _openShlokInFeed,
            ),
            SavedScreen(
              controller: c,
              onSelectShlok: _openShlokInFeed,
            ),
            SettingsScreen(controller: c),
          ],
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Center(
              heightFactor: 1.0,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: Container(
                  height: 62,
                  padding: const EdgeInsets.symmetric(horizontal: 6),
              decoration: BoxDecoration(
                color: p.isDark
                    ? p.bgTop.withValues(alpha: 0.88)
                    : Colors.white.withValues(alpha: 0.92),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: p.surfaceBorder),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: p.isDark ? 0.4 : 0.1),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  for (final entry in const [
                    (0, Icons.swipe_vertical_rounded, 'Shlok'),
                    (1, Icons.menu_book_rounded, 'Chapters'),
                    (2, Icons.favorite_rounded, 'Saved'),
                    (3, Icons.widgets_rounded, 'Widget'),
                  ])
                    if (_tabIndex == entry.$1)
                      Flexible(
                        child: _NavItem(
                          icon: entry.$2,
                          label: entry.$3,
                          selected: true,
                          accent: p.accent,
                          muted: p.textMuted,
                          onTap: () => _selectTab(entry.$1),
                        ),
                      )
                    else
                      _NavItem(
                        icon: entry.$2,
                        label: entry.$3,
                        selected: false,
                        accent: p.accent,
                        muted: p.textMuted,
                        onTap: () => _selectTab(entry.$1),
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
  }

  void _selectTab(int index) {
    if (_tabIndex == index) return;
    HapticFeedback.selectionClick();
    setState(() => _tabIndex = index);
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.accent,
    required this.muted,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final Color accent;
  final Color muted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          padding: EdgeInsets.symmetric(
            horizontal: selected ? 14 : 12,
            vertical: 9,
          ),
          decoration: BoxDecoration(
            color:
                selected ? accent.withValues(alpha: 0.16) : Colors.transparent,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 20, color: selected ? accent : muted),
              if (selected) ...[
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: accent,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
