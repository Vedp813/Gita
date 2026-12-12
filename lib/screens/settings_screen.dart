import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/gita_models.dart';
import '../services/gita_controller.dart';
import '../services/home_widget_service.dart';
import '../widgets/ambient_canvas.dart';
import '../widgets/display_settings_sheet.dart';
import '../widgets/language_picker_sheet.dart';
import '../widgets/widget_preview_card.dart';

/// Settings & Home Screen Widget Studio:
/// - Live Home Screen Widget preview + mode selector + one-tap Android Pin button
/// - All 9 offline languages selector
/// - Reading appearance & flow controls
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.controller});

  final GitaController controller;

  Future<void> _addWidgetToHomeScreen(BuildContext context) async {
    HapticFeedback.mediumImpact();
    await controller.syncHomeWidget();
    final pinned = await HomeWidgetService.instance.requestPinAndroidWidget();
    if (!context.mounted) return;
    final p = controller.palette;

    if (pinned) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: p.bgMiddle,
          content: Text(
            'Follow the system prompt to place the Shlok widget on your Home Screen.',
            style: TextStyle(color: p.textPrimary),
          ),
        ),
      );
      return;
    }

    // Show concise manual instructions for iOS / older Android launchers
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      constraints: const BoxConstraints(maxWidth: 540),
      builder: (ctx) => Container(
        decoration: BoxDecoration(
          color: p.bgMiddle,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
          border: Border.all(color: p.surfaceBorder),
        ),
        padding: EdgeInsets.fromLTRB(
          22,
          16,
          22,
          MediaQuery.of(ctx).padding.bottom + 22,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Add Shlok Widget to Home Screen',
              style: TextStyle(
                color: p.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              defaultTargetPlatform == TargetPlatform.iOS
                  ? '1. Long-press an empty space on your iPhone Home Screen.\n'
                      '2. Tap the + button at the top left.\n'
                      '3. Search for "Bhagavad Gita" and choose Small, Medium, Large, or Lock Screen.\n'
                      '4. Tap Add Widget — it stays synced offline in your chosen language.'
                  : '1. Long-press an empty space on your Home Screen.\n'
                      '2. Tap Widgets and find "Bhagavad Gita".\n'
                      '3. Drag the "Daily Shlok" widget onto your Home Screen.\n'
                      '4. Tap the → button on the widget anytime to flip to the next shlok.',
              style: TextStyle(
                color: p.textSecondary,
                fontSize: 14,
                height: 1.6,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = controller.palette;

    return AmbientCanvas(
      palette: p,
      chapterSeed: 12,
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
            MediaQuery.of(context).padding.bottom + 100,
          ),
          children: [
            Text(
              'Widget & Settings',
              style: TextStyle(
                color: p.textPrimary,
                fontSize: 28,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.6,
              ),
            ),
            const SizedBox(height: 18),

            // Home Screen Widget Studio
            Text(
              'HOME SCREEN WIDGET PREVIEW',
              style: TextStyle(
                color: p.accent,
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.3,
              ),
            ),
            const SizedBox(height: 10),
            WidgetPreviewCard(controller: controller),
            const SizedBox(height: 12),

            // Add widget button
            SizedBox(
              width: double.infinity,
              height: 50,
              child: FilledButton.icon(
                onPressed: () => _addWidgetToHomeScreen(context),
                icon: const Icon(Icons.widgets_rounded, size: 19),
                label: const Text(
                  'Add Widget to Home Screen',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5),
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: p.accent,
                  foregroundColor:
                      p.isDark ? const Color(0xFF140D07) : Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Widget Sync Mode selector
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: p.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: p.surfaceBorder),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'WIDGET DISPLAY MODE',
                    style: TextStyle(
                      color: p.textMuted,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.1,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...WidgetSyncMode.values.map((mode) {
                    final selected = controller.widgetMode == mode;
                    return GestureDetector(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        controller.setWidgetMode(mode);
                      },
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 11,
                        ),
                        decoration: BoxDecoration(
                          color: selected
                              ? p.accentSoft
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: selected ? p.accent : p.surfaceBorder,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              selected
                                  ? Icons.radio_button_checked_rounded
                                  : Icons.radio_button_off_rounded,
                              size: 18,
                              color: selected ? p.accent : p.textMuted,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    mode.label,
                                    style: TextStyle(
                                      color: p.textPrimary,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    mode.description,
                                    style: TextStyle(
                                      color: p.textMuted,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),

            const SizedBox(height: 22),

            // Preferences
            Text(
              'PREFERENCES',
              style: TextStyle(
                color: p.textMuted,
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.3,
              ),
            ),
            const SizedBox(height: 10),
            Container(
              decoration: BoxDecoration(
                color: p.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: p.surfaceBorder),
              ),
              child: Column(
                children: [
                  _SettingsTile(
                    icon: Icons.translate_rounded,
                    title: 'Primary Shlok Language',
                    trailing:
                        '${controller.language.nativeName} (${controller.language.englishName})',
                    accent: p.accent,
                    textPrimary: p.textPrimary,
                    textMuted: p.textMuted,
                    onTap: () => showLanguagePickerSheet(context, controller),
                  ),
                  Divider(height: 1, color: p.surfaceBorder),
                  _SettingsTile(
                    icon: Icons.compare_arrows_rounded,
                    title: 'Comparison Language',
                    trailing: controller.secondaryLanguage.nativeName,
                    accent: p.accent,
                    textPrimary: p.textPrimary,
                    textMuted: p.textMuted,
                    onTap: () => showLanguagePickerSheet(
                      context,
                      controller,
                      isSecondary: true,
                    ),
                  ),
                  Divider(height: 1, color: p.surfaceBorder),
                  _SettingsTile(
                    icon: Icons.palette_outlined,
                    title: 'Atmosphere & Typography',
                    trailing: controller.themePreset.label,
                    accent: p.accent,
                    textPrimary: p.textPrimary,
                    textMuted: p.textMuted,
                    onTap: () => showDisplaySettingsSheet(context, controller),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Offline info banner
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: p.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: p.surfaceBorder),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.offline_pin_rounded,
                    color: p.accent,
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      '100% Offline · All 18 chapters, 701 shloks, and 9 languages are stored locally on your device with no backend required.',
                      style: TextStyle(
                        color: p.textMuted,
                        fontSize: 12.5,
                        height: 1.45,
                      ),
                    ),
                  ),
                ],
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

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.trailing,
    required this.accent,
    required this.textPrimary,
    required this.textMuted,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String trailing;
  final Color accent;
  final Color textPrimary;
  final Color textMuted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        child: Row(
          children: [
            Icon(icon, color: accent, size: 20),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  color: textPrimary,
                  fontSize: 14.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                trailing,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.end,
                style: TextStyle(
                  color: textMuted,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: 4),
            Icon(Icons.chevron_right_rounded, size: 18, color: textMuted),
          ],
        ),
      ),
    );
  }
}
