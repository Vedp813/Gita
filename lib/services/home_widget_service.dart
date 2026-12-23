import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:home_widget/home_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/gita_models.dart';
import '../theme/gita_themes.dart';
import 'gita_repository.dart';

/// Shared App Group identifier used by the iOS WidgetKit extension.
const String kGitaAppGroupId = 'group.com.app.gita.shlok';

const String kAndroidWidgetProvider = 'GitaShlokWidgetProvider';
const String kIOSWidgetKind = 'GitaShlokWidget';

// Keys stored in shared native storage (Android SharedPreferences / iOS UserDefaults)
const String kKeyShlokId = 'gita_shlok_id';
const String kKeyChapter = 'gita_shlok_chapter';
const String kKeyVerse = 'gita_shlok_verse';
const String kKeyChapterTitle = 'gita_shlok_chapter_title';
const String kKeySanskrit = 'gita_shlok_sanskrit';
const String kKeyTranslation = 'gita_shlok_translation';
const String kKeyLanguageLabel = 'gita_shlok_language';
const String kKeySpeaker = 'gita_shlok_speaker';
const String kKeyBgHex = 'gita_widget_bg_hex';
const String kKeyAccentHex = 'gita_widget_accent_hex';
const String kKeyTextHex = 'gita_widget_text_hex';
const String kKeyQueueJson = 'gita_widget_queue_json';
const String kKeyQueueIndex = 'gita_widget_queue_index';
const String kKeyStreakCount = 'gita_streak_count';
const String kKeyReadTodayDone = 'gita_read_today_done';
const String kKeyUpdatedAt = 'gita_widget_updated_at';

/// Background callback executed when the user taps the "Next Shlok" button
/// directly on the Android Home Screen Widget without opening the app.
@pragma('vm:entry-point')
Future<void> gitaWidgetBackgroundCallback(Uri? uri) async {
  if (uri == null || uri.host != 'next') return;

  try {
    WidgetsFlutterBinding.ensureInitialized();
    final prefs = await SharedPreferences.getInstance();
    await prefs.reload();

    final langCode = prefs.getString('gita.language.v1') ?? 'en';
    final lang = GitaLanguage.fromCode(langCode);
    final themeId = prefs.getString('gita.theme.v1') ?? 'vrindavan_dawn';
    final palette = GitaThemes.of(GitaThemePreset.fromId(themeId));

    final repo = GitaRepository.instance;
    await repo.ensureLanguageLoaded(lang);
    final all = repo.shloks;
    if (all.isEmpty) return;

    final currentId =
        await HomeWidget.getWidgetData<String>(kKeyShlokId) ?? '2.47';
    final curIdx = all.indexWhere((s) => s.id == currentId);
    final nextIdx = curIdx == -1 ? 0 : (curIdx + 1) % all.length;
    final nextShlok = all[nextIdx];

    final streakCount = prefs.getInt('gita.streak_count.v1') ?? 1;
    final readToday = (prefs.getInt('gita.today_read_count.v1') ?? 1) > 0;
    await prefs.setString('gita.current_shlok_id.v1', nextShlok.id);

    await HomeWidgetService.instance.syncShlok(
      shlok: nextShlok,
      language: lang,
      palette: palette,
      repo: repo,
      streakCount: streakCount,
      readTodayDone: readToday,
      upcomingQueue: _buildUpcomingQueue(all, nextIdx, 15),
    );
  } catch (e) {
    debugPrint('GitaWidget background next error: $e');
  }
}

List<GitaShlok> _buildUpcomingQueue(
  List<GitaShlok> all,
  int startIndex,
  int count,
) {
  if (all.isEmpty) return const [];
  final n = count.clamp(1, all.length);
  return List.generate(n, (i) => all[(startIndex + i) % all.length]);
}

/// Bridges the offline Bhagavad Gita shlok store with native Android & iOS Home Screen Widgets.
class HomeWidgetService {
  HomeWidgetService._();
  static final HomeWidgetService instance = HomeWidgetService._();

  bool _initialized = false;
  bool _supported = true;

  Future<void> init({
    void Function(String shlokId)? onWidgetTap,
    void Function(String shlokId)? onWatchTap,
  }) async {
    if (kIsWeb) {
      _supported = false;
      return;
    }
    if (!_initialized) {
      try {
        await HomeWidget.setAppGroupId(kGitaAppGroupId);
        await HomeWidget.registerInteractivityCallback(
          gitaWidgetBackgroundCallback,
        );
        _initialized = true;
      } catch (e) {
        _supported = false;
        debugPrint('HomeWidgetService init skipped: $e');
        return;
      }
    }

    if ((onWidgetTap != null || onWatchTap != null) && _supported) {
      void dispatchUri(Uri? uri) {
        final id = _extractShlokId(uri);
        if (id == null) return;
        if (uri?.host == 'watch' && onWatchTap != null) {
          onWatchTap(id);
        } else if (onWidgetTap != null) {
          onWidgetTap(id);
        }
      }

      try {
        final initialUri = await HomeWidget.initiallyLaunchedFromHomeWidget();
        dispatchUri(initialUri);
        HomeWidget.widgetClicked.listen(dispatchUri);
      } catch (e) {
        debugPrint('HomeWidget click listener skipped: $e');
      }
    }
  }

