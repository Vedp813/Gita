import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';

import '../models/gita_models.dart';
import '../services/gita_controller.dart';
import 'ambient_canvas.dart';

/// Full-screen vertical embedded video player for a shlok.
/// Plays mapped local asset `.mp4` or HTTPS stream from `assets/data/videos.json`,
/// falling back gracefully to `ambient_gita_loop.mp4` while custom videos are produced.
Future<void> showShlokVideoSheet(
  BuildContext context,
  GitaController controller,
  GitaShlok shlok,
) {
  return Navigator.of(context).push<void>(
    MaterialPageRoute(
      fullscreenDialog: true,
      builder: (_) => _ShlokVideoScreen(
        controller: controller,
        shlok: shlok,
      ),
    ),
  );
}

class _ShlokVideoScreen extends StatefulWidget {
  const _ShlokVideoScreen({
    required this.controller,
    required this.shlok,
  });

  final GitaController controller;
  final GitaShlok shlok;

  @override
  State<_ShlokVideoScreen> createState() => _ShlokVideoScreenState();
}

class _ShlokVideoScreenState extends State<_ShlokVideoScreen> {
  VideoPlayerController? _videoController;
  bool _initialized = false;
  bool _hasError = false;
  bool _muted = false;
  bool _hideTextOverlay = false;

  @override
  void initState() {
    super.initState();
    _initVideo();
  }

  Future<void> _initVideo() async {
    final entry = widget.controller.videoFor(widget.shlok);
    if (entry == null || entry.source.isEmpty) {
      setState(() => _hasError = true);
      return;
    }

    try {
      final vc = entry.isNetwork
          ? VideoPlayerController.networkUrl(Uri.parse(entry.source))
          : VideoPlayerController.asset(entry.source);
      _videoController = vc;
      await vc.initialize();
      await vc.setLooping(true);
      await vc.setVolume(_muted ? 0.0 : 1.0);
      await vc.play();
      if (mounted) {
        setState(() => _initialized = true);
      }
    } catch (_) {
      if (mounted) {
        setState(() => _hasError = true);
      }
    }
  }

  @override
  void dispose() {
    _videoController?.dispose();
    super.dispose();
  }

  void _togglePlayPause() {
    final vc = _videoController;
    if (vc == null || !_initialized) return;
    HapticFeedback.selectionClick();
    setState(() {
      if (vc.value.isPlaying) {
        vc.pause();
      } else {
        vc.play();
      }
    });
  }

  void _toggleMute() {
    final vc = _videoController;
    HapticFeedback.selectionClick();
    setState(() => _muted = !_muted);
    vc?.setVolume(_muted ? 0.0 : 1.0);
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final p = c.palette;
    final s = c.strings;
    final shlok = widget.shlok;
    final videoEntry = c.videoFor(shlok);
    final isAmbient = videoEntry?.isAmbientFallback ?? true;
    final translation = c.language == GitaLanguage.sanskrit
        ? shlok.transliteration
        : c.translationFor(shlok);

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Video surface or graceful ambient fallback (tinted to match active theme when using ambient loop)
          if (_initialized && _videoController != null && !_hasError)
            GestureDetector(
              onTap: _togglePlayPause,
              child: FittedBox(
                fit: BoxFit.cover,
                child: SizedBox(
                  width: _videoController!.value.size.width,
                  height: _videoController!.value.size.height,
                  child: isAmbient
                      ? ColorFiltered(
                          colorFilter: ColorFilter.mode(
                            p.isDark ? p.bgMiddle : p.accent,
                            BlendMode.color,
                          ),
                          child: VideoPlayer(_videoController!),
                        )
                      : VideoPlayer(_videoController!),
                ),
              ),
            )
          else
            AmbientCanvas(
              palette: p,
              chapterSeed: shlok.chapter,
              child: const SizedBox.expand(),
            ),

          // Soft vertical readability scrim
          IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.55),
                    Colors.black.withValues(alpha: 0.15),
                    Colors.black.withValues(alpha: 0.78),
                  ],
                  stops: const [0.0, 0.45, 1.0],
                ),
              ),
            ),
          ),

          // Top bar: Close + BG reference + Mute + Text overlay toggle
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
                child: Row(
                  children: [
                    _CircleControl(
                      tooltip: 'Close',
                      icon: Icons.close_rounded,
                      onTap: () => Navigator.of(context).pop(),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'BG ${shlok.id} · ${c.chapterTitleFor(shlok.chapter)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (isAmbient)
                            Text(
                              s.videoComingSoon,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.72),
                                fontSize: 11.5,
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    _CircleControl(
                      tooltip: _hideTextOverlay ? 'Show Text' : 'Pure Video',
                      icon: _hideTextOverlay
                          ? Icons.subtitles_outlined
                          : Icons.subtitles_rounded,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() => _hideTextOverlay = !_hideTextOverlay);
                      },
                    ),
                    const SizedBox(width: 8),
                    _CircleControl(
                      tooltip: _muted ? 'Unmute' : 'Mute',
                      icon: _muted
                          ? Icons.volume_off_rounded
                          : Icons.volume_up_rounded,
                      onTap: _toggleMute,
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Center large accessible Play/Pause tap control (shown when paused or loading)
          if (!_initialized || !(_videoController?.value.isPlaying ?? false))
            Center(
              child: GestureDetector(
                onTap: _togglePlayPause,
                child: Container(
                  width: 68,
                  height: 68,
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.55),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: p.accent.withValues(alpha: 0.8),
                      width: 1.5,
                    ),
                  ),
                  child: Icon(
                    Icons.play_arrow_rounded,
                    size: 36,
                    color: p.accent,
                  ),
                ),
              ),
            ),

          // Bottom Shlok Subtitle Card + Video Scrubber
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: SafeArea(
              top: false,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 620),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(22, 12, 22, 20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (!_hideTextOverlay) ...[
                          Text(
                            shlok.sanskrit,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: p.sanskritColor,
                              fontSize: 16 * c.fontScale,
                              height: 1.55,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            translation,
                            maxLines: 5,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 17 * c.fontScale,
                              height: 1.48,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],
                        if (_initialized && _videoController != null)
                          Row(
                            children: [
                              GestureDetector(
                                onTap: _togglePlayPause,
                                child: SizedBox(
                                  width: 44,
                                  height: 44,
                                  child: Icon(
                                    _videoController!.value.isPlaying
                                        ? Icons.pause_circle_filled_rounded
                                        : Icons.play_circle_filled_rounded,
                                    color: p.accent,
                                    size: 34,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(4),
                                  child: VideoProgressIndicator(
                                    _videoController!,
                                    allowScrubbing: true,
                                    colors: VideoProgressColors(
                                      playedColor: p.accent,
                                      bufferedColor:
                                          Colors.white.withValues(alpha: 0.25),
                                      backgroundColor:
                                          Colors.white.withValues(alpha: 0.14),
                                    ),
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
        ],
      ),
    );
  }
}

class _CircleControl extends StatelessWidget {
  const _CircleControl({
    required this.tooltip,
    required this.icon,
    required this.onTap,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.45),
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
          ),
          child: Icon(icon, color: Colors.white, size: 21),
        ),
      ),
    );
  }
}
