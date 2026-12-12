import 'package:flutter/material.dart';

import '../models/gita_models.dart';

class GitaPalette {
  const GitaPalette({
    required this.preset,
    required this.brightness,
    required this.bgTop,
    required this.bgMiddle,
    required this.bgBottom,
    required this.auraColor,
    required this.surface,
    required this.surfaceBorder,
    required this.accent,
    required this.accentSoft,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.sanskritColor,
    required this.widgetBgHex,
    required this.widgetAccentHex,
    required this.widgetTextHex,
  });

  final GitaThemePreset preset;
  final Brightness brightness;
  final Color bgTop;
  final Color bgMiddle;
  final Color bgBottom;
  final Color auraColor;
  final Color surface;
  final Color surfaceBorder;
  final Color accent;
  final Color accentSoft;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color sanskritColor;
  final String widgetBgHex;
  final String widgetAccentHex;
  final String widgetTextHex;

  bool get isDark => brightness == Brightness.dark;
}

class GitaThemes {
  static GitaPalette of(GitaThemePreset preset) {
    switch (preset) {
      case GitaThemePreset.midnightSaffron:
        return const GitaPalette(
          preset: GitaThemePreset.midnightSaffron,
          brightness: Brightness.dark,
          bgTop: Color(0xFF130D09),
          bgMiddle: Color(0xFF1D130B),
          bgBottom: Color(0xFF0C0907),
          auraColor: Color(0xFFF5A623),
          surface: Color(0x22FFFFFF),
          surfaceBorder: Color(0x28F5C26B),
          accent: Color(0xFFF5A623),
          accentSoft: Color(0x28F5A623),
          textPrimary: Color(0xFFFAF4EA),
          textSecondary: Color(0xFFD6C8B6),
          textMuted: Color(0xFF968775),
          sanskritColor: Color(0xFFF8D08B),
          widgetBgHex: '#18110B',
          widgetAccentHex: '#F5A623',
          widgetTextHex: '#FAF4EA',
        );
      case GitaThemePreset.sacredParchment:
        return const GitaPalette(
          preset: GitaThemePreset.sacredParchment,
          brightness: Brightness.light,
          bgTop: Color(0xFFFDF8F0),
          bgMiddle: Color(0xFFF6ECDC),
          bgBottom: Color(0xFFEFE1CB),
          auraColor: Color(0xFFD47B2B),
          surface: Color(0x99FFFFFF),
          surfaceBorder: Color(0x2A8A3B1E),
          accent: Color(0xFFA8421B),
          accentSoft: Color(0x1EA8421B),
          textPrimary: Color(0xFF231811),
          textSecondary: Color(0xFF534034),
          textMuted: Color(0xFF836D5D),
          sanskritColor: Color(0xFF8F3313),
          widgetBgHex: '#F7EEDF',
          widgetAccentHex: '#A8421B',
          widgetTextHex: '#231811',
        );
      case GitaThemePreset.kurukshetraDusk:
        return const GitaPalette(
          preset: GitaThemePreset.kurukshetraDusk,
          brightness: Brightness.dark,
          bgTop: Color(0xFF0B0E1F),
          bgMiddle: Color(0xFF171433),
          bgBottom: Color(0xFF090A14),
          auraColor: Color(0xFFEBC173),
          surface: Color(0x1EFFFFFF),
          surfaceBorder: Color(0x28EBC173),
          accent: Color(0xFFF0C674),
          accentSoft: Color(0x24F0C674),
          textPrimary: Color(0xFFF5F2FA),
          textSecondary: Color(0xFFC7C1D9),
          textMuted: Color(0xFF87809E),
          sanskritColor: Color(0xFFF4D594),
          widgetBgHex: '#131129',
          widgetAccentHex: '#F0C674',
          widgetTextHex: '#F5F2FA',
        );
      case GitaThemePreset.vrindavanDawn:
        return const GitaPalette(
          preset: GitaThemePreset.vrindavanDawn,
          brightness: Brightness.dark,
          bgTop: Color(0xFF0A1713),
          bgMiddle: Color(0xFF132922),
          bgBottom: Color(0xFF08110E),
          auraColor: Color(0xFFE3BE82),
          surface: Color(0x1EFFFFFF),
          surfaceBorder: Color(0x28E3BE82),
          accent: Color(0xFFE6C184),
          accentSoft: Color(0x24E6C184),
          textPrimary: Color(0xFFF2F6F2),
          textSecondary: Color(0xFFBCD0C6),
          textMuted: Color(0xFF7B9489),
          sanskritColor: Color(0xFFF1D39E),
          widgetBgHex: '#0F211B',
          widgetAccentHex: '#E6C184',
          widgetTextHex: '#F2F6F2',
        );
      case GitaThemePreset.pureObsidian:
        return const GitaPalette(
          preset: GitaThemePreset.pureObsidian,
          brightness: Brightness.dark,
          bgTop: Color(0xFF000000),
          bgMiddle: Color(0xFF0A0A0A),
          bgBottom: Color(0xFF000000),
          auraColor: Color(0xFFE5A93B),
          surface: Color(0x18FFFFFF),
          surfaceBorder: Color(0x26FFFFFF),
          accent: Color(0xFFE8B04B),
          accentSoft: Color(0x24E8B04B),
          textPrimary: Color(0xFFFFFFFF),
          textSecondary: Color(0xFFC8C5BE),
          textMuted: Color(0xFF7A7872),
          sanskritColor: Color(0xFFF2C879),
          widgetBgHex: '#080808',
          widgetAccentHex: '#E8B04B',
          widgetTextHex: '#FFFFFF',
        );
    }
  }

  static ThemeData materialTheme(GitaPalette palette) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: palette.accent,
      brightness: palette.brightness,
      surface: palette.bgMiddle,
      primary: palette.accent,
    );
    return ThemeData(
      useMaterial3: true,
      brightness: palette.brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: palette.bgBottom,
      splashColor: palette.accent.withValues(alpha: 0.12),
      highlightColor: Colors.transparent,
      textTheme: TextTheme(
        headlineMedium: TextStyle(
          color: palette.textPrimary,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
        ),
        titleLarge: TextStyle(
          color: palette.textPrimary,
          fontWeight: FontWeight.w700,
        ),
        bodyLarge: TextStyle(
          color: palette.textPrimary,
          height: 1.55,
        ),
        bodyMedium: TextStyle(
          color: palette.textSecondary,
          height: 1.45,
        ),
      ),
    );
  }
}
