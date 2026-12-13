import 'package:flutter/material.dart';

import '../models/gita_models.dart';
import '../services/gita_controller.dart';

/// Live visual preview of how the Bhagavad Gita Home Screen Widget
/// will appear on the user's Android / iOS Home Screen.
class WidgetPreviewCard extends StatelessWidget {
  const WidgetPreviewCard({
    super.key,
    required this.controller,
    this.shlokOverride,
  });

  final GitaController controller;
  final GitaShlok? shlokOverride;

  @override
  Widget build(BuildContext context) {
    final p = controller.palette;
    final shlok = shlokOverride ?? controller.widgetShlok;
    final translation = controller.language == GitaLanguage.sanskrit
        ? shlok.transliteration
        : controller.translationFor(shlok);
    final firstSanskritLine = shlok.sanskrit
        .split('\n')
        .map((e) => e.trim())
        .where(
          (e) => e.isNotEmpty && !e.contains('उवाच') && !e.contains('ुवाच'),
        )
        .take(1)
        .join();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [p.bgTop, p.bgMiddle],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: p.accent.withValues(alpha: 0.35), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: p.isDark ? 0.25 : 0.08),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: p.accentSoft,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  'ॐ  BG ${shlok.id}',
                  style: TextStyle(
                    color: p.accent,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  controller.chapterTitleFor(shlok.chapter),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: p.textMuted,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: p.accent.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(
                  Icons.arrow_forward_rounded,
                  size: 15,
                  color: p.accent,
                ),
              ),
            ],
          ),
          if (firstSanskritLine.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              firstSanskritLine,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: p.sanskritColor,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          const SizedBox(height: 8),
          Text(
            translation,
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: p.textPrimary,
              fontSize: 14,
              height: 1.45,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Bhagavad Gita',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: p.textMuted,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                controller.strings.widgetTapNextHint,
                style: TextStyle(
                  color: p.accent.withValues(alpha: 0.85),
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
