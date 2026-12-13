import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../models/gita_models.dart';
import '../services/gita_controller.dart';

enum _ShareAspect {
  square('Square (1:1)', 1.0),
  story('Story (9:16)', 9 / 14);

  const _ShareAspect(this.label, this.ratio);
  final String label;
  final double ratio;
}

/// Aesthetic Share Card Studio: lets users export any shlok as a crisp
/// 1:1 (WhatsApp / Messages) or 9:16 (Instagram Story) PNG image card,
/// or share/copy clean formatted text in one tap.
Future<void> showShareCardSheet(
  BuildContext context,
  GitaController controller,
  GitaShlok shlok,
) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    constraints: const BoxConstraints(maxWidth: 540),
    builder: (ctx) => _ShareCardSheet(controller: controller, shlok: shlok),
  );
}

class _ShareCardSheet extends StatefulWidget {
  const _ShareCardSheet({required this.controller, required this.shlok});

  final GitaController controller;
  final GitaShlok shlok;

  @override
  State<_ShareCardSheet> createState() => _ShareCardSheetState();
}

class _ShareCardSheetState extends State<_ShareCardSheet> {
  final GlobalKey _cardKey = GlobalKey();
  _ShareAspect _aspect = _ShareAspect.square;
  bool _exporting = false;

  String _formattedText() {
    final c = widget.controller;
    final shlok = widget.shlok;
    final tr = c.language == GitaLanguage.sanskrit
        ? shlok.transliteration
        : c.translationFor(shlok);
    return [
      'ॐ  Bhagavad Gita · BG ${shlok.id} (${c.chapterTitleFor(shlok.chapter)})',
      '',
      shlok.sanskrit,
      '',
      tr,
      '',
      '— Bhagavad Gita, one shlok at a time',
    ].join('\n');
  }

  Rect _shareOrigin() {
    final renderBox = context.findRenderObject() as RenderBox?;
    if (renderBox != null && renderBox.hasSize && !renderBox.size.isEmpty) {
      final offset = renderBox.localToGlobal(Offset.zero);
      final rect = offset & renderBox.size;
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

  Future<void> _shareAsImage() async {
    if (_exporting) return;
    HapticFeedback.mediumImpact();
    if (kIsWeb) {
      await _shareAsText();
      return;
    }

    final origin = _shareOrigin();
    setState(() => _exporting = true);
    try {
      final boundary =
          _cardKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) {
        await _shareAsText();
        return;
      }
      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) {
        await _shareAsText();
        return;
      }
      final dir = await getTemporaryDirectory();
      final file = File(
        '${dir.path}/bhagavad_gita_${widget.shlok.id.replaceAll('.', '_')}.png',
      );
      await file.writeAsBytes(byteData.buffer.asUint8List());
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path, mimeType: 'image/png')],
          text: 'ॐ Bhagavad Gita · BG ${widget.shlok.id}',
          sharePositionOrigin: origin,
        ),
      );
    } catch (e) {
      debugPrint('Share image card error: $e');
      if (mounted) await _shareAsText();
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  Future<void> _shareAsText() async {
    HapticFeedback.lightImpact();
    final origin = _shareOrigin();
    await SharePlus.instance.share(
      ShareParams(
        text: _formattedText(),
        sharePositionOrigin: origin,
      ),
    );
  }

  Future<void> _copyText() async {
    HapticFeedback.lightImpact();
    await Clipboard.setData(ClipboardData(text: _formattedText()));
    if (!mounted) return;
    final p = widget.controller.palette;
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: p.bgMiddle,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: p.accent.withValues(alpha: 0.45)),
          ),
          content: Text(
            'BG ${widget.shlok.id} copied',
            style: TextStyle(color: p.textPrimary, fontWeight: FontWeight.w600),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final p = c.palette;
    final s = c.strings;
    final shlok = widget.shlok;
    final translation = c.language == GitaLanguage.sanskrit
        ? shlok.transliteration
        : c.translationFor(shlok);

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.88,
      ),
      child: Container(
        decoration: BoxDecoration(
          color: p.bgMiddle,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          border: Border.all(color: p.surfaceBorder),
        ),
        padding: EdgeInsets.fromLTRB(
          20,
          12,
          20,
          MediaQuery.of(context).padding.bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: p.textMuted.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Text(
                    s.shareCardTitle,
                    style: TextStyle(
                      color: p.textPrimary,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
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

            // Aspect ratio toggle (WhatsApp Square vs Instagram Story)
            Row(
              children: _ShareAspect.values.map((aspect) {
                final selected = aspect == _aspect;
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      right: aspect == _ShareAspect.square ? 8 : 0,
                    ),
                    child: GestureDetector(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() => _aspect = aspect);
                      },
                      child: Container(
                        height: 42,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: selected ? p.accentSoft : p.surface,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: selected ? p.accent : p.surfaceBorder,
                          ),
                        ),
                        child: Text(
                          aspect.label,
                          style: TextStyle(
                            color: selected ? p.accent : p.textSecondary,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),

            // Live Exportable Quote Card Preview
            Flexible(
              child: SingleChildScrollView(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 320),
                    child: AspectRatio(
                      aspectRatio: _aspect.ratio,
                      child: RepaintBoundary(
                        key: _cardKey,
                        child: Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [p.bgTop, p.bgMiddle, p.bgBottom],
                            ),
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: p.accent.withValues(alpha: 0.45),
                              width: 1.4,
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    'ॐ  BG ${shlok.id}',
                                    style: TextStyle(
                                      color: p.accent,
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 1.0,
                                    ),
                                  ),
                                ],
                              ),
                              Flexible(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 10,
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        shlok.sanskrit,
                                        maxLines: _aspect == _ShareAspect.story
                                            ? 4
                                            : 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: p.sanskritColor,
                                          fontSize: 13.5,
                                          height: 1.5,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                      Container(
                                        width: 34,
                                        height: 2,
                                        color: p.accent,
                                      ),
                                      const SizedBox(height: 10),
                                      Flexible(
                                        child: Text(
                                          translation,
                                          maxLines:
                                              _aspect == _ShareAspect.story
                                                  ? 8
                                                  : 5,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            color: p.textPrimary,
                                            fontSize: 15,
                                            height: 1.48,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      'Bhagavad Gita',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: p.textMuted,
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w600,
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Primary CTA: Share Visual Image Card
            SizedBox(
              width: double.infinity,
              height: 52,
              child: FilledButton.icon(
                onPressed: _exporting ? null : _shareAsImage,
                icon: _exporting
                    ? SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: p.isDark ? Colors.black : Colors.white,
                        ),
                      )
                    : const Icon(Icons.image_outlined, size: 20),
                label: Text(
                  s.shareAsImage,
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                  ),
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
            const SizedBox(height: 10),

            // Secondary accessible row: Share Text + Copy
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 48,
                    child: OutlinedButton.icon(
                      onPressed: _shareAsText,
                      icon: Icon(
                        Icons.ios_share_rounded,
                        size: 18,
                        color: p.textPrimary,
                      ),
                      label: Text(
                        s.shareAsText,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: p.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: p.surfaceBorder),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: SizedBox(
                    height: 48,
                    child: OutlinedButton.icon(
                      onPressed: _copyText,
                      icon: Icon(
                        Icons.copy_rounded,
                        size: 18,
                        color: p.textPrimary,
                      ),
                      label: Text(
                        s.copyText,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: p.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: p.surfaceBorder),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
