import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/gita_models.dart';
import '../services/gita_controller.dart';
import '../theme/gita_themes.dart';
import '../widgets/ambient_canvas.dart';

/// Clean 3-step onboarding inspired by Scroll The Bible:
/// 1) Hook ("Bhagavad Gita, one shlok at a time") + live theme toggle
/// 2) Language selector (9 offline languages)
/// 3) Reading rhythm (Discovery Flow vs Sequential 1.1 -> 18.78)
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.controller});

  final GitaController controller;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _step = 0;
  late GitaLanguage _selectedLanguage;
  late FeedOrderMode _selectedOrder;

  @override
  void initState() {
    super.initState();
    _selectedLanguage = widget.controller.language;
    _selectedOrder = FeedOrderMode.discovery;
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _next() {
    HapticFeedback.lightImpact();
    if (_step < 2) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 340),
        curve: Curves.easeOutCubic,
      );
    } else {
      widget.controller.completeOnboarding(
        selectedLanguage: _selectedLanguage,
        selectedOrder: _selectedOrder,
      );
    }
  }

  void _togglePreviewTheme() {
    HapticFeedback.selectionClick();
    final next = widget.controller.themePreset == GitaThemePreset.sacredParchment
        ? GitaThemePreset.midnightSaffron
        : GitaThemePreset.sacredParchment;
    widget.controller.setThemePreset(next);
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.controller.palette;
    final isParchment =
        widget.controller.themePreset == GitaThemePreset.sacredParchment;

    return Scaffold(
      body: AmbientCanvas(
        palette: p,
        chapterSeed: _step + 2,
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 540),
              child: Column(
                children: [
              // Top bar with progress pills & quick theme toggle
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 12, 22, 6),
                child: Column(
                  children: [
                    Row(
                      children: [
                        for (var i = 0; i < 3; i++) ...[
                          Expanded(
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 260),
                              height: 3.5,
                              decoration: BoxDecoration(
                                color: i <= _step
                                    ? p.accent
                                    : p.surfaceBorder.withValues(alpha: 0.7),
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          ),
                          if (i < 2) const SizedBox(width: 8),
                        ],
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        if (_step > 0)
                          GestureDetector(
                            onTap: () {
                              HapticFeedback.selectionClick();
                              _pageController.previousPage(
                                duration: const Duration(milliseconds: 280),
                                curve: Curves.easeOutCubic,
                              );
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.arrow_back_ios_new_rounded,
                                    size: 13,
                                    color: p.textSecondary,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'Back',
                                    style: TextStyle(
                                      color: p.textSecondary,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        else
                          const SizedBox.shrink(),
                        const SizedBox(width: 8),
                        Flexible(
                          child: GestureDetector(
                            onTap: _togglePreviewTheme,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 11,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: p.surface,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: p.surfaceBorder),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    isParchment
                                        ? Icons.dark_mode_rounded
                                        : Icons.light_mode_rounded,
                                    size: 13,
                                    color: p.accent,
                                  ),
                                  const SizedBox(width: 5),
                                  Flexible(
                                    child: Text(
                                      isParchment
                                          ? 'Midnight Dark'
                                          : 'Sacred Parchment',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: p.textPrimary,
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              Expanded(
                child: PageView(
                  controller: _pageController,
                  onPageChanged: (i) => setState(() => _step = i),
                  children: [
                    _buildWelcomePage(p),
                    _buildLanguagePage(p),
                    _buildRhythmPage(p),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.fromLTRB(22, 8, 22, 18),
                child: SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: FilledButton(
                    onPressed: _next,
                    style: FilledButton.styleFrom(
                      backgroundColor: p.accent,
                      foregroundColor:
                          p.isDark ? const Color(0xFF140D07) : Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                    child: Text(
                      _step == 2 ? 'Begin Reading' : 'Continue',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ),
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

  Widget _buildWelcomePage(GitaPalette p) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 12),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: (constraints.maxHeight - 24).clamp(0.0, double.infinity),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 84,
                  height: 84,
                  decoration: BoxDecoration(
                    color: p.accentSoft,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: p.accent.withValues(alpha: 0.45),
                      width: 1.5,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      'ॐ',
                      style: TextStyle(
                        color: p.accent,
                        fontSize: 40,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 26),
                Text(
                  'Bhagavad Gita,\none shlok at a time.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: p.textPrimary,
                    fontSize: 31,
                    height: 1.18,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.6,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Replace mindless scrolling with timeless wisdom. Swipe through all 701 shloks offline, in your language, and keep today’s shlok right on your Home Screen.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: p.textSecondary,
                    fontSize: 15,
                    height: 1.52,
                  ),
                ),
                const SizedBox(height: 26),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    _FeatureChip(
                      icon: Icons.swipe_vertical_rounded,
                      label: 'Swipe Feed',
                      palette: p,
                    ),
                    _FeatureChip(
                      icon: Icons.translate_rounded,
                      label: '9 Languages',
                      palette: p,
                    ),
                    _FeatureChip(
                      icon: Icons.widgets_rounded,
                      label: 'Home Widget',
                      palette: p,
                    ),
                    _FeatureChip(
                      icon: Icons.offline_bolt_rounded,
                      label: '100% Offline',
                      palette: p,
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildLanguagePage(GitaPalette p) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 12),
          Text(
            'Choose your\npreferred language',
            style: TextStyle(
              color: p.textPrimary,
              fontSize: 27,
              height: 1.2,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'All 18 chapters and 701 shloks are bundled locally. You can switch languages anytime with one tap.',
            style: TextStyle(
              color: p.textSecondary,
              fontSize: 14,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 18),
          Expanded(
            child: GridView.builder(
              itemCount: GitaLanguage.values.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 1.15,
              ),
              itemBuilder: (context, index) {
                final lang = GitaLanguage.values[index];
                final selected = lang == _selectedLanguage;
                return GestureDetector(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() => _selectedLanguage = lang);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: selected
                          ? p.accent.withValues(alpha: 0.18)
                          : p.surface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: selected ? p.accent : p.surfaceBorder,
                        width: selected ? 1.8 : 1.0,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          lang.nativeName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: selected ? p.accent : p.textPrimary,
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          lang.englishName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: p.textMuted,
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRhythmPage(GitaPalette p) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'How would you like\nto scroll the Gita?',
            style: TextStyle(
              color: p.textPrimary,
              fontSize: 27,
              height: 1.2,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Swipe up for the next shlok, double-tap to save, or add the Home Screen widget to carry wisdom all day.',
            style: TextStyle(
              color: p.textSecondary,
              fontSize: 14,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 22),
          _RhythmOptionCard(
            selected: _selectedOrder == FeedOrderMode.discovery,
            icon: Icons.auto_awesome_rounded,
            title: 'Discovery Flow (Recommended)',
            description:
                'Start with the most beloved shloks like BG 2.47, then flow effortlessly through daily discoveries.',
            accent: p.accent,
            surface: p.surface,
            border: p.surfaceBorder,
            textPrimary: p.textPrimary,
            textSecondary: p.textSecondary,
            onTap: () {
              HapticFeedback.selectionClick();
              setState(() => _selectedOrder = FeedOrderMode.discovery);
            },
          ),
          const SizedBox(height: 14),
          _RhythmOptionCard(
            selected: _selectedOrder == FeedOrderMode.sequential,
            icon: Icons.menu_book_rounded,
            title: 'Sequential Journey (1.1 → 18.78)',
            description:
                'Read chapter by chapter from Kurukshetra to Moksha Sanyasa Yoga, tracking every verse.',
            accent: p.accent,
            surface: p.surface,
            border: p.surfaceBorder,
            textPrimary: p.textPrimary,
            textSecondary: p.textSecondary,
            onTap: () {
              HapticFeedback.selectionClick();
              setState(() => _selectedOrder = FeedOrderMode.sequential);
            },
          ),
        ],
      ),
    );
  }
}

class _FeatureChip extends StatelessWidget {
  const _FeatureChip({
    required this.icon,
    required this.label,
    required this.palette,
  });

  final IconData icon;
  final String label;
  final GitaPalette palette;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: palette.surfaceBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: palette.accent),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: palette.textPrimary,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _RhythmOptionCard extends StatelessWidget {
  const _RhythmOptionCard({
    required this.selected,
    required this.icon,
    required this.title,
    required this.description,
    required this.accent,
    required this.surface,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
    required this.onTap,
  });

  final bool selected;
  final IconData icon;
  final String title;
  final String description;
  final Color accent;
  final Color surface;
  final Color border;
  final Color textPrimary;
  final Color textSecondary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: selected ? accent.withValues(alpha: 0.14) : surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? accent : border,
            width: selected ? 1.8 : 1.0,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: accent, size: 21),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: textPrimary,
                      fontSize: 15.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: TextStyle(
                      color: textSecondary,
                      fontSize: 13.2,
                      height: 1.45,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
