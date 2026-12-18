import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';
import 'package:webview_flutter_wkwebview/webview_flutter_wkwebview.dart';

import '../models/gita_models.dart';
import '../services/gita_controller.dart';

/// Pure, caption-free full-screen embedded YouTube Short / Video player.
/// Opens only when an explicit video link has been attached for the active
/// shlok and language (`en`, `hi`, `es` in v1).
Future<void> showShlokVideoSheet(
  BuildContext context,
  GitaController controller,
  GitaShlok shlok,
) {
  final url = controller.videoUrlFor(shlok);
  if (url == null || url.isEmpty) return Future.value();

  return Navigator.of(context).push<void>(
    MaterialPageRoute(
      fullscreenDialog: true,
      builder: (_) => _ShlokVideoScreen(
        controller: controller,
        videoUrl: url,
      ),
    ),
  );
}

/// Extracts the 11-character YouTube video ID from Shorts, watch, share, or embed URLs.
String? extractYouTubeVideoId(String rawUrl) {
  final trimmed = rawUrl.trim();
  if (trimmed.isEmpty) return null;

  final uri = Uri.tryParse(trimmed);
  if (uri == null) return null;

  final host = uri.host.toLowerCase();
  if (host.contains('youtu.be')) {
    final seg = uri.pathSegments.isNotEmpty ? uri.pathSegments.first : '';
    return seg.isNotEmpty ? seg : null;
  }
  if (host.contains('youtube.com') || host.contains('youtube-nocookie.com')) {
    final vParam = uri.queryParameters['v'];
    if (vParam != null && vParam.isNotEmpty) return vParam;

    final segs = uri.pathSegments;
    for (var i = 0; i < segs.length - 1; i++) {
      if (segs[i] == 'shorts' || segs[i] == 'embed' || segs[i] == 'live') {
        final id = segs[i + 1];
        if (id.isNotEmpty) return id;
      }
    }
  }
  return null;
}

class _ShlokVideoScreen extends StatefulWidget {
  const _ShlokVideoScreen({
    required this.controller,
    required this.videoUrl,
  });

  final GitaController controller;
  final String videoUrl;

  @override
  State<_ShlokVideoScreen> createState() => _ShlokVideoScreenState();
}

class _ShlokVideoScreenState extends State<_ShlokVideoScreen> {
  WebViewController? _webController;
  VideoPlayerController? _mp4Controller;
  bool _isLoading = true;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _initMedia();
  }

  Future<void> _initMedia() async {
    final url = widget.videoUrl.trim();
    final ytId = extractYouTubeVideoId(url);

    if (ytId != null) {
      if (kIsWeb) {
        setState(() => _isLoading = false);
        return;
      }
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
                if (mounted) setState(() => _isLoading = false);
              },
              onWebResourceError: (_) {
                if (mounted) setState(() => _isLoading = false);
              },
            ),
          );

        if (wc.platform is AndroidWebViewController) {
          (wc.platform as AndroidWebViewController)
              .setMediaPlaybackRequiresUserGesture(false);
        }

        final embedUri = Uri.parse(
          'https://www.youtube-nocookie.com/embed/$ytId'
          '?autoplay=1&playsinline=1&rel=0&modestbranding=1&controls=1&loop=1&playlist=$ytId',
        );
        await wc.loadRequest(
          embedUri,
          headers: const {
            'Referer': 'https://com.app.gita.bhagavad_gita',
          },
        );
        if (mounted) {
          setState(() => _webController = wc);
        }
      } catch (_) {
        if (mounted) {
          setState(() {
            _isLoading = false;
            _hasError = true;
          });
        }
      }
      return;
    }

    // Direct .mp4 URL or local asset fallback
    try {
      final isNet = url.startsWith('http://') || url.startsWith('https://');
      final vc = isNet
          ? VideoPlayerController.networkUrl(Uri.parse(url))
          : VideoPlayerController.asset(url);
      _mp4Controller = vc;
      await vc.initialize();
      await vc.setLooping(true);
      await vc.play();
      if (mounted) {
        setState(() => _isLoading = false);
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _hasError = true;
        });
      }
    }
  }

  @override
  void dispose() {
    _mp4Controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.controller.palette;

    return Scaffold(
      key: const ValueKey('embedded_shlok_video_screen'),
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          if (_webController != null && !_hasError)
            SafeArea(
              child: WebViewWidget(controller: _webController!),
            )
          else if (_mp4Controller != null &&
              _mp4Controller!.value.isInitialized &&
              !_hasError)
            Center(
              child: AspectRatio(
                aspectRatio: _mp4Controller!.value.aspectRatio,
                child: VideoPlayer(_mp4Controller!),
              ),
            ),

          if (_isLoading)
            Center(
              child: CircularProgressIndicator(
                color: p.accent,
                strokeWidth: 2.5,
              ),
            ),

          // Pure minimal Close control (zero caption overlays over the video)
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
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.55),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.24),
                        ),
                      ),
                      child: const Icon(
                        Icons.close_rounded,
                        color: Colors.white,
                        size: 21,
                      ),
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
