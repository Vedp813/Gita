import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/gita_strings.dart';
import '../models/gita_models.dart';
import '../theme/gita_themes.dart';
import '../utils/sanskrit_phonetics.dart';
import '../utils/shlok_story_engine.dart';
import 'gita_repository.dart';
import 'home_widget_service.dart';
import 'reminder_service.dart';
import 'shlok_video_engine.dart';

class GitaController extends ChangeNotifier {
  GitaController({GitaRepository? repository})
      : _repo = repository ?? GitaRepository.instance;

  final GitaRepository _repo;

  // Preference keys
  static const _kOnboardingDone = 'gita.onboarding_done.v1';
  static const _kLanguage = 'gita.language.v1';
  static const _kSecondaryLanguage = 'gita.secondary_language.v1';
  static const _kTheme = 'gita.theme.v1';
  static const _kFeedOrder = 'gita.feed_order.v1';
  static const _kWidgetMode = 'gita.widget_mode.v1';
  static const _kCurrentShlokId = 'gita.current_shlok_id.v1';
  static const _kPinnedShlokId = 'gita.pinned_shlok_id.v1';
  static const _kShowSanskrit = 'gita.show_sanskrit.v1';
  static const _kShowTransliteration = 'gita.show_transliteration.v1';
  static const _kAmbientVideo = 'gita.ambient_video.v1';
  static const _kWidgetTipDismissed = 'gita.widget_tip_dismissed.v1';
  static const _kFontScale = 'gita.font_scale.v1';
  static const _kInsightFontScale = 'gita.insight_font_scale.v1';
  static const _kBookmarks = 'gita.bookmarks.v1';
  static const _kReadIds = 'gita.read_ids.v1';
  static const _kStreakCount = 'gita.streak_count.v1';
  static const _kLongestStreak = 'gita.longest_streak.v1';
  static const _kOpenedDates = 'gita.opened_dates.v1';
  static const _kLastReadDate = 'gita.last_read_date.v1';
  static const _kTodayReadCount = 'gita.today_read_count.v1';
  static const _kReminderEnabled = 'gita.reminder_enabled.v1';
  static const _kReminderHour = 'gita.reminder_hour.v2';
  static const _kReminderMinute = 'gita.reminder_minute.v2';
  static const _kFirstLoginNotifPrompted = 'gita.first_login_notif_prompted.v1';
  static const _kCompletionBadgeCelebrated =
      'gita.completion_badge_celebrated.v1';

  SharedPreferences? _prefs;

  bool _isReady = false;
  bool _onboardingDone = false;
  GitaLanguage _language = GitaLanguage.english;
  GitaLanguage _secondaryLanguage = GitaLanguage.hindi;
  GitaThemePreset _themePreset = GitaThemePreset.vrindavanDawn;
  FeedOrderMode _feedOrder = FeedOrderMode.discovery;
  WidgetSyncMode _widgetMode = WidgetSyncMode.followCurrent;

  bool _showSanskrit = true;
  bool _showTransliteration = true;
  bool _ambientVideoEnabled = true;
  bool _widgetTipDismissed = false;
  double _fontScale = 1.0;
  double _insightFontScale = 1.0;

  String _currentShlokId = '2.47';
  String _pinnedShlokId = '2.47';
  List<GitaShlok> _feed = const [];
  int _currentFeedIndex = 0;

  final Set<String> _bookmarks = {};
  final Set<String> _readIds = {};
  final List<int> _readCountByChapter = List<int>.filled(19, 0);
  final Set<String> _openedDates = {};
  int _streakCount = 1;
  int _longestStreak = 1;
  int _todayReadCount = 0;

  bool _reminderEnabled = false;
  int _reminderHour = 20;
  int _reminderMinute = 0;
  bool _firstLoginNotifPrompted = false;
  bool _completionBadgeCelebrated = false;
  bool _pendingCompletionCelebration = false;

  int _jumpRevision = 0;
  int _externalJumpRevision = 0;
  String? _pendingWatchShlokId;

