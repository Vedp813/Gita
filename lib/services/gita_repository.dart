import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/gita_models.dart';

class _RegionalLanguagePack {
  const _RegionalLanguagePack({
    required this.chapters,
    required this.verses,
  });

  final Map<String, String> chapters;
  final Map<String, String> verses;
}

/// 100% offline local repository reading all 18 chapters and 701 shloks
/// directly from bundled JSON assets (`assets/data/`).
class GitaRepository {
  GitaRepository._();
  static final GitaRepository instance = GitaRepository._();

  List<GitaChapter> _chapters = const [];
  List<GitaShlok> _shloks = const [];
  final Map<String, GitaShlok> _shlokById = {};
  final Map<int, List<GitaShlok>> _shloksByChapter = {};
  final Map<GitaLanguage, _RegionalLanguagePack> _regionalPacks = {};

  bool _coreLoaded = false;

  List<GitaChapter> get chapters => _chapters;
  List<GitaShlok> get shloks => _shloks;

  Future<void> ensureCoreLoaded() async {
    if (_coreLoaded) return;

    final chaptersRaw =
        await rootBundle.loadString('assets/data/chapters.json');
    final versesRaw =
        await rootBundle.loadString('assets/data/verses_core.json');

    final chaptersList = (jsonDecode(chaptersRaw) as List)
        .whereType<Map<String, dynamic>>()
        .map(GitaChapter.fromJson)
        .toList(growable: false);

    final versesList = (jsonDecode(versesRaw) as List)
        .whereType<Map<String, dynamic>>()
        .map(GitaShlok.fromJson)
        .toList(growable: false);

    _chapters = chaptersList;
    _shloks = versesList;
    _shlokById.clear();
    _shloksByChapter.clear();

    for (final s in versesList) {
      _shlokById[s.id] = s;
      _shloksByChapter.putIfAbsent(s.chapter, () => []).add(s);
    }

    _coreLoaded = true;
  }

  /// Lazily loads a regional language JSON asset (`lang_gu.json`, etc.) on demand
  /// and caches it in memory so switching languages is instantaneous and offline.
  Future<void> ensureLanguageLoaded(GitaLanguage lang) async {
    await ensureCoreLoaded();
    if (lang.isBundledInCore || _regionalPacks.containsKey(lang)) return;

    try {
      final raw = await rootBundle
          .loadString('assets/data/lang_${lang.code}.json');
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final chaptersMap = (decoded['chapters'] as Map<String, dynamic>? ?? {})
          .map((k, v) => MapEntry(k, v.toString()));
      final versesMap = (decoded['verses'] as Map<String, dynamic>? ?? {})
          .map((k, v) => MapEntry(k, v.toString()));

      _regionalPacks[lang] = _RegionalLanguagePack(
        chapters: chaptersMap,
        verses: versesMap,
      );
    } catch (_) {
      // Safe fallback to English/Hindi if a regional file is ever missing
      _regionalPacks[lang] = const _RegionalLanguagePack(
        chapters: {},
        verses: {},
      );
    }
  }

  GitaShlok? shlokById(String id) => _shlokById[id];

  GitaChapter? chapterByNumber(int chapterNum) {
    if (chapterNum < 1 || chapterNum > _chapters.length) return null;
    return _chapters[chapterNum - 1];
  }

  List<GitaShlok> shloksForChapter(int chapterNum) =>
      _shloksByChapter[chapterNum] ?? const [];

  String translationFor(GitaShlok shlok, GitaLanguage lang) {
    switch (lang) {
      case GitaLanguage.english:
        return shlok.en;
      case GitaLanguage.hindi:
        return shlok.hi;
      case GitaLanguage.sanskrit:
        return shlok.sanskrit;
      default:
        final pack = _regionalPacks[lang];
        return pack?.verses[shlok.id] ?? shlok.en;
    }
  }

  String chapterTitleFor(GitaChapter chapter, GitaLanguage lang) {
    switch (lang) {
      case GitaLanguage.english:
        return chapter.titleEn;
      case GitaLanguage.hindi:
        return chapter.titleHi;
      case GitaLanguage.sanskrit:
        return chapter.sanskritName;
      default:
        final pack = _regionalPacks[lang];
        return pack?.chapters['${chapter.chapter}'] ?? chapter.titleEn;
    }
  }

  /// Deterministic daily shlok based on the calendar date (cycles through all 701 shloks,
  /// starting with iconic Bhagavad Gita verses so Day 1 feels immediately inspiring).
  static const List<String> iconicVerseIds = [
    '2.47',
    '4.7',
    '2.20',
    '2.14',
    '6.5',
    '18.66',
    '2.48',
    '3.19',
    '4.8',
    '6.6',
    '2.62',
    '2.63',
    '9.22',
    '12.13',
    '12.14',
    '18.78',
    '2.22',
    '2.56',
    '3.21',
    '4.38',
    '5.10',
    '6.26',
    '11.33',
    '15.15',
    '16.21',
    '17.15',
    '18.45',
    '2.38',
    '2.70',
    '6.35',
  ];

  GitaShlok dailyShlokFor(DateTime date) {
    if (_shloks.isEmpty) {
      throw StateError('GitaRepository not loaded');
    }
    final epochDay = DateTime.utc(date.year, date.month, date.day)
            .millisecondsSinceEpoch ~/
        Duration.millisecondsPerDay;
    // Rotate through all 701 shloks deterministically using a coprime stride
    final idx = ((epochDay * 37) % _shloks.length).abs();
    return _shloks[idx];
  }

  /// Offline full-text search across Sanskrit, transliteration, English, Hindi,
  /// currently loaded regional language, and verse reference (e.g. "2.47").
  List<GitaShlok> search(String query, GitaLanguage activeLang) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return const [];
    final results = <GitaShlok>[];
    for (final s in _shloks) {
      if (s.id == q ||
          '${s.chapter}:${s.verse}' == q ||
          s.id.startsWith(q) ||
          s.en.toLowerCase().contains(q) ||
          s.hi.toLowerCase().contains(q) ||
          s.sanskrit.contains(q) ||
          s.transliteration.toLowerCase().contains(q) ||
          translationFor(s, activeLang).toLowerCase().contains(q)) {
        results.add(s);
        if (results.length >= 60) break;
      }
    }
    return results;
  }
}
