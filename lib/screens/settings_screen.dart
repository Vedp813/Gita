import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/gita_controller.dart';
import '../widgets/ambient_canvas.dart';
import '../widgets/display_settings_sheet.dart';
import '../widgets/language_picker_sheet.dart';
import '../widgets/widget_guide_sheet.dart';
import '../widgets/widget_preview_card.dart';

/// Single clean home for Reading Preferences, Languages, Themes, and Home Screen Widget
/// (opened quietly from the ⚙️ button inside Sanctuary instead of taking a bottom nav tab).
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.controller});

  final GitaController controller;

  @override
  Widget build(BuildContext context) {
    final p = controller.palette;
    final s = controller.strings;

    return Scaffold(
      body: AmbientCanvas(
        palette: p,
        chapterSeed: 12,
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(10, 8, 20, 6),
                    child: Row(
                      children: [
                        IconButton(
                          tooltip: 'Back',
                          onPressed: () => Navigator.of(context).pop(),
                          icon: Icon(
                            Icons.arrow_back_ios_new_rounded,
                            color: p.textPrimary,
                            size: 20,
                          ),
                          constraints: const BoxConstraints(
                            minWidth: 48,
                            minHeight: 48,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            controller.strings.settingsTitle,
                            style: TextStyle(
                              color: p.textPrimary,
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 36),
                      children: [
                        // Reading Preferences
                        Text(
                          s.readingAndAppearance,
                          style: TextStyle(
                            color: p.textMuted,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.2,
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
                                title: s.primaryLanguageTitle,
                                trailing:
                                    '${controller.language.nativeName} (${controller.language.englishName})',
                                accent: p.accent,
                                textPrimary: p.textPrimary,
                                textMuted: p.textMuted,
                                onTap: () =>
                                    showLanguagePickerSheet(context, controller),
                              ),
                              Divider(height: 1, color: p.surfaceBorder),
                              _SettingsTile(
                                icon: Icons.compare_arrows_rounded,
                                title: s.comparisonLanguageTitle,
                                trailing:
                                    controller.secondaryLanguage.nativeName,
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
                                title: s.themeTextVideoTitle,
                                trailing: controller.themePreset.label,
                                accent: p.accent,
                                textPrimary: p.textPrimary,
                                textMuted: p.textMuted,
                                onTap: () => showDisplaySettingsSheet(
                                  context,
                                  controller,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 26),

                        // Home Screen Widget Section
                        Text(
                          s.homeScreenWidgetHeading,
                          style: TextStyle(
                            color: p.accent,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.2,
                          ),
                        ),
                        const SizedBox(height: 10),
                        WidgetPreviewCard(controller: controller),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: FilledButton.icon(
                            onPressed: () {
                              HapticFeedback.lightImpact();
                              showWidgetGuideSheet(context, controller);
                            },
                            icon: const Icon(Icons.widgets_rounded, size: 19),
                            label: Text(
                              s.howToAddWidget,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 14.5,
                              ),
                            ),
                            style: FilledButton.styleFrom(
                              backgroundColor: p.accent,
                              foregroundColor: p.isDark
                                  ? const Color(0xFF140D07)
                                  : Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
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
