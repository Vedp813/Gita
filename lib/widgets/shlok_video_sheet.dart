import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';
import 'package:webview_flutter_wkwebview/webview_flutter_wkwebview.dart';

import '../models/gita_models.dart';
import '../services/gita_controller.dart';
import '../services/shlok_video_engine.dart';

/// Extracts the 11-character YouTube video ID from Shorts, watch, share, or embed URLs.
String? extractYouTubeVideoId(String rawUrl) => extractYouTubeId(rawUrl);

/// Pure, caption-free full-screen embedded YouTube Short / Video player.
/// Powered by [ShlokVideoEngine] so the persistent WebView + YouTube IFrame API +
/// pre-buffered video stream + cached `9:16` poster open near-instantly on tap.
Future<void> showShlokVideoSheet(
  BuildContext context,
  GitaController controller,
  GitaShlok shlok,
) async {
  final url = controller.videoUrlFor(shlok);
  if (url == null || url.isEmpty) return;

  final ytId = extractYouTubeId(url);
  if (ytId != null && ShlokVideoEngine.instance.isSupported) {
    unawaited(ShlokVideoEngine.instance.acquireForFullscreen(ytId));
  }

  await Navigator.of(context).push<void>(
    PageRouteBuilder<void>(
      opaque: true,
      fullscreenDialog: true,
      transitionDuration: const Duration(milliseconds: 180),
      reverseTransitionDuration: const Duration(milliseconds: 160),
      pageBuilder: (_, animation, _) {
        return FadeTransition(
          opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
          child: _ShlokVideoScreen(
            controller: controller,
            videoUrl: url,
            ytId: ytId,
          ),
        );
      },
    ),
  );

  if (ytId != null && ShlokVideoEngine.instance.isSupported) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(
        ShlokVideoEngine.instance.releaseFromFullscreen(
          nextPrewarmUrl: controller.videoUrlFor(controller.currentShlok),
        ),
      );
    });
  }
}

class _ShlokVideoScreen extends StatefulWidget {
  const _ShlokVideoScreen({
    required this.controller,
    required this.videoUrl,
    required this.ytId,
  });

  final GitaController controller;
  final String videoUrl;
  final String? ytId;

  @override
  State<_ShlokVideoScreen> createState() => _ShlokVideoScreenState();
}

class _ShlokVideoScreenState extends State<_ShlokVideoScreen> {
  final ShlokVideoEngine _engine = ShlokVideoEngine.instance;

  /// Deferred by 1 frame (8ms at 120Hz) so `HomeShell`'s 1x1 background host
  /// unmounts its PlatformView cleanly on frame 0 before fullscreen mounts on frame 1.
  bool _attachWarmWebView = false;

  /// Fallback controller only used for non-YouTube custom HTTPS video URLs.
  WebViewController? _fallbackController;
  bool _fallbackLoading = true;

  @override
  void initState() {
    super.initState();
    if (widget.ytId != null && _engine.isSupported) {
      final targetYtId = widget.ytId!;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        setState(() => _attachWarmWebView = true);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            unawaited(_engine.onFullscreenViewAttached(targetYtId));
          }
        });
      });
    } else if (!kIsWeb && widget.ytId == null) {
      _initCustomFallbackUrl();
    } else {
      _fallbackLoading = false;
    }
  }

  Future<void> _initCustomFallbackUrl() async {
    try {
      late final PlatformWebViewControllerCreationParams params;
      if (WebViewPlatform.instance is WebKitWebViewPlatform) {
        params = WebKitWebViewControllerCreationParams(
          allowsInlineMediaPlayback: true,
          mediaTypesRequiringUserAction: const <PlaybackMediaTypes>{},
        );
      } else {
        params = const PlatformWebViewControllerCreationParams();
      }
      final wc = WebViewController.fromPlatformCreationParams(params)
        ..setJavaScriptMode(JavaScriptMode.unrestricted)
        ..setBackgroundColor(Colors.black)
        ..setNavigationDelegate(
          NavigationDelegate(
            onPageFinished: (_) {
              if (mounted) setState(() => _fallbackLoading = false);
            },
            onWebResourceError: (_) {
              if (mounted) setState(() => _fallbackLoading = false);
            },
          ),
        );
      if (wc.platform is AndroidWebViewController) {
        (wc.platform as AndroidWebViewController)
            .setMediaPlaybackRequiresUserGesture(false);
      }
      await wc.loadRequest(
        Uri.parse(widget.videoUrl.trim()),
        headers: const {'Referer': 'https://gita-reader.app/'},
      );
      if (mounted) {
        setState(() => _fallbackController = wc);
      }
    } catch (_) {
      if (mounted) {
        setState(() => _fallbackLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.controller.palette;
    final ytId = widget.ytId;

    return Scaffold(
      key: const ValueKey('embedded_shlok_video_screen'),
      backgroundColor: Colors.black,
      body: ListenableBuilder(
        listenable: _engine,
        builder: (context, _) {
          final warmController = _engine.controller;
          final isPlaying = ytId != null && _engine.isActivelyPlaying(ytId);
          final cachedPoster =
              ytId != null ? _engine.getMemoryPoster(ytId) : null;

          return Stack(
            fit: StackFit.expand,
            children: [
              // 1. Pre-warmed persistent YouTube Short player
              if (ytId != null &&
                  _attachWarmWebView &&
                  warmController != null)
                SafeArea(
                  child: WebViewWidget(controller: warmController),
                )
              else if (ytId == null && _fallbackController != null)
                SafeArea(
                  child: WebViewWidget(controller: _fallbackController!),
                ),

              // 2. Client-side cached 9:16 vertical Short poster frame:
              //    Eliminates any cold black screen and cross-fades out smoothly
              //    the exact millisecond the video frames start playing!
              if (ytId != null)
                IgnorePointer(
                  child: AnimatedOpacity(
                    opacity: isPlaying ? 0.0 : 1.0,
                    duration: const Duration(milliseconds: 140),
                    curve: Curves.easeOut,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        if (cachedPoster != null)
                          SafeArea(
                            child: Image.memory(
                              cachedPoster,
                              fit: BoxFit.contain,
                              gaplessPlayback: true,
                              filterQuality: FilterQuality.medium,
                            ),
                          )
                        else
                          const ColoredBox(color: Colors.black),
                        Center(
                          child: Container(
                            width: 54,
                            height: 54,
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.48),
                              shape: BoxShape.circle,
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: CircularProgressIndicator(
                                color: p.accent,
                                strokeWidth: 2.4,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else if (_fallbackLoading)
                Center(
                  child: CircularProgressIndicator(
                    color: p.accent,
                    strokeWidth: 2.5,
                  ),
                ),

              // 3. Pure minimal Close control (zero caption overlays over the video)
              Positioned(
                top: 0,
                left: 0,
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Tooltip(
                      message: 'Close',
                      child: GestureDetector(
                        onTap: () => Navigator.of(context).pop(),
                        child: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.62),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.22),
                            ),
                          ),
                          child: const Icon(
                            Icons.close_rounded,
                            color: Colors.white,
                            size: 22,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