  // Getters
  bool get isReady => _isReady;
  bool get onboardingDone => _onboardingDone;
  GitaLanguage get language => _language;
  GitaLanguage get secondaryLanguage => _secondaryLanguage;
  GitaStrings get strings => GitaStrings.of(_language);
  GitaThemePreset get themePreset => _themePreset;
  GitaPalette get palette => GitaThemes.of(_themePreset);
  FeedOrderMode get feedOrder => _feedOrder;
  WidgetSyncMode get widgetMode => _widgetMode;
  bool get showSanskrit => _showSanskrit;
  bool get showTransliteration => _showTransliteration;
  bool get ambientVideoEnabled => _ambientVideoEnabled;
  bool get widgetTipDismissed => _widgetTipDismissed;
  double get fontScale => _fontScale;
  double get insightFontScale => _insightFontScale;
  bool get reminderEnabled => _reminderEnabled;
  int get reminderHour => _reminderHour;
  int get reminderMinute => _reminderMinute;

  List<GitaChapter> get chapters => _repo.chapters;
  List<GitaShlok> get allShloks => _repo.shloks;
  List<GitaShlok> get feed => _feed;
  int get currentFeedIndex => _currentFeedIndex;
  int get jumpRevision => _jumpRevision;
  int get externalJumpRevision => _externalJumpRevision;
  String get pinnedShlokId => _pinnedShlokId;

  GitaShlok get currentShlok {
    if (_feed.isEmpty) {
      throw StateError('Feed is empty');
    }
    return _feed[_currentFeedIndex.clamp(0, _feed.length - 1)];
  }

  GitaShlok get dailyShlok => _repo.dailyShlokFor(DateTime.now());

  GitaShlok get widgetShlok => currentShlok;

  Set<String> get bookmarkIds => Set.unmodifiable(_bookmarks);
  Set<String> get readIds => Set.unmodifiable(_readIds);
  int get streakCount => _streakCount;
  int get longestStreak => _longestStreak;
  int get totalDaysOpened => max(1, _openedDates.length);
  int get todayReadCount => _todayReadCount;
  double get overallProgress =>
      allShloks.isEmpty ? 0 : (_readIds.length / allShloks.length).clamp(0, 1);

  bool isChapterCompleted(int chapterNum) {
    final ch = _repo.chapterByNumber(chapterNum);
    if (ch == null || ch.versesCount <= 0) return false;
    return readCountForChapter(chapterNum) >= ch.versesCount;
  }

  int get completedChaptersCount {
    if (chapters.isEmpty) return 0;
    var count = 0;
    for (final ch in chapters) {
      if (_readCountByChapter[ch.chapter] >= ch.versesCount) {
        count++;
      }
    }
    return count;
  }

  bool get isAllChaptersCompleted =>
      chapters.isNotEmpty && completedChaptersCount >= chapters.length;

  bool get pendingCompletionCelebration => _pendingCompletionCelebration;
  String? get pendingWatchShlokId => _pendingWatchShlokId;

  String? consumePendingWatchShlokId() {
    final id = _pendingWatchShlokId;
    _pendingWatchShlokId = null;
    return id;
  }

  bool consumeCompletionCelebration() {
    if (!_pendingCompletionCelebration) return false;
    _pendingCompletionCelebration = false;
    _completionBadgeCelebrated = true;
    unawaited(_prefs?.setBool(_kCompletionBadgeCelebrated, true));
    return true;
  }

  /// Returns the last 7 calendar days (oldest -> today) with whether the user opened the app.
  List<({DateTime date, bool opened})> get last7DaysRhythm {
    final now = DateTime.now();
    return List.generate(7, (i) {
      final dt = now.subtract(Duration(days: 6 - i));
      return (date: dt, opened: _openedDates.contains(_dateKey(dt)));
    });
  }

  List<GitaShlok> get bookmarkedShloks => _repo.shloks
      .where((s) => _bookmarks.contains(s.id))
      .toList(growable: false);

  bool isBookmarked(String shlokId) => _bookmarks.contains(shlokId);
  bool isRead(String shlokId) => _readIds.contains(shlokId);
  bool isImportantShlok(String shlokId) => _repo.isImportantShlok(shlokId);

