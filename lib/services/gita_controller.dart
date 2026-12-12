import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
  static const _kFontScale = 'gita.font_scale.v1';
  static const _kBookmarks = 'gita.bookmarks.v1';
  static const _kReadIds = 'gita.read_ids.v1';
  static const _kStreakCount = 'gita.streak_count.v1';
  static const _kLastReadDate = 'gita.last_read_date.v1';
  static const _kTodayReadCount = 'gita.today_read_count.v1';

  SharedPreferences? _prefs;

  bool _isReady = false;
  bool _onboardingDone = false;
  GitaLanguage _language = GitaLanguage.english;
  GitaLanguage _secondaryLanguage = GitaLanguage.hindi;
  GitaThemePreset _themePreset = GitaThemePreset.midnightSaffron;
  FeedOrderMode _feedOrder = FeedOrderMode.sequential;
  WidgetSyncMode _widgetMode = WidgetSyncMode.followCurrent;

  bool _showSanskrit = true;
  bool _showTransliteration = true;
  double _fontScale = 1.0;

  String _currentShlokId = '2.47';
  String _pinnedShlokId = '2.47';
  List<GitaShlok> _feed = const [];
  int _currentFeedIndex = 0;

  final Set<String> _bookmarks = {};
  final Set<String> _readIds = {};
  int _streakCount = 1;
  int _todayReadCount = 0;

  /// Incremented whenever the controller requests the vertical PageView to jump
  /// programmatically (e.g. from Chapters, Saved, Search, or Home Screen Widget tap).
  int _jumpRevision = 0;

  // Getters
  bool get isReady => _isReady;
  bool get onboardingDone => _onboardingDone;
  GitaLanguage get language => _language;
  GitaLanguage get secondaryLanguage => _secondaryLanguage;
  GitaThemePreset get themePreset => _themePreset;
  GitaPalette get palette => GitaThemes.of(_themePreset);
  FeedOrderMode get feedOrder => _feedOrder;
  WidgetSyncMode get widgetMode => _widgetMode;
  bool get showSanskrit => _showSanskrit;
  bool get showTransliteration => _showTransliteration;
  double get fontScale => _fontScale;

  List<GitaChapter> get chapters => _repo.chapters;
  List<GitaShlok> get allShloks => _repo.shloks;
  List<GitaShlok> get feed => _feed;
  int get currentFeedIndex => _currentFeedIndex;
  int get jumpRevision => _jumpRevision;
  String get pinnedShlokId => _pinnedShlokId;

  GitaShlok get currentShlok {
    if (_feed.isEmpty) {
      throw StateError('Feed is empty');
    }
    return _feed[_currentFeedIndex.clamp(0, _feed.length - 1)];
  }

  GitaShlok get dailyShlok => _repo.dailyShlokFor(DateTime.now());

  GitaShlok get widgetShlok {
    switch (_widgetMode) {
      case WidgetSyncMode.followCurrent:
        return currentShlok;
      case WidgetSyncMode.dailyShlok:
        return dailyShlok;
      case WidgetSyncMode.pinnedShlok:
        return _repo.shlokById(_pinnedShlokId) ?? currentShlok;
    }
  }

  Set<String> get bookmarkIds => Set.unmodifiable(_bookmarks);
  Set<String> get readIds => Set.unmodifiable(_readIds);
  int get streakCount => _streakCount;
  int get todayReadCount => _todayReadCount;
  double get overallProgress =>
      allShloks.isEmpty ? 0 : (_readIds.length / allShloks.length).clamp(0, 1);

  List<GitaShlok> get bookmarkedShloks => _repo.shloks
      .where((s) => _bookmarks.contains(s.id))
      .toList(growable: false);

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

  GitaChapter? chapterByNumber(int chapterNum) =>
      _repo.chapterByNumber(chapterNum);

  List<GitaShlok> shloksForChapter(int chapterNum) =>
      _repo.shloksForChapter(chapterNum);

  List<GitaShlok> search(String query) => _repo.search(query, _language);

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    final p = _prefs!;

    _onboardingDone = p.getBool(_kOnboardingDone) ?? false;
    _language = GitaLanguage.fromCode(p.getString(_kLanguage));
    _secondaryLanguage = GitaLanguage.fromCode(
      p.getString(_kSecondaryLanguage) ?? 'hi',
    );
    _themePreset = GitaThemePreset.fromId(p.getString(_kTheme));
    _feedOrder = FeedOrderMode.fromName(p.getString(_kFeedOrder));
    _widgetMode = WidgetSyncMode.fromName(p.getString(_kWidgetMode));
    _showSanskrit = p.getBool(_kShowSanskrit) ?? true;
    _showTransliteration = p.getBool(_kShowTransliteration) ?? true;
    _fontScale = (p.getDouble(_kFontScale) ?? 1.0).clamp(0.85, 1.3);
    _currentShlokId = p.getString(_kCurrentShlokId) ?? '2.47';
    _pinnedShlokId = p.getString(_kPinnedShlokId) ?? '2.47';

    _bookmarks
      ..clear()
      ..addAll(p.getStringList(_kBookmarks) ?? const []);
    _readIds
      ..clear()
      ..addAll(p.getStringList(_kReadIds) ?? const []);

    _refreshStreak(p);

    await _repo.ensureLanguageLoaded(_language);
    if (_secondaryLanguage != _language) {
      await _repo.ensureLanguageLoaded(_secondaryLanguage);
    }

    _rebuildFeed(targetShlokId: _currentShlokId);
    _recordRead(currentShlok.id, persist: false);
    _isReady = true;
    notifyListeners();

    await HomeWidgetService.instance.init(
      onWidgetTap: (shlokId) {
        jumpToShlok(shlokId);
      },
    );
    await syncHomeWidget();
  }

  void _refreshStreak(SharedPreferences p) {
    final todayKey = _dateKey(DateTime.now());
    final yesterdayKey =
        _dateKey(DateTime.now().subtract(const Duration(days: 1)));
    final lastDate = p.getString(_kLastReadDate);
    final savedStreak = p.getInt(_kStreakCount) ?? 0;

    if (lastDate == todayKey) {
      _streakCount = max(1, savedStreak);
      _todayReadCount = p.getInt(_kTodayReadCount) ?? 0;
    } else if (lastDate == yesterdayKey) {
      _streakCount = savedStreak + 1;
      _todayReadCount = 0;
      p.setInt(_kStreakCount, _streakCount);
      p.setString(_kLastReadDate, todayKey);
      p.setInt(_kTodayReadCount, 0);
    } else {
      _streakCount = 1;
      _todayReadCount = 0;
      p.setInt(_kStreakCount, 1);
      p.setString(_kLastReadDate, todayKey);
      p.setInt(_kTodayReadCount, 0);
    }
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
      // Discovery mode: start with iconic verses first, then deterministically shuffled remaining shloks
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

    await _repo.ensureLanguageLoaded(_language);
    final startId =
        selectedOrder == FeedOrderMode.sequential ? '1.1' : '2.47';
    _rebuildFeed(targetShlokId: startId);
    _jumpRevision++;

    final p = _prefs;
    if (p != null) {
      await p.setBool(_kOnboardingDone, true);
      await p.setString(_kLanguage, _language.code);
      await p.setString(_kFeedOrder, _feedOrder.name);
      await p.setString(_kCurrentShlokId, _currentShlokId);
    }
    notifyListeners();
    await syncHomeWidget();
  }

  /// Called when the user swipes vertically to a new shlok page in the feed.
  void onPageChanged(int index) {
    if (index < 0 || index >= _feed.length) return;
    _currentFeedIndex = index;
    _currentShlokId = _feed[index].id;
    _recordRead(_currentShlokId, persist: true);
    _prefs?.setString(_kCurrentShlokId, _currentShlokId);
    notifyListeners();

    if (_widgetMode == WidgetSyncMode.followCurrent) {
      syncHomeWidget();
    }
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
    if (_widgetMode == WidgetSyncMode.followCurrent) {
      syncHomeWidget();
    }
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
    await _prefs?.setBool(_kShowSanskrit, value);
    notifyListeners();
  }

  Future<void> setShowTransliteration(bool value) async {
    _showTransliteration = value;
    await _prefs?.setBool(_kShowTransliteration, value);
    notifyListeners();
  }

  Future<void> setFontScale(double value) async {
    _fontScale = value.clamp(0.85, 1.3);
    await _prefs?.setDouble(_kFontScale, _fontScale);
    notifyListeners();
  }

  Future<bool> toggleBookmark(String shlokId) async {
    final added = _bookmarks.add(shlokId);
    if (!added) {
      _bookmarks.remove(shlokId);
    }
    await _prefs?.setStringList(_kBookmarks, _bookmarks.toList());
    notifyListeners();
    return added;
  }

  Future<void> setWidgetMode(WidgetSyncMode mode) async {
    _widgetMode = mode;
    notifyListeners();
    unawaited(_prefs?.setString(_kWidgetMode, mode.name));
    unawaited(syncHomeWidget());
  }

  /// Pins a specific shlok directly onto the Home Screen Widget.
  Future<void> pinShlokToWidget(String shlokId) async {
    _pinnedShlokId = shlokId;
    _widgetMode = WidgetSyncMode.pinnedShlok;
    notifyListeners();
    unawaited(_prefs?.setString(_kPinnedShlokId, shlokId));
    unawaited(_prefs?.setString(_kWidgetMode, _widgetMode.name));
    unawaited(syncHomeWidget());
  }

  /// Syncs any shlok advancement triggered directly from the Home Screen Widget
  /// while the app was backgrounded, then refreshes the upcoming widget queue.
  Future<void> handleAppResumed() async {
    if (!_isReady || _feed.isEmpty) return;
    if (_widgetMode == WidgetSyncMode.followCurrent) {
      final activeWidgetId =
          await HomeWidgetService.instance.readActiveWidgetShlokId();
      if (activeWidgetId != null &&
          activeWidgetId.isNotEmpty &&
          activeWidgetId != currentShlok.id &&
          _repo.shlokById(activeWidgetId) != null) {
        jumpToShlok(activeWidgetId);
        return;
      }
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
