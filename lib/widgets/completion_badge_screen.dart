import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/direct_share_service.dart';
import '../services/gita_controller.dart';
import 'ambient_canvas.dart';

/// Opens the full-screen "Sampurna Gita" achievement badge celebration screen
/// awarded once the reader completes all 18 chapters (all 701 shloks).
Future<void> showCompletionBadgeScreen(
  BuildContext context,
  GitaController controller,
) {
  return Navigator.of(context).push<void>(
    PageRouteBuilder<void>(
      opaque: true,
      fullscreenDialog: true,
      transitionDuration: const Duration(milliseconds: 340),
      pageBuilder: (ctx, animation, _) {
        return FadeTransition(
          opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
          child: GitaCompletionBadgeScreen(controller: controller),
        );
      },
    ),
  );
}

class GitaCompletionBadgeScreen extends StatefulWidget {
  const GitaCompletionBadgeScreen({
    super.key,
    required this.controller,
  });

  final GitaController controller;

  @override
  State<GitaCompletionBadgeScreen> createState() =>
      _GitaCompletionBadgeScreenState();
}

class _GitaCompletionBadgeScreenState extends State<GitaCompletionBadgeScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entranceController;
  late final Animation<double> _medallionScale;

  @override
  void initState() {
    super.initState();
    // Bounded entrance animation (completes cleanly in 650ms so pumpAndSettle never hangs!)
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    )..forward();
    _medallionScale = CurvedAnimation(
      parent: _entranceController,
      curve: Curves.easeOutBack,
    );
  }

  @override
  void dispose() {
    _entranceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final p = c.palette;
    final s = c.strings;
    final totalChapters = c.chapters.isEmpty ? 18 : c.chapters.length;
    final totalShloks = c.allShloks.isEmpty ? 701 : c.allShloks.length;

    return Scaffold(
      key: const ValueKey('sampurna_gita_badge_screen'),
      backgroundColor: p.bgBottom,
      body: AmbientCanvas(
        palette: p,
        chapterSeed: 18,
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                children: [
                  // Top dismiss bar
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        IconButton(
                          tooltip: 'Close',
                          onPressed: () {
                            HapticFeedback.selectionClick();
                            Navigator.of(context).pop();
                          },
                          icon: Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: p.surface,
                              shape: BoxShape.circle,
                              border: Border.all(color: p.surfaceBorder),
                            ),
                            child: Icon(
                              Icons.close_rounded,
                              color: p.textMuted,
                              size: 20,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(24, 4, 24, 16),
                      child: Column(
                        children: [
                          // 1. Sacred 18-Petal Golden Lotus Medallion Badge
                          ScaleTransition(
                            scale: _medallionScale,
                            child: SizedBox(
                              width: 248,
                              height: 256,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  // Ambient golden halo
                                  Container(
                                    width: 232,
                                    height: 232,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      gradient: RadialGradient(
                                        colors: [
                                          p.accent.withValues(
                                            alpha: p.isDark ? 0.28 : 0.22,
                                          ),
                                          p.accent.withValues(alpha: 0.06),
                                          Colors.transparent,
                                        ],
                                        stops: const [0.0, 0.62, 1.0],
                                      ),
                                    ),
                                  ),

                                  // 18-petal geometric lotus & chakra crest (1 petal per completed chapter!)
                                  CustomPaint(
                                    size: const Size(224, 224),
                                    painter: _EighteenChapterLotusBadgePainter(
                                      gold: p.accent,
                                      innerSurface: p.bgTop,
                                      isDark: p.isDark,
                                    ),
                                  ),

                                  // Joyful Little Krishna centerpiece inside medallion
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 6),
                                    child: Image.asset(
                                      'assets/images/little_krishna_mascot.png',
                                      width: 122,
                                      height: 122,
                                      fit: BoxFit.contain,
                                      filterQuality: FilterQuality.high,
                                    ),
                                  ),

                                  // Sculpted golden "18 / 18" crest ribbon at medallion base
                                  Positioned(
                                    bottom: 2,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 18,
                                        vertical: 7,
                                      ),
                                      decoration: BoxDecoration(
                                        color: p.accent,
                                        borderRadius: BorderRadius.circular(22),
                                        border: Border.all(
                                          color: p.isDark
                                              ? const Color(0xFFFFF0CF)
                                              : Colors.white,
                                          width: 1.5,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: p.accent.withValues(
                                              alpha: 0.36,
                                            ),
                                            blurRadius: 16,
                                            offset: const Offset(0, 5),
                                          ),
                                        ],
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            Icons.workspace_premium_rounded,
                                            size: 17,
                                            color: p.isDark
                                                ? const Color(0xFF140E07)
                                                : Colors.white,
                                          ),
                                          const SizedBox(width: 6),
                                          Text(
                                            '$totalChapters / $totalChapters',
                                            style: TextStyle(
                                              color: p.isDark
                                                  ? const Color(0xFF140E07)
                                                  : Colors.white,
                                              fontSize: 13.5,
                                              fontWeight: FontWeight.w900,
                                              letterSpacing: 1.0,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          const SizedBox(height: 18),

                          // 2. Overline unlocked pill
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: p.accentSoft,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: p.accent.withValues(alpha: 0.45),
                              ),
                            ),
                            child: Text(
                              s.completionBadgeOverline,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: p.accent,
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.2,
                              ),
                            ),
                          ),

                          const SizedBox(height: 14),

                          // 3. Hero Achievement Title
                          Text(
                            s.completionBadgeTitle,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: p.textPrimary,
                              fontSize: 26,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.4,
                              height: 1.2,
                            ),
                          ),

                          const SizedBox(height: 10),

                          // 4. Warm congratulatory message
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            child: Text(
                              s.completionBadgeSubtitle,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: p.textMuted,
                                fontSize: 14.5,
                                height: 1.52,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),

                          const SizedBox(height: 24),

                          // 5. Three sacred milestone tiles (18/18 Chapters · 701 Shloks · Streak)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 16,
                            ),
                            decoration: BoxDecoration(
                              color: p.surface,
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(
                                color: p.accent.withValues(alpha: 0.35),
                              ),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: _MilestoneStatColumn(
                                    icon: Icons.menu_book_rounded,
                                    value: '$totalChapters / $totalChapters',
                                    label: s.navChapters,
                                    accent: p.accent,
                                    primary: p.textPrimary,
                                    muted: p.textMuted,
                                  ),
                                ),
                                Container(
                                  width: 1,
                                  height: 40,
                                  color: p.surfaceBorder,
                                ),
                                Expanded(
                                  child: _MilestoneStatColumn(
                                    icon: Icons.auto_awesome_rounded,
                                    value: '$totalShloks',
                                    label: s.navShlok,
                                    accent: p.accent,
                                    primary: p.textPrimary,
                                    muted: p.textMuted,
                                  ),
                                ),
                                Container(
                                  width: 1,
                                  height: 40,
                                  color: p.surfaceBorder,
                                ),
                                Expanded(
                                  child: _MilestoneStatColumn(
                                    icon: Icons.local_fire_department_rounded,
                                    value: '${c.longestStreak}d',
                                    label: s.bestStreak,
                                    accent: p.accent,
                                    primary: p.textPrimary,
                                    muted: p.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Ergonomic bottom thumb-zone actions: Share Achievement + Continue Journey
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 18),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Builder(
                          builder: (btnCtx) => SizedBox(
                            width: double.infinity,
                            height: 52,
                            child: FilledButton.icon(
                              key: const ValueKey('share_completion_badge_cta'),
                              style: FilledButton.styleFrom(
                                backgroundColor: p.accent,
                                foregroundColor: p.isDark
                                    ? const Color(0xFF140E07)
                                    : Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                elevation: 0,
                              ),
                              onPressed: () =>
                                  DirectShareService.shareCompletionBadgeNow(
                                btnCtx,
                                c,
                              ),
                              icon: const Icon(Icons.ios_share_rounded, size: 19),
                              label: Text(
                                s.completionShareButton,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: TextButton(
                            key: const ValueKey('continue_after_badge_cta'),
                            style: TextButton.styleFrom(
                              foregroundColor: p.textPrimary,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                                side: BorderSide(color: p.surfaceBorder),
                              ),
                            ),
                            onPressed: () {
                              HapticFeedback.selectionClick();
                              Navigator.of(context).pop();
                            },
                            child: Text(
                              s.completionContinueButton,
                              style: const TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w700,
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

class _MilestoneStatColumn extends StatelessWidget {
  const _MilestoneStatColumn({
    required this.icon,
    required this.value,
    required this.label,
    required this.accent,
    required this.primary,
    required this.muted,
  });

  final IconData icon;
  final String value;
  final String label;
  final Color accent;
  final Color primary;
  final Color muted;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: accent),
        const SizedBox(height: 6),
        Text(
          value,
          style: TextStyle(
            color: primary,
            fontSize: 17.5,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: muted,
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

/// Custom-painted 18-petal sacred golden lotus & mandala medallion where each
/// of the 18 outer lotus petals symbolizes one completed chapter of the Gita.
class _EighteenChapterLotusBadgePainter extends CustomPainter {
  const _EighteenChapterLotusBadgePainter({
    required this.gold,
    required this.innerSurface,
    required this.isDark,
  });

  final Color gold;
  final Color innerSurface;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outerR = size.width / 2 - 4;
    final innerRingR = outerR * 0.74;

    final petalFill = Paint()
      ..color = gold.withValues(alpha: isDark ? 0.20 : 0.16)
      ..style = PaintingStyle.fill;
    final petalStroke = Paint()
      ..color = gold.withValues(alpha: 0.78)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;

    // Draw 18 sacred lotus petals around the medallion (1 per Gita chapter)
    const petals = 18;
    for (var i = 0; i < petals; i++) {
      final angle = (i * 2 * math.pi / petals) - math.pi / 2;
      const halfSpread = math.pi / petals * 0.86;
      final baseLeft = Offset(
        center.dx + innerRingR * math.cos(angle - halfSpread),
        center.dy + innerRingR * math.sin(angle - halfSpread),
      );
      final baseRight = Offset(
        center.dx + innerRingR * math.cos(angle + halfSpread),
        center.dy + innerRingR * math.sin(angle + halfSpread),
      );
      final tip = Offset(
        center.dx + outerR * math.cos(angle),
        center.dy + outerR * math.sin(angle),
      );
      final ctrlLeft = Offset(
        center.dx + (outerR * 0.94) * math.cos(angle - halfSpread * 0.55),
        center.dy + (outerR * 0.94) * math.sin(angle - halfSpread * 0.55),
      );
      final ctrlRight = Offset(
        center.dx + (outerR * 0.94) * math.cos(angle + halfSpread * 0.55),
        center.dy + (outerR * 0.94) * math.sin(angle + halfSpread * 0.55),
      );

      final path = Path()
        ..moveTo(baseLeft.dx, baseLeft.dy)
        ..quadraticBezierTo(ctrlLeft.dx, ctrlLeft.dy, tip.dx, tip.dy)
        ..quadraticBezierTo(
          ctrlRight.dx,
          ctrlRight.dy,
          baseRight.dx,
          baseRight.dy,
        )
        ..close();

      canvas.drawPath(path, petalFill);
      canvas.drawPath(path, petalStroke);
    }

    // Inner sanctuary disc
    canvas.drawCircle(
      center,
      innerRingR + 2,
      Paint()..color = innerSurface,
    );
    canvas.drawCircle(
      center,
      innerRingR + 2,
      Paint()
        ..shader = RadialGradient(
          colors: [
            gold.withValues(alpha: isDark ? 0.22 : 0.14),
            gold.withValues(alpha: 0.03),
          ],
        ).createShader(Rect.fromCircle(center: center, radius: innerRingR + 2)),
    );

    // Double golden concentric medallion rim
    canvas.drawCircle(
      center,
      innerRingR + 2,
      Paint()
        ..color = gold
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6,
    );
    canvas.drawCircle(
      center,
      innerRingR - 6,
      Paint()
        ..color = gold.withValues(alpha: 0.42)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1,
    );
  }

  @override
  bool shouldRepaint(covariant _EighteenChapterLotusBadgePainter oldDelegate) {
    return oldDelegate.gold != gold ||
        oldDelegate.innerSurface != innerSurface ||
        oldDelegate.isDark != isDark;
  }
}
