import 'dart:async';
import 'dart:collection';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';
import 'package:webview_flutter_wkwebview/webview_flutter_wkwebview.dart';

final bool _isFlutterTestEnv =
    !kIsWeb && Platform.environment.containsKey('FLUTTER_TEST');

/// Extracts the 11-character YouTube video ID from Shorts, watch, share, or embed URLs.
String? extractYouTubeId(String? rawUrl) {
  if (rawUrl == null) return null;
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

/// Persistent client-side YouTube Short pre-warmer, stream pre-bufferer, and
/// disk/memory poster thumbnail cache.
///
/// Eliminates the 2.5-3.5s cold-start delay when tapping `Watch` by:
/// 1. Booting a single persistent `WebViewController` + YouTube IFrame API (`base.js`)
///    in the background while the user reads the shlok.
/// 2. Silently pre-buffering the active shlok's YouTube Short at `0:00` (muted, then
///    paused on frame 1) so tapping `Watch` simply unmutes & plays in ~80-150ms.
/// 3. Client-side caching the vertical `9:16` Short poster (`oar2.jpg` / `hqdefault.jpg`)
///    in RAM and persistent local storage for 0ms visual response on tap.
class ShlokVideoEngine extends ChangeNotifier {
  ShlokVideoEngine._();
  static final ShlokVideoEngine instance = ShlokVideoEngine._();

  static const int _maxMemoryPosters = 36;

  WebViewController? _controller;
  bool _engineInitializing = false;
  bool _jsBridgeReady = false;
  bool _apiLoadFailed = false;
  DateTime? _lastInitAttempt;

  bool _isFullscreenOpen = false;
  String? _activePlayingVideoId;
  String? _prebufferedVideoId;
  String? _queuedPrewarmVideoId;
  bool _isActivelyPlayingFrame = false;

  Timer? _swipeDebounceTimer;
  Directory? _posterCacheDir;
  final LinkedHashMap<String, Uint8List> _memoryPosters =
      LinkedHashMap<String, Uint8List>();
  final Set<String> _inFlightPosters = <String>{};

  bool get isSupported => !kIsWeb && !_isFlutterTestEnv;
  WebViewController? get controller => _controller;
  bool get isFullscreenOpen => _isFullscreenOpen;
  bool get shouldParkInBackground =>
      isSupported && _controller != null && !_isFullscreenOpen;

  bool isActivelyPlaying(String ytId) =>
      _isActivelyPlayingFrame && _activePlayingVideoId == ytId;

  bool isPrebuffered(String ytId) => _prebufferedVideoId == ytId;

  /// Returns cached poster bytes synchronously from RAM if already warm.
  Uint8List? getMemoryPoster(String ytId) => _memoryPosters[ytId];

  /// Loads cached poster from RAM -> persistent disk -> network (`oar2.jpg` 9:16 Short poster).
  Future<Uint8List?> getOrFetchPoster(String ytId) async {
    if (!isSupported || ytId.isEmpty) return null;
    final mem = _memoryPosters[ytId];
    if (mem != null) return mem;

    try {
      final dir = await _ensurePosterDir();
      final file = File('${dir.path}/$ytId.jpg');
      if (await file.exists()) {
        final bytes = await file.readAsBytes();
        if (bytes.length > 800) {
          _putMemoryPoster(ytId, bytes);
          return bytes;
        }
      }
    } catch (_) {}

    return _downloadAndCachePoster(ytId);
  }

  void _putMemoryPoster(String ytId, Uint8List bytes) {
    _memoryPosters.remove(ytId);
    _memoryPosters[ytId] = bytes;
    while (_memoryPosters.length > _maxMemoryPosters) {
      _memoryPosters.remove(_memoryPosters.keys.first);
    }
  }

  Future<Directory> _ensurePosterDir() async {
    if (_posterCacheDir != null) return _posterCacheDir!;
    final base = await getApplicationSupportDirectory();
    final dir = Directory('${base.path}/yt_posters_v1');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    _posterCacheDir = dir;
    return dir;
  }

  Future<Uint8List?> _downloadAndCachePoster(String ytId) async {
    if (_inFlightPosters.contains(ytId)) return null;
    _inFlightPosters.add(ytId);
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 8);
    try {
      // Try native 9:16 vertical Short frame (oar2.jpg) first, then hqdefault.jpg
      for (final variant in const ['oar2.jpg', 'hqdefault.jpg']) {
        try {
          final uri = Uri.parse('https://i.ytimg.com/vi/$ytId/$variant');
          final req = await client.getUrl(uri);
          final resp = await req.close();
          if (resp.statusCode == 200) {
            final bytes = await consolidateHttpClientResponseBytes(resp);
            if (bytes.length > 1000) {
              _putMemoryPoster(ytId, bytes);
              try {
                final dir = await _ensurePosterDir();
                final file = File('${dir.path}/$ytId.jpg');
                await file.writeAsBytes(bytes, flush: false);
              } catch (_) {}
              notifyListeners();
              return bytes;
            }
          }
        } catch (_) {}
      }
    } finally {
      client.close(force: false);
      _inFlightPosters.remove(ytId);
    }
    return null;
  }

  /// Called by `GitaController` when landing on a shlok or switching languages.
  /// Pre-caches posters for current + upcoming shloks immediately and pre-buffers
  /// the active shlok's YouTube Short stream after a 260ms swipe-settle debounce.
  void schedulePrewarm({
    required String? primaryVideoUrl,
    List<String?> upcomingVideoUrls = const [],
    bool immediate = false,
  }) {
    if (!isSupported) return;

    final primaryId = extractYouTubeId(primaryVideoUrl);
    if (primaryId != null) {
      unawaited(getOrFetchPoster(primaryId));
    }
    for (final nextUrl in upcomingVideoUrls) {
      final nextId = extractYouTubeId(nextUrl);
      if (nextId != null) {
        unawaited(getOrFetchPoster(nextId));
      }
    }

    _swipeDebounceTimer?.cancel();
    if (primaryId == null) return;

    if (immediate) {
      unawaited(_prewarmVideoStream(primaryId));
    } else {
      _swipeDebounceTimer = Timer(const Duration(milliseconds: 260), () {
        unawaited(_prewarmVideoStream(primaryId));
      });
    }
  }

  Future<void> ensureInitialized({String initialVideoId = 'CZpizHR8xYo'}) async {
    if (!isSupported) return;
    if (_engineInitializing) return;
    if (_controller != null) {
      final timedOut = !_jsBridgeReady &&
          _lastInitAttempt != null &&
          DateTime.now().difference(_lastInitAttempt!) >
              const Duration(seconds: 6);
      if (_apiLoadFailed || timedOut) {
        _apiLoadFailed = false;
        _lastInitAttempt = DateTime.now();
        try {
          await _controller!.loadHtmlString(
            _buildPersistentPlayerHtml(initialVideoId),
            baseUrl: 'https://gita-reader.app',
          );
        } catch (_) {}
      }
      return;
    }
    _engineInitializing = true;
    _apiLoadFailed = false;
    _lastInitAttempt = DateTime.now();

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
        ..addJavaScriptChannel(
          'GitaVideoBridge',
          onMessageReceived: _onBridgeMessage,
        )
        ..setNavigationDelegate(
          NavigationDelegate(
            onNavigationRequest: (request) {
              final reqUrl = request.url;
              if (reqUrl.startsWith('https://gita-reader.app') ||
                  reqUrl.contains('youtube.com/embed/') ||
                  reqUrl.contains('youtube-nocookie.com/embed/') ||
                  reqUrl.startsWith('about:blank')) {
                return NavigationDecision.navigate;
              }
              if (!request.isMainFrame) {
                return NavigationDecision.navigate;
              }
              return NavigationDecision.prevent;
            },
          ),
        );

      if (wc.platform is AndroidWebViewController) {
        (wc.platform as AndroidWebViewController)
            .setMediaPlaybackRequiresUserGesture(false);
      }

      await wc.loadHtmlString(
        _buildPersistentPlayerHtml(initialVideoId),
        baseUrl: 'https://gita-reader.app',
      );
      _controller = wc;
      notifyListeners();
    } catch (e) {
      debugPrint('ShlokVideoEngine init skipped: $e');
    } finally {
      _engineInitializing = false;
    }
  }

  void _onBridgeMessage(JavaScriptMessage msg) {
    try {
      final data = jsonDecode(msg.message) as Map<String, dynamic>;
      final ev = (data['event'] ?? '').toString();
      final vid = (data['videoId'] ?? '').toString();

      switch (ev) {
        case 'ready':
          _jsBridgeReady = true;
          if (_isFullscreenOpen && _activePlayingVideoId != null) {
            unawaited(_runJs('window.gitaPlayNow("$_activePlayingVideoId");'));
          } else if (_queuedPrewarmVideoId != null) {
            final target = _queuedPrewarmVideoId!;
            _queuedPrewarmVideoId = null;
            unawaited(_runJs('window.gitaPrewarm("$target");'));
          }
          break;
        case 'prebuffered':
          _prebufferedVideoId = vid;
          notifyListeners();
          break;
        case 'playing':
          _activePlayingVideoId = vid;
          _isActivelyPlayingFrame = true;
          notifyListeners();
          break;
        case 'api_error':
          _apiLoadFailed = true;
          break;
        default:
          break;
      }
    } catch (_) {}
  }

  Future<void> _prewarmVideoStream(String ytId) async {
    if (!isSupported || _isFullscreenOpen) return;
    if (_prebufferedVideoId == ytId) return;

    _queuedPrewarmVideoId = ytId;
    await ensureInitialized(initialVideoId: ytId);
    if (_controller != null && _jsBridgeReady && !_isFullscreenOpen) {
      _queuedPrewarmVideoId = null;
      await _runJs('window.gitaPrewarm("$ytId");');
    }
  }

  /// Detaches the warm WebView from `HomeShell`'s 1x1 background host so
  /// `_ShlokVideoScreen` can mount it full-screen on the very next frame.
  Future<void> acquireForFullscreen(String ytId) async {
    _swipeDebounceTimer?.cancel();
    _isFullscreenOpen = true;
    _activePlayingVideoId = ytId;
    // If already prebuffered for this exact ytId, playback resumes almost instantaneously
    _isActivelyPlayingFrame = false;
    notifyListeners();

    unawaited(getOrFetchPoster(ytId));
    await ensureInitialized(initialVideoId: ytId);
    if (_controller != null && _jsBridgeReady) {
      await _runJs('window.gitaPlayNow("$ytId");');
    }
  }

  /// Ensures playback is active and unmuted right after the PlatformView finishes
  /// reparenting from `HomeShell`'s 1x1 slot into `_ShlokVideoScreen`.
  Future<void> onFullscreenViewAttached(String ytId) async {
    if (!isSupported || !_isFullscreenOpen) return;
    await ensureInitialized(initialVideoId: ytId);
    if (_controller != null && _jsBridgeReady) {
      await _runJs('window.gitaPlayNow("$ytId");');
    }
  }

  /// Pauses & mutes the player when closing `_ShlokVideoScreen` and parks the
  /// live WebView back into `HomeShell` so subsequent Watch taps stay instant.
  Future<void> releaseFromFullscreen({String? nextPrewarmUrl}) async {
    _isActivelyPlayingFrame = false;
    _activePlayingVideoId = null;
    if (_controller != null && _jsBridgeReady) {
      await _runJs('window.gitaPauseAndPark();');
    }
    _isFullscreenOpen = false;
    notifyListeners();

    if (nextPrewarmUrl != null) {
      schedulePrewarm(primaryVideoUrl: nextPrewarmUrl);
    }
  }

  Future<void> pauseIfBackgrounded() async {
    if (!isSupported || _controller == null || !_jsBridgeReady) return;
    if (!_isFullscreenOpen) {
      await _runJs('window.gitaPauseAndPark();');
    }
  }

  Future<void> _runJs(String script) async {
    final wc = _controller;
    if (wc == null) return;
    try {
      await wc.runJavaScript(script);
    } catch (_) {}
  }

  String _buildPersistentPlayerHtml(String initialVideoId) {
    return '''
<!DOCTYPE html>
<html>
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no">
  <meta name="referrer" content="strict-origin-when-cross-origin">
  <link rel="preconnect" href="https://www.youtube.com">
  <link rel="preconnect" href="https://www.youtube-nocookie.com">
  <link rel="preconnect" href="https://i.ytimg.com">
  <link rel="preconnect" href="https://googlevideo.com" crossorigin>
  <style>
    * { margin: 0; padding: 0; box-sizing: border-box; }
    html, body { width: 100%; height: 100%; background: #000; overflow: hidden; }
    #player, iframe { position: fixed; inset: 0; width: 100%; height: 100%; border: 0; background: #000; }
  </style>
</head>
<body>
  <div id="player"></div>
  <script>
    var player = null;
    var playerReady = false;
    var mode = 'prewarm';
    var currentVideoId = '$initialVideoId';
    var prebufferedVideoId = '';
    var pendingCmd = { mode: 'prewarm', videoId: '$initialVideoId' };

    function postBridge(ev, vid) {
      try {
        if (window.GitaVideoBridge && window.GitaVideoBridge.postMessage) {
          window.GitaVideoBridge.postMessage(JSON.stringify({
            event: ev,
            videoId: vid || currentVideoId
          }));
        }
      } catch (e) {}
    }

    var tag = document.createElement('script');
    tag.src = 'https://www.youtube.com/iframe_api';
    tag.onerror = function() { postBridge('api_error', currentVideoId); };
    document.head.appendChild(tag);

    function onYouTubeIframeAPIReady() {
      var startVid = pendingCmd ? pendingCmd.videoId : currentVideoId;
      currentVideoId = startVid;
      player = new YT.Player('player', {
        width: '100%',
        height: '100%',
        videoId: startVid,
        host: 'https://www.youtube-nocookie.com',
        playerVars: {
          autoplay: 0,
          mute: 1,
          playsinline: 1,
          rel: 0,
          modestbranding: 1,
          controls: 1,
          iv_load_policy: 3,
          origin: 'https://gita-reader.app'
        },
        events: {
          onReady: function() {
            playerReady = true;
            try {
              var ifr = document.querySelector('iframe');
              if (ifr) {
                ifr.setAttribute('referrerpolicy', 'strict-origin-when-cross-origin');
                ifr.setAttribute('allow', 'accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture; web-share');
              }
            } catch (e) {}
            postBridge('ready', currentVideoId);
            if (pendingCmd) {
              var c = pendingCmd;
              pendingCmd = null;
              if (c.mode === 'active') {
                window.gitaPlayNow(c.videoId);
              } else {
                window.gitaPrewarm(c.videoId);
              }
            }
          },
          onStateChange: function(ev) {
            var st = ev.data;
            if (mode === 'prewarm') {
              // State 1 = PLAYING: first video frames are decoded in hardware buffer!
              if (st === 1) {
                try {
                  player.pauseVideo();
                  player.seekTo(0, true);
                } catch (e) {}
                prebufferedVideoId = currentVideoId;
                mode = 'idle';
                postBridge('prebuffered', currentVideoId);
              }
            } else if (mode === 'active') {
              if (st === 1) {
                try {
                  player.unMute();
                  player.setVolume(100);
                } catch (e) {}
                postBridge('playing', currentVideoId);
              } else if (st === 0) {
                // Loop Short seamlessly on completion
                try {
                  player.seekTo(0, true);
                  player.playVideo();
                } catch (e) {}
              }
            }
          },
          onError: function(ev) {
            postBridge('error_' + ev.data, currentVideoId);
          }
        }
      });
    }

    window.gitaPrewarm = function(vid) {
      if (!vid) return;
      if (!playerReady || !player || !player.loadVideoById) {
        pendingCmd = { mode: 'prewarm', videoId: vid };
        return;
      }
      if (mode === 'active') return;
      if (prebufferedVideoId === vid && currentVideoId === vid) {
        postBridge('prebuffered', vid);
        return;
      }
      mode = 'prewarm';
      currentVideoId = vid;
      prebufferedVideoId = '';
      try {
        player.mute();
        player.loadVideoById({ videoId: vid, startSeconds: 0 });
      } catch (e) {}
    };

    window.gitaPlayNow = function(vid) {
      if (!vid) return;
      if (!playerReady || !player || !player.loadVideoById) {
        pendingCmd = { mode: 'active', videoId: vid };
        return;
      }
      mode = 'active';
      try {
        if (currentVideoId === vid) {
          player.seekTo(0, true);
          player.unMute();
          player.setVolume(100);
          player.playVideo();
          if (player.getPlayerState && player.getPlayerState() === 1) {
            postBridge('playing', vid);
          }
        } else {
          currentVideoId = vid;
          prebufferedVideoId = '';
          player.unMute();
          player.setVolume(100);
          player.loadVideoById({ videoId: vid, startSeconds: 0 });
        }
      } catch (e) {}
    };

    setInterval(function() {
      try {
        if (mode === 'active' && playerReady && player && player.getPlayerState) {
          if (player.getPlayerState() === 1) {
            postBridge('playing', currentVideoId);
          }
        }
      } catch (e) {}
    }, 220);

    window.gitaPauseAndPark = function() {
      mode = 'idle';
      try {
        if (playerReady && player) {
          player.pauseVideo();
          player.mute();
        }
      } catch (e) {}
    };
  </script>
</body>
</html>
''';
  }
}
