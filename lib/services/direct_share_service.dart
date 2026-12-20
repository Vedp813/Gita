import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../models/gita_models.dart';
import 'gita_controller.dart';

/// 1-Tap Direct Share Service:
/// Never prompts the user with an intermediate "what to share" popup.
/// Immediately renders a branded 1080x1080 Shlok Image Card PNG offscreen
/// (carrying the Sanskrit + Shlok translation visually) and opens the native OS
/// Share Sheet with:
///   1) Rendered Shlok Image PNG
///   2) Non-redundant Deeper Insight + Today's Takeaway hook message
///   3) Google Play Store app link
class DirectShareService {
  DirectShareService._();

  static const String playStoreUrl =
      'https://play.google.com/store/apps/details?id=com.app.gita.bhagavad_gita';

  static String _conciseInsightLead(String text, {int maxChars = 260}) {
    final cleaned = text.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (cleaned.length <= maxChars) return cleaned;
    // Cut cleanly at sentence boundary if possible
    final window = cleaned.substring(0, maxChars);
    final lastPeriod = window.lastIndexOf(RegExp(r'[\.।!?]'));
    if (lastPeriod >= 80) {
      return window.substring(0, lastPeriod + 1).trim();
    }
    final lastSpace = window.lastIndexOf(' ');
    if (lastSpace > 80) {
      return '${window.substring(0, lastSpace).trim()}...';
    }
    return '$window...';
  }

  /// Builds a curiosity-hooking, non-redundant share message containing the
  /// shlok's Deeper Insight + Takeaway + Play Store URL (avoiding repeating
  /// the raw verse text already visible on the shared image card).
  static String buildShareCaption(GitaController controller, GitaShlok shlok) {
    final s = controller.strings;
    final insight = controller.deepInsightFor(shlok);
    final lead = _conciseInsightLead(insight.simpleWords);
    final takeaway = insight.lifeTakeaway.trim();

    final lines = <String>[
      s.shareInsightHeader(shlok.id),
      '',
      lead,
      if (takeaway.isNotEmpty) ...[
        '',
        '💡 $takeaway',
      ],
      '',
      s.shareReadStoryCta,
      playStoreUrl,
    ];
    return lines.join('\n');
  }

  static Rect _originFromContext(BuildContext context) {
    final box = context.findRenderObject() as RenderBox?;
    if (box != null && box.hasSize && !box.size.isEmpty) {
      final offset = box.localToGlobal(Offset.zero);
      final rect = offset & box.size;
      if (rect.width > 0 && rect.height > 0) return rect;
    }
    final size = MediaQuery.sizeOf(context);
    return Rect.fromLTWH(
      (size.width * 0.5).clamp(1.0, size.width - 2),
      (size.height * 0.5).clamp(1.0, size.height - 2),
      1,
      1,
    );
  }

