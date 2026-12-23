import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'screens/home_shell.dart';
import 'screens/onboarding_screen.dart';
import 'services/gita_controller.dart';
import 'services/shlok_video_engine.dart';
import 'theme/gita_themes.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  runApp(const BhagavadGitaApp());
}

class BhagavadGitaApp extends StatefulWidget {
  const BhagavadGitaApp({super.key});

  @override
  State<BhagavadGitaApp> createState() => _BhagavadGitaAppState();
}

class _BhagavadGitaAppState extends State<BhagavadGitaApp>
    with WidgetsBindingObserver {
  final GitaController _controller = GitaController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _controller.init();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      precacheImage(
        const AssetImage('assets/images/little_krishna_mascot.png'),
        context,
      );
      precacheImage(
        const AssetImage('assets/images/little_krishna_widget_avatar.png'),
        context,
      );
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _controller.isReady) {
      _controller.handleAppResumed();
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      ShlokVideoEngine.instance.pauseIfBackgrounded();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final palette = _controller.palette;
        return MaterialApp(
          title: 'Gita',
          debugShowCheckedModeBanner: false,
          theme: GitaThemes.materialTheme(palette),
          builder: (context, child) {
            return AnnotatedRegion<SystemUiOverlayStyle>(
              value: palette.isDark
                  ? SystemUiOverlayStyle.light
                  : SystemUiOverlayStyle.dark,
              child: child ?? const SizedBox.shrink(),
            );
          },
          home: !_controller.isReady
              ? _LoadingView(
                  bg: palette.bgBottom,
                  accent: palette.accent,
                  text: palette.textMuted,
                )
              : !_controller.onboardingDone
                  ? OnboardingScreen(controller: _controller)
                  : HomeShell(controller: _controller),
        );
      },
    );
  }
}

class _LoadingView extends StatelessWidget {
  const _LoadingView({
    required this.bg,
    required this.accent,
    required this.text,
  });

  final Color bg;
  final Color accent;
  final Color text;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'ॐ',
              style: TextStyle(
                color: accent,
                fontSize: 48,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Gita',
              style: TextStyle(
                color: text,
                fontSize: 16,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
