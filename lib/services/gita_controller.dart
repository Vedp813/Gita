import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/gita_strings.dart';
import '../models/gita_models.dart';
import '../theme/gita_themes.dart';
import 'gita_repository.dart';
import 'home_widget_service.dart';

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
  static const _kBookmarks = 'gita.bookmarks.v1';
  static const _kBookmarkTags = 'gita.bookmark_tags.v1';
  static const _kReadIds = 'gita.read_ids.v1';
  static const _kStreakCount = 'gita.streak_count.v1';
  static const _kLongestStreak = 'gita.longest_streak.v1';
  static const _kOpenedDates = 'gita.opened_dates.v1';
  static const _kLastReadDate = 'gita.last_read_date.v1';
  static const _kTodayReadCount = 'gita.today_read_count.v1';

  SharedPreferences? _prefs;

  bool _isReady = false;
  bool _onboardingDone = false;
  GitaLanguage _language = GitaLanguage.english;
  GitaLanguage _secondaryLanguage = GitaLanguage.hindi;
  GitaThemePreset _themePreset = GitaThemePreset.midnightSaffron;
  FeedOrderMode _feedOrder = FeedOrderMode.discovery;
  WidgetSyncMode _widgetMode = WidgetSyncMode.followCurrent;

  bool _showSanskrit = true;
  bool _showTransliteration = true;
  bool _ambientVideoEnabled = true;
  bool _widgetTipDismissed = false;
  double _fontScale = 1.0;

  String _currentShlokId = '2.47';
  String _pinnedShlokId = '2.47';
  List<GitaShlok> _feed = const [];
  int _currentFeedIndex = 0;

  final Set<String> _bookmarks = {};
  final Map<String, String> _bookmarkTags = {}; // shlokId -> BookmarkTag.id
  final Set<String> _readIds = {};
  final Set<String> _openedDates = {};
  int _streakCount = 1;
  int _longestStreak = 1;
  int _todayReadCount = 0;

  int _jumpRevision = 0;
  int _externalJumpRevision = 0;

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

  List<GitaShlok> bookmarkedShloksForTag(BookmarkTag? tag) {
    if (tag == null) return bookmarkedShloks;
    return _repo.shloks
        .where((s) => _bookmarks.contains(s.id) && _bookmarkTags[s.id] == tag.id)
        .toList(growable: false);
  }

  BookmarkTag? tagForBookmark(String shlokId) =>
      BookmarkTag.fromId(_bookmarkTags[shlokId]);

  bool isBookmarked(String shlokId) => _bookmarks.contains(shlokId);
  bool isRead(String shlokId) => _readIds.contains(shlokId);

  int readCountForChapter(int chapter) {
    final verses = _repo.shloksForChapter(chapter);
    return verses.where((s) => _readIds.contains(s.id)).length;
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

  String? commentaryFor(GitaShlok shlok, [GitaLanguage? lang]) =>
      _repo.commentaryFor(shlok, lang ?? _language);

  ShlokVideoEntry? videoFor(GitaShlok shlok) => _repo.videoFor(shlok);
  bool hasDedicatedVideo(GitaShlok shlok) => _repo.hasDedicatedVideo(shlok);

  GitaChapter? chapterByNumber(int chapterNum) =>
      _repo.chapterByNumber(chapterNum);

  List<GitaShlok> shloksForChapter(int chapterNum) =>
      _repo.shloksForChapter(chapterNum);

  List<GitaShlok> search(String query) => _repo.search(query, _language);

  /// Sequential adjacent verse helpers for the accessible Detailed Verse Reader.
  GitaShlok? previousSequentialShlok(GitaShlok shlok) {
    final idx = _repo.shloks.indexWhere((s) => s.id == shlok.id);
    if (idx <= 0) return null;
    return _repo.shloks[idx - 1];
  }

  GitaShlok? nextSequentialShlok(GitaShlok shlok) {
    final idx = _repo.shloks.indexWhere((s) => s.id == shlok.id);
    if (idx < 0 || idx >= _repo.shloks.length - 1) return null;
    return _repo.shloks[idx + 1];
  }

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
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
    _fontScale = (p.getDouble(_kFontScale) ?? 1.0).clamp(0.85, 1.35);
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

    final rawTags = p.getString(_kBookmarkTags);
    _bookmarkTags.clear();
    if (rawTags != null && rawTags.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawTags);
        if (decoded is Map) {
          decoded.forEach((k, v) {
            _bookmarkTags[k.toString()] = v.toString();
          });
        }
      } catch (_) {}
    }

    _refreshStreak(p);

    await _repo.ensureLanguageLoaded(_language);
    if (_secondaryLanguage != _language) {
      await _repo.ensureLanguageLoaded(_secondaryLanguage);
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
    await _repo.ensureLanguageLoaded(_secondaryLanguage);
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
  }

  void onPageChanged(int index) {
    if (index < 0 || index >= _feed.length) return;
    _currentFeedIndex = index;
    _currentShlokId = _feed[index].id;
    _recordRead(_currentShlokId, persist: true);
    _prefs?.setString(_kCurrentShlokId, _currentShlokId);
    notifyListeners();
    unawaited(syncHomeWidget());
  }

  void _recordRead(String shlokId, {required bool persist}) {
    final added = _readIds.add(shlokId);
    if (added) {
      _todayReadCount++;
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
  }

  Future<void> setLanguage(GitaLanguage lang) async {
    if (_language == lang) return;
    await _repo.ensureLanguageLoaded(lang);
    _language = lang;
    notifyListeners();
    unawaited(_prefs?.setString(_kLanguage, lang.code));
    unawaited(syncHomeWidget());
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
    _fontScale = value.clamp(0.85, 1.35);
    notifyListeners();
    unawaited(_prefs?.setDouble(_kFontScale, _fontScale));
  }

  Future<void> stepFontScale(double delta) => setFontScale(_fontScale + delta);

  Future<bool> toggleBookmark(String shlokId) async {
    final added = _bookmarks.add(shlokId);
    if (!added) {
      _bookmarks.remove(shlokId);
      _bookmarkTags.remove(shlokId);
      unawaited(_prefs?.setString(_kBookmarkTags, jsonEncode(_bookmarkTags)));
    }
    notifyListeners();
    unawaited(_prefs?.setStringList(_kBookmarks, _bookmarks.toList()));
    return added;
  }

  Future<void> setBookmarkTag(String shlokId, BookmarkTag? tag) async {
    _bookmarks.add(shlokId);
    if (tag == null) {
      _bookmarkTags.remove(shlokId);
    } else {
      _bookmarkTags[shlokId] = tag.id;
    }
    notifyListeners();
    unawaited(_prefs?.setStringList(_kBookmarks, _bookmarks.toList()));
    unawaited(_prefs?.setString(_kBookmarkTags, jsonEncode(_bookmarkTags)));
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
      upcomingQueue: queue,
    );
  }
}
