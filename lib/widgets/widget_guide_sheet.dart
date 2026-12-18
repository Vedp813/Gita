import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/gita_controller.dart';
import '../services/home_widget_service.dart';
import 'widget_preview_card.dart';

/// Clean, visual 3-step Home Screen Widget setup modal (replaces the old
/// dedicated Widget bottom tab). On Android 8+, triggers the native 1-tap
/// system Pin Widget dialog automatically when supported.
Future<void> showWidgetGuideSheet(
  BuildContext context,
  GitaController controller,
) async {
  await controller.syncHomeWidget();
  final pinned = await HomeWidgetService.instance.requestPinAndroidWidget();
  if (!context.mounted) return;

  if (pinned) {
    final p = controller.palette;
    await controller.dismissWidgetTip();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: p.bgMiddle,
        content: Text(
          'Confirm on the system prompt to place the Shlok widget on your Home Screen.',
          style: TextStyle(color: p.textPrimary),
        ),
      ),
    );
    return;
  }

  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    constraints: const BoxConstraints(maxWidth: 540),
    builder: (ctx) => _WidgetGuideSheet(controller: controller),
  );
}

class _WidgetGuideSheet extends StatelessWidget {
  const _WidgetGuideSheet({required this.controller});

  final GitaController controller;

  @override
  Widget build(BuildContext context) {
    final p = controller.palette;
    final isIOS = defaultTargetPlatform == TargetPlatform.iOS;

    final steps = isIOS
        ? const [
            ('Long-press', 'Touch and hold any empty space on your iPhone Home Screen.'),
            ('Tap Edit → Add Widget (+)', 'In the top-left corner, tap Edit, then Add Widget.'),
            ('Search "Bhagavad Gita"', 'Pick Small, Medium, Large, or Lock Screen and tap Add.'),
          ]
        : const [
            ('Long-press Home Screen', 'Touch and hold an empty space on your Home Screen.'),
            ('Tap Widgets', 'Open your Widgets gallery and find "Bhagavad Gita".'),
            ('Drag to Home Screen', 'Drop the Shlok card anywhere, and tap → anytime for the next shlok.'),
          ];

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.86,
      ),
      child: Container(
        decoration: BoxDecoration(
          color: p.bgMiddle,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          border: Border.all(color: p.surfaceBorder),
        ),
        padding: EdgeInsets.fromLTRB(
          22,
          12,
          22,
          MediaQuery.of(context).padding.bottom + 20,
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
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Home Screen Widget',
                    style: TextStyle(
                      color: p.textPrimary,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Close',
                  onPressed: () => Navigator.of(context).pop(),
                  icon: Icon(Icons.close_rounded, color: p.textMuted, size: 22),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    WidgetPreviewCard(controller: controller),
                    const SizedBox(height: 18),
                    for (var i = 0; i < steps.length; i++) ...[
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 28,
                            height: 28,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: p.accentSoft,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: p.accent.withValues(alpha: 0.5),
                              ),
                            ),
                            child: Text(
                              '${i + 1}',
                              style: TextStyle(
                                color: p.accent,
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  steps[i].$1,
                                  style: TextStyle(
                                    color: p.textPrimary,
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  steps[i].$2,
                                  style: TextStyle(
                                    color: p.textSecondary,
                                    fontSize: 13,
                                    height: 1.45,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      if (i < steps.length - 1) const SizedBox(height: 14),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: FilledButton(
                onPressed: () {
                  HapticFeedback.lightImpact();
                  controller.dismissWidgetTip();
                  Navigator.of(context).pop();
                },
                style: FilledButton.styleFrom(
                  backgroundColor: p.accent,
                  foregroundColor:
                      p.isDark ? const Color(0xFF140D07) : Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: const Text(
                  'Got it',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