  /// Converts Sanskrit pronunciation into the user's selected language script
  /// (and returns '' for Devanagari languages Hindi/Marathi/Sanskrit).
  String phoneticFor(GitaShlok shlok, [GitaLanguage? lang]) =>
      SanskritPhonetics.forLanguage(
        sanskritDevanagari: shlok.sanskrit,
        iast: shlok.transliteration,
        language: lang ?? _language,
      );

  /// Bespoke, verse-specific Deeper Insight & Story in the user's chosen language.
  ShlokDeepInsight deepInsightFor(GitaShlok shlok, [GitaLanguage? lang]) =>
      _repo.deepInsightFor(shlok, lang ?? _language);

  int readCountForChapter(int chapter) {
    if (chapter < 1 || chapter >= _readCountByChapter.length) return 0;
    return _readCountByChapter[chapter];
  }

  void _recomputeChapterReadCounts() {
    _readCountByChapter.fillRange(0, _readCountByChapter.length, 0);
    for (final id in _readIds) {
      final s = _repo.shlokById(id);
      if (s != null &&
          s.chapter >= 1 &&
          s.chapter < _readCountByChapter.length) {
        _readCountByChapter[s.chapter]++;
      }
    }
  }

  String translationFor(GitaShlok shlok, [GitaLanguage? lang]) =>
      _repo.translationFor(shlok, lang ?? _language);

  String chapterTitleFor(int chapterNum, [GitaLanguage? lang]) {
    final ch = _repo.chapterByNumber(chapterNum);
    if (ch == null) return 'Chapter $chapterNum';
    return _repo.chapterTitleFor(ch, lang ?? _language);
  }

  String chapterSummaryFor(int chapterNum, [GitaLanguage? lang]) {
    final ch = _repo.chapterByNumber(chapterNum);
    if (ch == null) return '';
    return _repo.chapterSummaryFor(ch, lang ?? _language);
  }

  String? videoUrlFor(GitaShlok shlok, [GitaLanguage? lang]) =>
      _repo.videoUrlFor(shlok, lang ?? _language);

  bool hasVideoFor(GitaShlok shlok, [GitaLanguage? lang]) =>
      _repo.hasVideoFor(shlok, lang ?? _language);

  GitaChapter? chapterByNumber(int chapterNum) =>
      _repo.chapterByNumber(chapterNum);

  List<GitaShlok> shloksForChapter(int chapterNum) =>
      _repo.shloksForChapter(chapterNum);

  List<GitaShlok> search(String query) => _repo.search(query, _language);

  /// O(1) sequential adjacent verse helpers for the accessible Detailed Verse Reader.
  GitaShlok? previousSequentialShlok(GitaShlok shlok) {
    final idx = _repo.sequentialIndexOf(shlok.id);
    if (idx <= 0) return null;
    return _repo.shloks[idx - 1];
  }

  GitaShlok? nextSequentialShlok(GitaShlok shlok) {
    final idx = _repo.sequentialIndexOf(shlok.id);
    if (idx < 0 || idx >= _repo.shloks.length - 1) return null;
    return _repo.shloks[idx + 1];
  }