  static Future<void> shareShlokNow(
    BuildContext context,
    GitaController controller,
    GitaShlok shlok,
  ) async {
    HapticFeedback.mediumImpact();
    final origin = _originFromContext(context);
    final caption = buildShareCaption(controller, shlok);

    if (kIsWeb) {
      await SharePlus.instance.share(
        ShareParams(text: caption, sharePositionOrigin: origin),
      );
      return;
    }

    try {
      final pngBytes = await _renderCardPng(controller, shlok);
      final dir = await getTemporaryDirectory();
      final file = File(
        '${dir.path}/gita_${shlok.id.replaceAll('.', '_')}.png',
      );
      await file.writeAsBytes(pngBytes, flush: true);

      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path, mimeType: 'image/png')],
          text: caption,
          sharePositionOrigin: origin,
        ),
      );
    } catch (e) {
      debugPrint('DirectShareService fallback to text share: $e');
      await SharePlus.instance.share(
        ShareParams(text: caption, sharePositionOrigin: origin),
      );
    }
  }

  static Future<Uint8List> _renderCardPng(
    GitaController controller,
    GitaShlok shlok,
  ) async {
    const double size = 1080;
    const double pad = 88;
    const double contentWidth = size - pad * 2;
    final p = controller.palette;
    final isSanskritOnly = controller.language == GitaLanguage.sanskrit;
    final translation = controller.translationFor(shlok);

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder, const Rect.fromLTWH(0, 0, size, size));

    // 1. Theme Gradient Background
    final bgPaint = Paint()
      ..shader = ui.Gradient.linear(
        const Offset(0, 0),
        const Offset(size, size),
        [p.bgTop, p.bgMiddle, p.bgBottom],
        const [0.0, 0.55, 1.0],
      );
    canvas.drawRect(const Rect.fromLTWH(0, 0, size, size), bgPaint);

    // 2. Subtle Radial Aura
    final auraPaint = Paint()
      ..shader = ui.Gradient.radial(
        const Offset(size * 0.5, size * 0.35),
        size * 0.55,
        [
          p.auraColor.withValues(alpha: p.isDark ? 0.16 : 0.12),
          p.auraColor.withValues(alpha: 0.0),
        ],
      );
    canvas.drawRect(const Rect.fromLTWH(0, 0, size, size), auraPaint);

    // 3. Subtle Inner Frame Border
    final borderPaint = Paint()
      ..color = p.accent.withValues(alpha: 0.38)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(34, 34, size - 68, size - 68),
        const Radius.circular(44),
      ),
      borderPaint,
    );

    // 4. Top Badge: "ॐ  BG X.Y"
    final badgePainter = TextPainter(
      text: TextSpan(
        text: 'ॐ  BG ${shlok.id}',
        style: TextStyle(
          color: p.accent,
          fontSize: 34,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.4,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: contentWidth - 140);
    badgePainter.paint(canvas, const Offset(pad, pad));

    // Upgraded Little Krishna Emblem top-right
    try {
      final rawMascot = await rootBundle
          .load('assets/images/little_krishna_widget_avatar.png');
      final codec = await ui.instantiateImageCodec(
        rawMascot.buffer.asUint8List(),
        targetWidth: 104,
        targetHeight: 104,
      );
      final frame = await codec.getNextFrame();
      canvas.drawImage(
        frame.image,
        const Offset(size - pad - 96, pad - 20),
        Paint()..filterQuality = FilterQuality.high,
      );
    } catch (_) {}

    // 5. Center Content: Sanskrit + Golden Divider + Translation
    final sanskritFontSize = shlok.sanskrit.length > 140 ? 34.0 : 38.0;
    final sanskritPainter = TextPainter(
      text: TextSpan(
        text: shlok.sanskrit,
        style: TextStyle(
          color: p.sanskritColor,
          fontSize: sanskritFontSize,
          height: 1.55,
          fontWeight: FontWeight.w600,
        ),
      ),
      maxLines: isSanskritOnly ? 10 : 4,
      ellipsis: '…',
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: contentWidth);

    final trFontSize = translation.length > 360
        ? 34.0
        : translation.length > 220
            ? 38.0
            : 43.0;
    final trPainter = isSanskritOnly
        ? null
        : (TextPainter(
            text: TextSpan(
              text: translation,
              style: TextStyle(
                color: p.textPrimary,
                fontSize: trFontSize,
                height: 1.48,
                fontWeight: FontWeight.w500,
              ),
            ),
            maxLines: 9,
            ellipsis: '…',
            textDirection: TextDirection.ltr,
          )..layout(maxWidth: contentWidth));

    final blockHeight = sanskritPainter.height +
        (trPainter == null ? 0 : (64 + trPainter.height));
    var curY = ((size - blockHeight) * 0.52).clamp(180.0, 420.0);

    sanskritPainter.paint(canvas, Offset(pad, curY));
    curY += sanskritPainter.height;

    if (trPainter != null) {
      curY += 30;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(pad, curY, 96, 5),
          const Radius.circular(3),
        ),
        Paint()..color = p.accent,
      );
      curY += 34;
      trPainter.paint(canvas, Offset(pad, curY));
    }

    // 6. Clean Minimal Brand Footer: "Gita"
    final footerPainter = TextPainter(
      text: TextSpan(
        text: 'Gita',
        style: TextStyle(
          color: p.textMuted,
          fontSize: 30,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.6,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: contentWidth);
    footerPainter.paint(
      canvas,
      Offset(pad, size - pad - footerPainter.height),
    );

    final picture = recorder.endRecording();
    final img = await picture.toImage(size.toInt(), size.toInt());
    final byteData = await img.toByteData(format: ui.ImageByteFormat.png);
    return byteData!.buffer.asUint8List();
  }

  /// Renders and shares a 1080x1080 "Sampurna Gita · 18/18 Chapters Completed"
  /// golden achievement badge card PNG + Play Store link in 1 tap.
  static Future<void> shareCompletionBadgeNow(
    BuildContext context,
    GitaController controller,
  ) async {
    HapticFeedback.mediumImpact();
    final origin = _originFromContext(context);
    final caption = '${controller.strings.completionShareCaption}$playStoreUrl';

    if (kIsWeb) {
      await SharePlus.instance.share(
        ShareParams(text: caption, sharePositionOrigin: origin),
      );
      return;
    }

    try {
      final pngBytes = await _renderCompletionBadgePng(controller);
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/gita_sampurna_18_chapters_badge.png');
      await file.writeAsBytes(pngBytes, flush: true);

      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path, mimeType: 'image/png')],
          text: caption,
          sharePositionOrigin: origin,
        ),
      );
    } catch (e) {
      debugPrint('DirectShareService badge fallback to text share: $e');
      await SharePlus.instance.share(
        ShareParams(text: caption, sharePositionOrigin: origin),
      );
    }
  }

  static Future<Uint8List> _renderCompletionBadgePng(
    GitaController controller,
  ) async {
    const double size = 1080;
    const double pad = 88;
    const double contentWidth = size - pad * 2;
    final p = controller.palette;
    final s = controller.strings;

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder, const Rect.fromLTWH(0, 0, size, size));

    // Background gradient
    final bgPaint = Paint()
      ..shader = ui.Gradient.linear(
        const Offset(0, 0),
        const Offset(size, size),
        [p.bgTop, p.bgMiddle, p.bgBottom],
        const [0.0, 0.52, 1.0],
      );
    canvas.drawRect(const Rect.fromLTWH(0, 0, size, size), bgPaint);

    // Golden radial halo
    final haloPaint = Paint()
      ..shader = ui.Gradient.radial(
        const Offset(size * 0.5, size * 0.36),
        size * 0.45,
        [
          p.accent.withValues(alpha: 0.28),
          p.accent.withValues(alpha: 0.0),
        ],
      );
    canvas.drawRect(const Rect.fromLTWH(0, 0, size, size), haloPaint);

    // Double golden border frame
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(34, 34, size - 68, size - 68),
        const Radius.circular(44),
      ),
      Paint()
        ..color = p.accent.withValues(alpha: 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5,
    );

    // Central golden medallion ring
    const center = Offset(size * 0.5, 360);
    canvas.drawCircle(
      center,
      168,
      Paint()..color = p.accent.withValues(alpha: 0.14),
    );
    canvas.drawCircle(
      center,
      168,
      Paint()
        ..color = p.accent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5,
    );

    try {
      final rawMascot = await rootBundle
          .load('assets/images/little_krishna_mascot.png');
      final codec = await ui.instantiateImageCodec(
        rawMascot.buffer.asUint8List(),
        targetWidth: 230,
        targetHeight: 230,
      );
      final frame = await codec.getNextFrame();
      canvas.drawImage(
        frame.image,
        Offset(center.dx - frame.image.width / 2, center.dy - frame.image.height / 2),
        Paint()..filterQuality = FilterQuality.high,
      );
    } catch (_) {}

    // "18 / 18" gold pill below medallion
    final pillRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: const Offset(size * 0.5, 528), width: 220, height: 58),
      const Radius.circular(29),
    );
    canvas.drawRRect(pillRect, Paint()..color = p.accent);
    final pillText = TextPainter(
      text: TextSpan(
        text: '18 / 18  ·  701',
        style: TextStyle(
          color: p.isDark ? const Color(0xFF130E07) : Colors.white,
          fontSize: 27,
          fontWeight: FontWeight.w900,
          letterSpacing: 1.2,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    pillText.paint(
      canvas,
      Offset((size - pillText.width) * 0.5, 528 - pillText.height * 0.5),
    );

    // Overline + Title + Subtitle
    final overlinePainter = TextPainter(
      text: TextSpan(
        text: s.completionBadgeOverline,
        style: TextStyle(
          color: p.accent,
          fontSize: 24,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.8,
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: contentWidth);
    overlinePainter.paint(
      canvas,
      Offset((size - overlinePainter.width) * 0.5, 616),
    );

    final titlePainter = TextPainter(
      text: TextSpan(
        text: s.completionBadgeTitle,
        style: TextStyle(
          color: p.textPrimary,
          fontSize: 50,
          fontWeight: FontWeight.w800,
          height: 1.2,
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: contentWidth);
    titlePainter.paint(
      canvas,
      Offset((size - titlePainter.width) * 0.5, 668),
    );

    final subPainter = TextPainter(
      text: TextSpan(
        text: s.completionBadgeSubtitle,
        style: TextStyle(
          color: p.textMuted,
          fontSize: 31,
          height: 1.45,
          fontWeight: FontWeight.w500,
        ),
      ),
      maxLines: 3,
      ellipsis: '…',
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: contentWidth);
    subPainter.paint(
      canvas,
      Offset((size - subPainter.width) * 0.5, 684 + titlePainter.height),
    );

    final footerPainter = TextPainter(
      text: TextSpan(
        text: 'ॐ  Gita',
        style: TextStyle(
          color: p.accent,
          fontSize: 32,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.5,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    footerPainter.paint(
      canvas,
      Offset((size - footerPainter.width) * 0.5, size - pad - footerPainter.height + 16),
    );

    final picture = recorder.endRecording();
    final img = await picture.toImage(size.toInt(), size.toInt());
    final byteData = await img.toByteData(format: ui.ImageByteFormat.png);
    return byteData!.buffer.asUint8List();
  }
}