  String? _extractShlokId(Uri? uri) {
    if (uri == null) return null;
    final id = uri.queryParameters['id'];
    if (id != null && id.isNotEmpty) return id;
    return null;
  }

  /// Reads the shlok ID currently displayed on the native widget ONLY when the user
  /// actually advanced the widget queue (`kKeyQueueIndex > 0`) from the Home Screen.
  Future<String?> readActiveWidgetShlokId() async {
    if (kIsWeb || !_supported) return null;
    try {
      final queueIndex =
          await HomeWidget.getWidgetData<int>(kKeyQueueIndex) ?? 0;
      if (queueIndex <= 0) return null;
      return await HomeWidget.getWidgetData<String>(kKeyShlokId);
    } catch (_) {
      return null;
    }
  }

  /// Syncs the active shlok + a rolling queue of upcoming shloks (for instant iOS 17+
  /// interactive Next taps) into native widget storage and triggers a widget refresh.
  Future<void> syncShlok({
    required GitaShlok shlok,
    required GitaLanguage language,
    required GitaPalette palette,
    required GitaRepository repo,
    int streakCount = 1,
    bool readTodayDone = true,
    List<GitaShlok> upcomingQueue = const [],
  }) async {
    await init();
    if (!_supported || !_initialized) return;

    try {
      final chapter = repo.chapterByNumber(shlok.chapter);
      final chapterTitle = chapter != null
          ? repo.chapterTitleFor(chapter, language)
          : 'Chapter ${shlok.chapter}';

      final isSanskritOnly = language == GitaLanguage.sanskrit;
      final translation = repo.translationFor(shlok, language);
      final compactSanskrit =
          isSanskritOnly ? '' : _compactSanskrit(shlok.sanskrit);

      final queueModels = (upcomingQueue.isEmpty ? [shlok] : upcomingQueue)
          .map((s) {
            final ch = repo.chapterByNumber(s.chapter);
            final chTitle = ch != null
                ? repo.chapterTitleFor(ch, language)
                : 'Chapter ${s.chapter}';
            final tr = repo.translationFor(s, language);
            return {
              'id': s.id,
              'chapter': s.chapter,
              'verse': s.verse,
              'chapter_title': chTitle,
              'sanskrit': isSanskritOnly ? '' : _compactSanskrit(s.sanskrit),
              'translation': tr,
              'speaker': s.speakerLabel(language),
              'language': language.nativeName,
            };
          })
          .toList(growable: false);

      await Future.wait([
        HomeWidget.saveWidgetData<String>(kKeyShlokId, shlok.id),
        HomeWidget.saveWidgetData<int>(kKeyChapter, shlok.chapter),
        HomeWidget.saveWidgetData<int>(kKeyVerse, shlok.verse),
        HomeWidget.saveWidgetData<String>(kKeyChapterTitle, chapterTitle),
        HomeWidget.saveWidgetData<String>(kKeySanskrit, compactSanskrit),
        HomeWidget.saveWidgetData<String>(kKeyTranslation, translation),
        HomeWidget.saveWidgetData<String>(
          kKeyLanguageLabel,
          language.nativeName,
        ),
        HomeWidget.saveWidgetData<String>(
          kKeySpeaker,
          shlok.speakerLabel(language),
        ),
        HomeWidget.saveWidgetData<String>(kKeyBgHex, palette.widgetBgHex),
        HomeWidget.saveWidgetData<String>(
          kKeyAccentHex,
          palette.widgetAccentHex,
        ),
        HomeWidget.saveWidgetData<String>(kKeyTextHex, palette.widgetTextHex),
        HomeWidget.saveWidgetData<int>(kKeyStreakCount, streakCount),
        HomeWidget.saveWidgetData<bool>(kKeyReadTodayDone, readTodayDone),
        HomeWidget.saveWidgetData<String>(
          kKeyQueueJson,
          jsonEncode(queueModels),
        ),
        HomeWidget.saveWidgetData<int>(kKeyQueueIndex, 0),
        HomeWidget.saveWidgetData<String>(
          kKeyUpdatedAt,
          DateTime.now().toUtc().toIso8601String(),
        ),
      ]);

      await HomeWidget.updateWidget(
        androidName: kAndroidWidgetProvider,
        iOSName: kIOSWidgetKind,
      );
    } catch (e) {
      debugPrint('HomeWidgetService sync skipped: $e');
    }
  }

  /// Requests Android's native "Add Widget to Home Screen" pin dialog (Android 8+).
  Future<bool> requestPinAndroidWidget() async {
    if (kIsWeb || !_supported) return false;
    try {
      final supported = await HomeWidget.isRequestPinWidgetSupported() ?? false;
      if (!supported) return false;
      await HomeWidget.requestPinWidget(androidName: kAndroidWidgetProvider);
      return true;
    } catch (e) {
      debugPrint('requestPinWidget error: $e');
      return false;
    }
  }

  String _compactSanskrit(String raw) {
    final lines = raw
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();
    if (lines.length <= 2) return lines.join('\n');
    // Skip speaker prefix line like "श्रीभगवानुवाच |" or "अर्जुन उवाच |" in compact widget preview
    if (lines.first.contains('उवाच') || lines.first.contains('ुवाच')) {
      return lines.skip(1).take(2).join('\n');
    }
    return lines.take(2).join('\n');
  }
}