  Future<void> init() async {
    final boot = await Future.wait<dynamic>([
      SharedPreferences.getInstance(),
      _repo.ensureCoreLoaded(),
    ]);
    _prefs = boot[0] as SharedPreferences;
    final p = _prefs!;

    _onboardingDone = p.getBool(_kOnboardingDone) ?? false;
    _language = GitaLanguage.fromCode(p.getString(_kLanguage));
    _secondaryLanguage = GitaLanguage.fromCode(
      p.getString(_kSecondaryLanguage) ?? 'hi',
    );
    _themePreset = GitaThemePreset.fromId(p.getString(_kTheme));
    _feedOrder = FeedOrderMode.fromName(
      p.getString(_kFeedOrder) ?? FeedOrderMode.discovery.name,
    );
    _widgetMode = WidgetSyncMode.fromName(p.getString(_kWidgetMode));
    _showSanskrit = p.getBool(_kShowSanskrit) ?? true;
    _showTransliteration = p.getBool(_kShowTransliteration) ?? true;
    _ambientVideoEnabled = p.getBool(_kAmbientVideo) ?? true;
    _widgetTipDismissed = p.getBool(_kWidgetTipDismissed) ?? false;
    _fontScale = (p.getDouble(_kFontScale) ?? 1.0).clamp(0.75, 1.35);
    _insightFontScale =
        (p.getDouble(_kInsightFontScale) ?? 1.0).clamp(0.65, 1.45);
    _currentShlokId = p.getString(_kCurrentShlokId) ?? '2.47';
    _pinnedShlokId = p.getString(_kPinnedShlokId) ?? '2.47';

    _bookmarks
      ..clear()
      ..addAll(p.getStringList(_kBookmarks) ?? const []);
    _readIds
      ..clear()
      ..addAll(p.getStringList(_kReadIds) ?? const []);
    _openedDates
      ..clear()
      ..addAll(p.getStringList(_kOpenedDates) ?? const []);

    _reminderEnabled = p.getBool(_kReminderEnabled) ?? false;
    _reminderHour = (p.getInt(_kReminderHour) ?? 20).clamp(0, 23);
    _reminderMinute = (p.getInt(_kReminderMinute) ?? 0).clamp(0, 59);
    _firstLoginNotifPrompted = p.getBool(_kFirstLoginNotifPrompted) ?? false;
    _completionBadgeCelebrated =
        p.getBool(_kCompletionBadgeCelebrated) ?? false;

    _refreshStreak(p);

    await _repo.ensureLanguageLoaded(_language);

    _recomputeChapterReadCounts();
    if (isAllChaptersCompleted && !_completionBadgeCelebrated) {
      _pendingCompletionCelebration = true;
    }

    _rebuildFeed(targetShlokId: _currentShlokId);
    _recordRead(currentShlok.id, persist: true);
    _isReady = true;
    notifyListeners();

    var launchedFromWidgetTap = false;
    await HomeWidgetService.instance.init(
      onWidgetTap: (shlokId) {
        launchedFromWidgetTap = true;
        _externalJumpRevision++;
        jumpToShlok(shlokId);
      },
      onWatchTap: (shlokId) {
        launchedFromWidgetTap = true;
        _externalJumpRevision++;
        jumpToShlok(shlokId);
        _pendingWatchShlokId = shlokId;
        notifyListeners();
      },
    );
    if (!launchedFromWidgetTap) {
      final activeWidgetId =
          await HomeWidgetService.instance.readActiveWidgetShlokId();
      if (activeWidgetId != null &&
          activeWidgetId.isNotEmpty &&
          activeWidgetId != currentShlok.id &&
          _repo.shlokById(activeWidgetId) != null) {
        _externalJumpRevision++;
        jumpToShlok(activeWidgetId);
        return;
      }
    }
    await syncHomeWidget();
    _triggerVideoPrewarm(immediate: true);
  }

  /// Pre-warms the persistent YouTube Short WebView + stream buffer and client-side
  /// caches 9:16 posters for the active and upcoming shloks in the background.
  void _triggerVideoPrewarm({bool immediate = false}) {
    if (!_onboardingDone || _feed.isEmpty) return;
    final currentUrl = videoUrlFor(currentShlok);
    final len = _feed.length;
    final next1Url =
        len > 1 ? videoUrlFor(_feed[(_currentFeedIndex + 1) % len]) : null;
    final next2Url =
        len > 2 ? videoUrlFor(_feed[(_currentFeedIndex + 2) % len]) : null;
    final fallback11 = _repo.shlokById('1.1');
    final fallbackUrl = fallback11 != null ? videoUrlFor(fallback11) : null;

    final primaryUrl = currentUrl ?? next1Url ?? next2Url ?? fallbackUrl;
    ShlokVideoEngine.instance.schedulePrewarm(
      primaryVideoUrl: primaryUrl,
      upcomingVideoUrls: [
        next1Url,
        next2Url,
        fallbackUrl,
      ],
      immediate: immediate,
    );
  }

