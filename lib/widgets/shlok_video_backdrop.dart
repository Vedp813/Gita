import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../models/gita_models.dart';
import '../theme/gita_themes.dart';

/// Subtle, lifecycle-safe embedded 9:16 vertical video layer that plays behind
/// the active shlok when a verse/chapter/ambient video is configured.
/// Gracefully renders nothing (revealing AmbientCanvas) when disabled, on light
/// parchment mode, or in headless test environments.
class ShlokVideoBackdrop extends StatefulWidget {
  const ShlokVideoBackdrop({
    super.key,
    required this.entry,
    required this.palette,
    required this.enabled,
    required this.isActivePage,
  });

  final ShlokVideoEntry? entry;
  final GitaPalette palette;
  final bool enabled;
  final bool isActivePage;

  @override
  State<ShlokVideoBackdrop> createState() => _ShlokVideoBackdropState();
}

class _ShlokVideoBackdropState extends State<ShlokVideoBackdrop> {
  VideoPlayerController? _controller;
  bool _ready = false;
  String? _loadedSource;

  @override
  void initState() {
    super.initState();
    _syncPlayer();
  }

  @override
  void didUpdateWidget(covariant ShlokVideoBackdrop oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.entry?.source != widget.entry?.source ||
        oldWidget.enabled != widget.enabled ||
        oldWidget.isActivePage != widget.isActivePage ||
        oldWidget.palette.isDark != widget.palette.isDark) {
      _syncPlayer();
    }
  }

  Future<void> _syncPlayer() async {
    final entry = widget.entry;
    // Only render video over the Shlok feed when a dedicated verse/chapter video
    // is configured (`!entry.isAmbientFallback`), so all 5 themes (Midnight Saffron,
    // Sacred Parchment, Kurukshetra Dusk, Vrindavan Dawn, Pure Obsidian) display
    // their true AmbientCanvas colors without being tinted brown by the fallback loop.
    final shouldPlay = widget.enabled &&
        widget.isActivePage &&
        entry != null &&
        entry.source.isNotEmpty &&
        !entry.isAmbientFallback;

    if (!shouldPlay) {
      if (_controller != null && _ready) {
        _controller!.pause();
      }
      return;
    }

    if (_loadedSource == entry.source && _controller != null && _ready) {
      _controller!.play();
      return;
    }

    await _disposePlayer();
    _loadedSource = entry.source;
    try {
      final vc = entry.isNetwork
          ? VideoPlayerController.networkUrl(Uri.parse(entry.source))
          : VideoPlayerController.asset(entry.source);
      _controller = vc;
      await vc.initialize();
      await vc.setLooping(true);
      // Ambient feed backdrop stays softly muted until user opens Watch mode
      await vc.setVolume(0.0);
      if (mounted && widget.isActivePage && widget.enabled) {
        await vc.play();
        setState(() => _ready = true);
      }
    } catch (_) {
      // Safe fallback to AmbientCanvas in widget tests or unsupported codecs
      if (mounted) {
        setState(() => _ready = false);
      }
    }
  }

  Future<void> _disposePlayer() async {
    final old = _controller;
    _controller = null;
    _ready = false;
    _loadedSource = null;
    await old?.dispose();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready ||
        _controller == null ||
        !widget.enabled ||
        (widget.entry?.isAmbientFallback ?? true)) {
      return const SizedBox.shrink();
    }

    return IgnorePointer(
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 450),
        opacity: widget.isActivePage ? 0.65 : 0.0,
        child: Stack(
          fit: StackFit.expand,
          children: [
            FittedBox(
              fit: BoxFit.cover,
              child: SizedBox(
                width: _controller!.value.size.width,
                height: _controller!.value.size.height,
                child: VideoPlayer(_controller!),
              ),
            ),
            // Gentle scrim preserving WCAG AAA text legibility over any video
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    widget.palette.bgTop.withValues(alpha: 0.45),
                    widget.palette.bgMiddle.withValues(alpha: 0.35),
                    widget.palette.bgBottom.withValues(alpha: 0.68),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
