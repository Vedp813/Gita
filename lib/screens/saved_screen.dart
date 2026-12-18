import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/gita_controller.dart';
import '../widgets/ambient_canvas.dart';
import 'settings_screen.dart';

/// Ultra-clean, minimal Saved Shloks screen:
/// - No redundant streak/read-today stats (already in Streak sheet)
/// - No Today's Shlok card
/// - No bookmark categories/tags
/// - Harmonious subordinate typography + quiet ⚙️ Settings button top-right
class SavedScreen extends StatelessWidget {
  const SavedScreen({
    super.key,
    required this.controller,
    required this.onSelectShlok,
  });

  final GitaController controller;
  final ValueChanged<String> onSelectShlok;

  void _openSettings(BuildContext context) {
    HapticFeedback.selectionClick();
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => AnimatedBuilder(
          animation: controller,
          builder: (_, _) => SettingsScreen(controller: controller),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final p = c.palette;
    final s = c.strings;
    final allSaved = c.bookmarkedShloks;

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
                MediaQuery.of(context).padding.bottom + 96,
              ),
              children: [
                // Calm, harmonized header + quiet Settings gear
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.savedShloksTitle,
                            style: TextStyle(
                              color: p.textPrimary,
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.4,
                            ),
                          ),
                          if (allSaved.isNotEmpty) ...[
                            const SizedBox(height: 2),
                            Text(
                              '${allSaved.length} ${s.shloksCountSuffix}',
                              style: TextStyle(
                                color: p.textMuted,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    Tooltip(
                      message: 'Settings',
                      child: GestureDetector(
                        onTap: () => _openSettings(context),
                        child: Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: p.surface,
                            shape: BoxShape.circle,
                            border: Border.all(color: p.surfaceBorder),
                          ),
                          child: Icon(
                            Icons.settings_outlined,
                            color: p.textPrimary,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                if (allSaved.isEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 36,
                    ),
                    decoration: BoxDecoration(
                      color: p.surface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: p.surfaceBorder),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          Icons.bookmark_border_rounded,
                          size: 32,
                          color: p.textMuted,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          s.noSavedShloks,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: p.textPrimary,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          s.noSavedShloksHint,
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
                  ...allSaved.map((shlok) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: GestureDetector(
                        onTap: () {
                          HapticFeedback.lightImpact();
                          onSelectShlok(shlok.id);
                        },
                        child: Container(
                          padding: const EdgeInsets.all(15),
                          decoration: BoxDecoration(
                            color: p.surface,
                            borderRadius: BorderRadius.circular(16),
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
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  GestureDetector(
                                    onTap: () {
                                      HapticFeedback.selectionClick();
                                      c.toggleBookmark(shlok.id);
                                    },
                                    child: Padding(
                                      padding: const EdgeInsets.all(4),
                                      child: Icon(
                                        Icons.bookmark_rounded,
                                        size: 19,
                                        color: p.accent,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 7),
                              Text(
                                c.translationFor(shlok),
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: p.textPrimary,
                                  fontSize: 14,
                                  height: 1.46,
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