  void _refreshStreak(SharedPreferences p) {
    final todayKey = _dateKey(DateTime.now());
    final yesterdayKey =
        _dateKey(DateTime.now().subtract(const Duration(days: 1)));
    final lastDate = p.getString(_kLastReadDate);
    final savedStreak = p.getInt(_kStreakCount) ?? 0;
    final savedLongest = p.getInt(_kLongestStreak) ?? 1;

    _openedDates.add(todayKey);

    if (lastDate == todayKey) {
      _streakCount = max(1, savedStreak);
      _todayReadCount = p.getInt(_kTodayReadCount) ?? 0;
    } else if (lastDate == yesterdayKey) {
      _streakCount = savedStreak + 1;
      _todayReadCount = 0;
    } else {
      _streakCount = 1;
      _todayReadCount = 0;
    }
    _longestStreak = max(savedLongest, _streakCount);

    p.setInt(_kStreakCount, _streakCount);
    p.setInt(_kLongestStreak, _longestStreak);
    p.setString(_kLastReadDate, todayKey);
    p.setInt(_kTodayReadCount, _todayReadCount);
    p.setStringList(_kOpenedDates, _openedDates.toList());
  }

  String _dateKey(DateTime dt) =>
      '${dt.year.toString().padLeft(4, '0')}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';

  void _rebuildFeed({required String targetShlokId}) {
    final all = _repo.shloks;
    if (all.isEmpty) {
      _feed = const [];
      _currentFeedIndex = 0;
      return;
    }

    if (_feedOrder == FeedOrderMode.sequential) {
      _feed = List<GitaShlok>.from(all);
    } else {
      final iconic = <GitaShlok>[];
      final iconicSet = <String>{};
      for (final id in GitaRepository.iconicVerseIds) {
        final s = _repo.shlokById(id);
        if (s != null) {
          iconic.add(s);
          iconicSet.add(s.id);
        }
      }
      final rest = all.where((s) => !iconicSet.contains(s.id)).toList();
      final daySeed = DateTime.now().year * 1000 +
          DateTime.now().month * 40 +
          DateTime.now().day;
      rest.shuffle(Random(daySeed));
      _feed = [...iconic, ...rest];
    }

    final idx = _feed.indexWhere((s) => s.id == targetShlokId);
    _currentFeedIndex = idx >= 0 ? idx : 0;
    _currentShlokId = _feed[_currentFeedIndex].id;
  }

  Future<void> completeOnboarding({
    required GitaLanguage selectedLanguage,
    required FeedOrderMode selectedOrder,
  }) async {
    _language = selectedLanguage;
    _feedOrder = selectedOrder;
    _onboardingDone = true;

    // Pick a thoughtful companion language different from primary
    if (_secondaryLanguage == _language) {
      _secondaryLanguage = _language == GitaLanguage.english
          ? GitaLanguage.hindi
          : GitaLanguage.english;
    }

    await _repo.ensureLanguageLoaded(_language);
    final startId =
        selectedOrder == FeedOrderMode.sequential ? '1.1' : '2.47';
    _rebuildFeed(targetShlokId: startId);
    _jumpRevision++;

    final p = _prefs;
    if (p != null) {
      await p.setBool(_kOnboardingDone, true);
      await p.setString(_kLanguage, _language.code);
      await p.setString(_kSecondaryLanguage, _secondaryLanguage.code);
      await p.setString(_kFeedOrder, _feedOrder.name);
      await p.setString(_kCurrentShlokId, _currentShlokId);
    }
    notifyListeners();
    unawaited(syncHomeWidget());
    _triggerVideoPrewarm(immediate: true);
  }

  void onPageChanged(int index) {
    if (index < 0 || index >= _feed.length) return;
    _currentFeedIndex = index;
    _currentShlokId = _feed[index].id;
    _recordRead(_currentShlokId, persist: true);
    _prefs?.setString(_kCurrentShlokId, _currentShlokId);
    notifyListeners();
    unawaited(syncHomeWidget());
    _triggerVideoPrewarm(immediate: false);
  }

  void _recordRead(String shlokId, {required bool persist}) {
    final shlok = _repo.shlokById(shlokId);
    if (shlok == null) return;
    final added = _readIds.add(shlokId);
    if (added) {
      if (shlok.chapter >= 1 && shlok.chapter < _readCountByChapter.length) {
        _readCountByChapter[shlok.chapter]++;
      }
      _todayReadCount++;
      if (isAllChaptersCompleted && !_completionBadgeCelebrated) {
        _pendingCompletionCelebration = true;
      }
      if (persist && _prefs != null) {
        _prefs!.setStringList(_kReadIds, _readIds.toList());
        _prefs!.setInt(_kTodayReadCount, _todayReadCount);
        _prefs!.setString(_kLastReadDate, _dateKey(DateTime.now()));
      }
    }
  }

