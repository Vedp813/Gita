import 'package:flutter/material.dart';

import '../models/gita_models.dart';
import '../services/gita_controller.dart';
import 'language_picker_sheet.dart';

Future<void> showShlokInsightSheet(
  BuildContext context,
  GitaController controller,
  GitaShlok shlok,
) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    constraints: const BoxConstraints(maxWidth: 580),
    builder: (ctx) => AnimatedBuilder(
      animation: controller,
      builder: (_, _) => _ShlokInsightSheet(
        controller: controller,
        shlok: shlok,
      ),
    ),
  );
}

class _ShlokInsightSheet extends StatelessWidget {
  const _ShlokInsightSheet({
    required this.controller,
    required this.shlok,
  });

  final GitaController controller;
  final GitaShlok shlok;

  @override
  Widget build(BuildContext context) {
    final p = controller.palette;
    final chapter = controller.chapterByNumber(shlok.chapter);
    final secondary = controller.secondaryLanguage;
    final secondaryText = controller.translationFor(shlok, secondary);
    final commentary = controller.language == GitaLanguage.hindi
        ? (shlok.hiCommentary.isNotEmpty
            ? shlok.hiCommentary
            : shlok.enCommentary)
        : (shlok.enCommentary.isNotEmpty
            ? shlok.enCommentary
            : shlok.hiCommentary);

    return DraggableScrollableSheet(
      initialChildSize: 0.72,
      minChildSize: 0.45,
      maxChildSize: 0.92,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: p.bgMiddle,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            border: Border.all(color: p.surfaceBorder),
          ),
          child: Column(
            children: [
              const SizedBox(height: 12),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: p.textMuted.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 4, 14, 6),
                child: Row(
                  children: [
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: p.accentSoft,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            'BG ${shlok.id}  ·  ${shlok.speakerLabel(controller.language)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: p.accent,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Close',
                      onPressed: () => Navigator.of(context).pop(),
                      icon: Icon(
                        Icons.close_rounded,
                        color: p.textMuted,
                        size: 20,
                      ),
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  key: const ValueKey('insight_sheet_list'),
                  controller: scrollController,
                  padding: EdgeInsets.fromLTRB(
                    22,
                    8,
                    22,
                    MediaQuery.of(context).padding.bottom + 28,
                  ),
                  children: [

                    // Original Sanskrit
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: p.surface,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: p.surfaceBorder),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            shlok.sanskrit,
                            style: TextStyle(
                              color: p.sanskritColor,
                              fontSize: 17,
                              height: 1.65,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (shlok.transliteration.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            Text(
                              shlok.transliteration,
                              style: TextStyle(
                                color: p.textMuted,
                                fontSize: 13.5,
                                height: 1.5,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Primary translation
                    Text(
                      controller.language.nativeName.toUpperCase(),
                      style: TextStyle(
                        color: p.accent,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      controller.translationFor(shlok),
                      style: TextStyle(
                        color: p.textPrimary,
                        fontSize: 16,
                        height: 1.6,
                      ),
                    ),

                    const SizedBox(height: 22),

                    // Compare in another language
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'COMPARE IN ${secondary.nativeName.toUpperCase()}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: p.textMuted,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.1,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        TextButton.icon(
                          onPressed: () => showLanguagePickerSheet(
                            context,
                            controller,
                            isSecondary: true,
                          ),
                          icon: Icon(
                            Icons.translate_rounded,
                            size: 15,
                            color: p.accent,
                          ),
                          label: Text(
                            'Change',
                            style: TextStyle(
                              color: p.accent,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: p.surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: p.surfaceBorder),
                      ),
                      child: Text(
                        secondaryText,
                        style: TextStyle(
                          color: p.textSecondary,
                          fontSize: 15,
                          height: 1.55,
                        ),
                      ),
                    ),

                    // Deep insight / commentary
                    if (commentary.isNotEmpty) ...[
                      const SizedBox(height: 22),
                      Text(
                        'DEEPER INSIGHT',
                        style: TextStyle(
                          color: p.accent,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        commentary,
                        style: TextStyle(
                          color: p.textSecondary,
                          fontSize: 14.5,
                          height: 1.65,
                        ),
                      ),
                    ],

                    // Chapter context
                    if (chapter != null) ...[
                      const SizedBox(height: 22),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: p.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: p.surfaceBorder),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Chapter ${chapter.chapter}: ${controller.chapterTitleFor(chapter.chapter)}',
                              style: TextStyle(
                                color: p.textPrimary,
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              controller.language == GitaLanguage.hindi
                                  ? chapter.summaryHi
                                  : chapter.summaryEn,
                              style: TextStyle(
                                color: p.textMuted,
                                fontSize: 13,
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
