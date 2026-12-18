import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/gita_controller.dart';
import '../services/reminder_service.dart';
import '../widgets/ambient_canvas.dart';
import '../widgets/display_settings_sheet.dart';
import '../widgets/language_picker_sheet.dart';
import '../widgets/widget_guide_sheet.dart';
import '../widgets/widget_preview_card.dart';

/// Clean Settings home for Reading Preferences, Client-Side On-Device Daily Reminder,
/// and the Little Krishna Streak Home Screen Widget.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.controller});

  final GitaController controller;

  Future<void> _pickReminderTime(BuildContext context) async {
    HapticFeedback.selectionClick();
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: controller.reminderHour,
        minute: controller.reminderMinute,
      ),
    );
    if (picked != null) {
      await controller.setReminderTime(picked.hour, picked.minute);
      if (!controller.reminderEnabled) {
        await controller.setReminderEnabled(true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = controller.palette;
    final s = controller.strings;
    final formattedTime = TimeOfDay(
      hour: controller.reminderHour,
      minute: controller.reminderMinute,
    ).format(context);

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
                            s.settingsTitle,
                            style: TextStyle(
                              color: p.textPrimary,
                              fontSize: 21,
                              fontWeight: FontWeight.w700,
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
                            letterSpacing: 1.1,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Container(
                          decoration: BoxDecoration(
                            color: p.surface,
                            borderRadius: BorderRadius.circular(18),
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
                                onTap: () => showLanguagePickerSheet(
                                  context,
                                  controller,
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

                        const SizedBox(height: 24),

                        // Client-Side On-Device Daily Reminder
                        Text(
                          s.dailyReminderHeading,
                          style: TextStyle(
                            color: p.textMuted,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.1,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Container(
                          decoration: BoxDecoration(
                            color: p.surface,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: p.surfaceBorder),
                          ),
                          child: Column(
                            children: [
                              InkWell(
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(18),
                                ),
                                onTap: () async {
                                  HapticFeedback.selectionClick();
                                  final nextVal = !controller.reminderEnabled;
                                  final status = await controller
                                      .setReminderEnabled(nextVal);
                                  if (!context.mounted) return;
                                  if (nextVal &&
                                      status ==
                                          ReminderEnableStatus
                                              .permissionDenied) {
                                    ScaffoldMessenger.of(context)
                                      ..hideCurrentSnackBar()
                                      ..showSnackBar(
                                        SnackBar(
                                          behavior: SnackBarBehavior.floating,
                                          backgroundColor: p.bgMiddle,
                                          content: Text(
                                            s.reminderPermissionDeniedHint,
                                            style: TextStyle(
                                              color: p.textPrimary,
                                              fontSize: 13,
                                            ),
                                          ),
                                        ),
                                      );
                                  }
                                },
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 8,
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.notifications_active_outlined,
                                        color: p.accent,
                                        size: 20,
                                      ),
                                      const SizedBox(width: 14),
                                      Expanded(
                                        child: Text(
                                          s.dailyReminderTitle,
                                          style: TextStyle(
                                            color: p.textPrimary,
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                      Switch.adaptive(
                                        value: controller.reminderEnabled,
                                        activeTrackColor: p.accent,
                                        onChanged: (val) async {
                                          HapticFeedback.selectionClick();
                                          final status = await controller
                                              .setReminderEnabled(val);
                                          if (!context.mounted) return;
                                          if (val &&
                                              status ==
                                                  ReminderEnableStatus
                                                      .permissionDenied) {
                                            ScaffoldMessenger.of(context)
                                              ..hideCurrentSnackBar()
                                              ..showSnackBar(
                                                SnackBar(
                                                  behavior:
                                                      SnackBarBehavior.floating,
                                                  backgroundColor: p.bgMiddle,
                                                  content: Text(
                                                    s.reminderPermissionDeniedHint,
                                                    style: TextStyle(
                                                      color: p.textPrimary,
                                                      fontSize: 13,
                                                    ),
                                                  ),
                                                ),
                                              );
                                          }
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              Divider(height: 1, color: p.surfaceBorder),
                              _SettingsTile(
                                icon: Icons.schedule_rounded,
                                title: s.reminderTimeLabel,
                                trailing: formattedTime,
                                accent: p.accent,
                                textPrimary: p.textPrimary,
                                textMuted: p.textMuted,
                                onTap: () => _pickReminderTime(context),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 24),

                        // Home Screen Widget Section
                        Text(
                          s.homeScreenWidgetHeading,
                          style: TextStyle(
                            color: p.accent,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.1,
                          ),
                        ),
                        const SizedBox(height: 10),
                        WidgetPreviewCard(controller: controller),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: FilledButton.icon(
                            onPressed: () {
                              HapticFeedback.lightImpact();
                              showWidgetGuideSheet(context, controller);
                            },
                            icon: const Icon(Icons.widgets_rounded, size: 18),
                            label: Text(
                              s.howToAddWidget,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                              ),
                            ),
                            style: FilledButton.styleFrom(
                              backgroundColor: p.accent,
                              foregroundColor: p.isDark
                                  ? const Color(0xFF140D07)
                                  : Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(15),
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
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(icon, color: accent, size: 20),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  color: textPrimary,
                  fontSize: 14,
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