  void jumpToShlok(String shlokId) {
    final idx = _feed.indexWhere((s) => s.id == shlokId);
    if (idx < 0) return;
    _currentFeedIndex = idx;
    _currentShlokId = shlokId;
    _jumpRevision++;
    _recordRead(shlokId, persist: true);
    _prefs?.setString(_kCurrentShlokId, shlokId);
    notifyListeners();
    unawaited(syncHomeWidget());
    _triggerVideoPrewarm(immediate: true);
  }

  Future<void> setLanguage(GitaLanguage lang) async {
    if (_language == lang) return;
    await _repo.ensureLanguageLoaded(lang);
    _language = lang;
    notifyListeners();
    unawaited(_prefs?.setString(_kLanguage, lang.code));
    unawaited(syncHomeWidget());
    _triggerVideoPrewarm(immediate: true);
    if (_reminderEnabled) {
      unawaited(_rescheduleActiveReminder());
    }
  }

  Future<void> setSecondaryLanguage(GitaLanguage lang) async {
    if (_secondaryLanguage == lang) return;
    await _repo.ensureLanguageLoaded(lang);
    _secondaryLanguage = lang;
    notifyListeners();
    unawaited(_prefs?.setString(_kSecondaryLanguage, lang.code));
  }

  Future<void> setThemePreset(GitaThemePreset preset) async {
    if (_themePreset == preset) return;
    _themePreset = preset;
    notifyListeners();
    unawaited(_prefs?.setString(_kTheme, preset.id));
    unawaited(syncHomeWidget());
  }

  Future<void> setFeedOrder(FeedOrderMode mode) async {
    if (_feedOrder == mode) return;
    _feedOrder = mode;
    _rebuildFeed(targetShlokId: _currentShlokId);
    _jumpRevision++;
    notifyListeners();
    unawaited(_prefs?.setString(_kFeedOrder, mode.name));
    unawaited(syncHomeWidget());
    _triggerVideoPrewarm(immediate: true);
  }

  Future<void> setShowSanskrit(bool value) async {
    _showSanskrit = value;
    notifyListeners();
    unawaited(_prefs?.setBool(_kShowSanskrit, value));
  }

  Future<void> setShowTransliteration(bool value) async {
    _showTransliteration = value;
    notifyListeners();
    unawaited(_prefs?.setBool(_kShowTransliteration, value));
  }

  Future<void> setAmbientVideoEnabled(bool value) async {
    _ambientVideoEnabled = value;
    notifyListeners();
    unawaited(_prefs?.setBool(_kAmbientVideo, value));
  }

  Future<void> dismissWidgetTip() async {
    if (_widgetTipDismissed) return;
    _widgetTipDismissed = true;
    notifyListeners();
    unawaited(_prefs?.setBool(_kWidgetTipDismissed, true));
  }

  Future<void> setFontScale(double value) async {
    _fontScale = value.clamp(0.75, 1.35);
    notifyListeners();
    unawaited(_prefs?.setDouble(_kFontScale, _fontScale));
  }

  Future<void> stepFontScale(double delta) => setFontScale(_fontScale + delta);

  Future<void> setInsightFontScale(double value) async {
    _insightFontScale = value.clamp(0.65, 1.45);
    notifyListeners();
    unawaited(_prefs?.setDouble(_kInsightFontScale, _insightFontScale));
  }

  Future<void> stepInsightFontScale(double delta) =>
      setInsightFontScale(_insightFontScale + delta);

  Future<bool> toggleBookmark(String shlokId) async {
    final added = _bookmarks.add(shlokId);
    if (!added) {
      _bookmarks.remove(shlokId);
    }
    notifyListeners();
    unawaited(_prefs?.setStringList(_kBookmarks, _bookmarks.toList()));
    return added;
  }

  /// Prompts first-time users once upon first login into the app to allow
  /// daily notifications, defaulting automatically to 8:00 PM (20:00) without
  /// asking them to pick a time.
  Future<void> promptNotificationOnFirstLoginIfNeeded() async {
    if (_firstLoginNotifPrompted) return;
    _firstLoginNotifPrompted = true;
    await _prefs?.setBool(_kFirstLoginNotifPrompted, true);
    if (_reminderEnabled) return;
    // Ensure default 8:00 PM is persisted
    _reminderHour = 20;
    _reminderMinute = 0;
    unawaited(_prefs?.setInt(_kReminderHour, 20));
    unawaited(_prefs?.setInt(_kReminderMinute, 0));
    await setReminderEnabled(true);
  }

  Future<ReminderEnableStatus> setReminderEnabled(bool enabled) async {
    if (enabled) {
      final status =
          await ReminderService.instance.enableAndScheduleDailyReminder(
            hour: _reminderHour,
            minute: _reminderMinute,
            title: strings.reminderNotificationTitle,
            body: strings.reminderNotificationBody,
          );
      _reminderEnabled = status == ReminderEnableStatus.scheduled;
      notifyListeners();
      await _prefs?.setBool(_kReminderEnabled, _reminderEnabled);
      return status;
    } else {
      _reminderEnabled = false;
      notifyListeners();
      await _prefs?.setBool(_kReminderEnabled, false);
      await ReminderService.instance.cancelDailyReminder();
      return ReminderEnableStatus.unsupported;
    }
  }

  Future<void> setReminderTime(int hour, int minute) async {
    _reminderHour = hour.clamp(0, 23);
    _reminderMinute = minute.clamp(0, 59);
    notifyListeners();
    unawaited(_prefs?.setInt(_kReminderHour, _reminderHour));
    unawaited(_prefs?.setInt(_kReminderMinute, _reminderMinute));
    if (_reminderEnabled) {
      await _rescheduleActiveReminder();
    }
  }

  Future<void> _rescheduleActiveReminder() async {
    await ReminderService.instance.rescheduleExistingReminder(
      hour: _reminderHour,
      minute: _reminderMinute,
      title: strings.reminderNotificationTitle,
      body: strings.reminderNotificationBody,
    );
  }

  void cycleNextTheme() {
    const presets = GitaThemePreset.values;
    final idx = presets.indexOf(_themePreset);
    final next = presets[(idx + 1) % presets.length];
    setThemePreset(next);
  }

  Future<void> setWidgetMode(WidgetSyncMode mode) async {
    _widgetMode = mode;
    notifyListeners();
    unawaited(_prefs?.setString(_kWidgetMode, mode.name));
    unawaited(syncHomeWidget());
  }

  Future<void> pinShlokToWidget(String shlokId) async {
    _pinnedShlokId = shlokId;
    _widgetMode = WidgetSyncMode.pinnedShlok;
    notifyListeners();
    unawaited(_prefs?.setString(_kPinnedShlokId, shlokId));
    unawaited(_prefs?.setString(_kWidgetMode, _widgetMode.name));
    unawaited(syncHomeWidget());
  }

  Future<void> handleAppResumed() async {
    if (!_isReady || _feed.isEmpty) return;
    if (_prefs != null) {
      _refreshStreak(_prefs!);
    }
    final activeWidgetId =
        await HomeWidgetService.instance.readActiveWidgetShlokId();
    if (activeWidgetId != null &&
        activeWidgetId.isNotEmpty &&
        activeWidgetId != currentShlok.id &&
        _repo.shlokById(activeWidgetId) != null) {
      _externalJumpRevision++;
      jumpToShlok(activeWidgetId);
      return;
    }
    await syncHomeWidget();
    _triggerVideoPrewarm(immediate: false);
  }

  Future<void> syncHomeWidget() async {
    if (_feed.isEmpty) return;
    final target = widgetShlok;
    final startIdx = _feed.indexWhere((s) => s.id == target.id);
    final idx = startIdx >= 0 ? startIdx : 0;
    final queue = List<GitaShlok>.generate(
      min(15, _feed.length),
      (i) => _feed[(idx + i) % _feed.length],
    );

    await HomeWidgetService.instance.syncShlok(
      shlok: target,
      language: _language,
      palette: palette,
      repo: _repo,
      streakCount: _streakCount,
      readTodayDone: _todayReadCount > 0,
      upcomingQueue: queue,
    );
  }
}
