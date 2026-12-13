import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/gita_models.dart';

class _RegionalLanguagePack {
  const _RegionalLanguagePack({
    required this.chapters,
    required this.verses,
    required this.summaries,
    required this.commentaries,
  });

  final Map<String, String> chapters;
  final Map<String, String> verses;
  final Map<String, String> summaries;
  final Map<String, String> commentaries;
}

/// 100% offline local repository reading all 18 chapters, 701 shloks,
/// localized chapter summaries, commentaries, and video mappings from `assets/data/`.
class GitaRepository {
  GitaRepository._();
  static final GitaRepository instance = GitaRepository._();

  List<GitaChapter> _chapters = const [];
  List<GitaShlok> _shloks = const [];
  final Map<String, GitaShlok> _shlokById = {};
  final Map<int, List<GitaShlok>> _shloksByChapter = {};
  final Map<GitaLanguage, _RegionalLanguagePack> _regionalPacks = {};

  ShlokVideoEntry? _defaultAmbientVideo;
  final Map<String, ShlokVideoEntry> _verseVideos = {};
  final Map<String, ShlokVideoEntry> _chapterVideos = {};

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

    await _loadVideoManifest();
    _coreLoaded = true;
  }

  Future<void> _loadVideoManifest() async {
    try {
      final raw = await rootBundle.loadString('assets/data/videos.json');
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final def = decoded['default_ambient'];
      if (def is Map<String, dynamic>) {
        _defaultAmbientVideo = ShlokVideoEntry.fromJson(def);
      }
      final versesMap = decoded['verses'];
      if (versesMap is Map<String, dynamic>) {
        versesMap.forEach((k, v) {
          if (v is Map<String, dynamic>) {
            _verseVideos[k] = ShlokVideoEntry.fromJson(v);
          }
        });
      }
      final chaptersMap = decoded['chapters'];
      if (chaptersMap is Map<String, dynamic>) {
        chaptersMap.forEach((k, v) {
          if (v is Map<String, dynamic>) {
            _chapterVideos[k] = ShlokVideoEntry.fromJson(v);
          }
        });
      }
    } catch (_) {
      // Video manifest is optional; app still works cleanly without it.
    }
  }

  /// Resolves the best video for a shlok:
  /// 1) Exact shlok video (e.g. `verses["2.47"]`)
  /// 2) Chapter video (e.g. `chapters["2"]`)
  /// 3) Ambient fallback loop (`default_ambient`)
  ShlokVideoEntry? videoFor(GitaShlok shlok) {
    return _verseVideos[shlok.id] ??
        _chapterVideos['${shlok.chapter}'] ??
        _defaultAmbientVideo;
  }

  bool hasDedicatedVideo(GitaShlok shlok) =>
      _verseVideos.containsKey(shlok.id) ||
      _chapterVideos.containsKey('${shlok.chapter}');

  /// Lazily loads a regional language JSON asset (`lang_gu.json`, etc.) on demand
  /// and caches it in memory so switching languages is instantaneous and offline.
  Future<void> ensureLanguageLoaded(GitaLanguage lang) async {
    await ensureCoreLoaded();
    if (lang.isBundledInCore || _regionalPacks.containsKey(lang)) return;

    try {
      final raw =
          await rootBundle.loadString('assets/data/lang_${lang.code}.json');
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final chaptersMap = (decoded['chapters'] as Map<String, dynamic>? ?? {})
          .map((k, v) => MapEntry(k, v.toString()));
      final versesMap = (decoded['verses'] as Map<String, dynamic>? ?? {})
          .map((k, v) => MapEntry(k, v.toString()));
      final summariesMap =
          (decoded['summaries'] as Map<String, dynamic>? ?? {})
              .map((k, v) => MapEntry(k, v.toString()));
      final commentariesMap =
          (decoded['commentaries'] as Map<String, dynamic>? ?? {})
              .map((k, v) => MapEntry(k, v.toString()));

      _regionalPacks[lang] = _RegionalLanguagePack(
        chapters: chaptersMap,
        verses: versesMap,
        summaries: summariesMap,
        commentaries: commentariesMap,
      );
    } catch (_) {
      _regionalPacks[lang] = const _RegionalLanguagePack(
        chapters: {},
        verses: {},
        summaries: {},
        commentaries: {},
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

  /// Localized chapter overview in the user's selected language (zero English leakage).
  String chapterSummaryFor(GitaChapter chapter, GitaLanguage lang) {
    switch (lang) {
      case GitaLanguage.english:
        return chapter.summaryEn;
      case GitaLanguage.hindi:
      case GitaLanguage.sanskrit:
        return chapter.summaryHi;
      default:
        final pack = _regionalPacks[lang];
        final localized = pack?.summaries['${chapter.chapter}'];
        if (localized != null && localized.trim().isNotEmpty) {
          return localized;
        }
        return chapter.summaryHi;
    }
  }

  /// Returns native-language commentary/reflection strictly in the user's chosen language
  /// (returns null instead of unexpectedly leaking English when no separate commentary exists).
  String? commentaryFor(GitaShlok shlok, GitaLanguage lang) {
    switch (lang) {
      case GitaLanguage.english:
        return shlok.enCommentary.isNotEmpty ? shlok.enCommentary : null;
      case GitaLanguage.hindi:
      case GitaLanguage.sanskrit:
        return shlok.hiCommentary.isNotEmpty ? shlok.hiCommentary : null;
      default:
        final pack = _regionalPacks[lang];
        final native = pack?.commentaries[shlok.id];
        if (native != null && native.trim().isNotEmpty) {
          return native;
        }
        return null;
    }
  }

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
    final idx = ((epochDay * 37) % _shloks.length).abs();
    return _shloks[idx];
  }

  List<GitaShlok> search(String query, GitaLanguage activeLang) {
    final rawQ = query.trim().toLowerCase();
    if (rawQ.isEmpty) return const [];

    // Normalize common prefixes like "BG 2.47", "Shlok 2.47", "श्लोक 2-47", "2 47" -> "2.47"
    var normalizedId = rawQ
        .replaceFirst(
          RegExp(
            r'^(?:bg|bhagavad\s*gita|shlok|shloka|verse|ch|chapter|श्लोक|શ્લોક|अध्याय|અધ્યાય)\s*',
          ),
          '',
        )
        .trim();
    final verseMatch =
        RegExp(r'^(\d{1,2})[\.\:\-\s]+(\d{1,2})$').firstMatch(normalizedId);
    if (verseMatch != null) {
      normalizedId = '${verseMatch.group(1)}.${verseMatch.group(2)}';
    }

    final exactChapter = int.tryParse(normalizedId);
    final results = <GitaShlok>[];
    for (final s in _shloks) {
      final ch = chapterByNumber(s.chapter);
      final chTitleMatches = ch != null &&
          (ch.titleEn.toLowerCase().contains(rawQ) ||
              ch.titleHi.toLowerCase().contains(rawQ) ||
              ch.sanskritName.toLowerCase().contains(rawQ) ||
              ch.transliteration.toLowerCase().contains(rawQ) ||
              chapterTitleFor(ch, activeLang).toLowerCase().contains(rawQ));

      if (s.id == normalizedId ||
          (exactChapter != null && s.chapter == exactChapter) ||
          (normalizedId.contains('.') && s.id.startsWith(normalizedId)) ||
          chTitleMatches ||
          s.en.toLowerCase().contains(rawQ) ||
          s.hi.toLowerCase().contains(rawQ) ||
          s.sanskrit.contains(rawQ) ||
          s.transliteration.toLowerCase().contains(rawQ) ||
          translationFor(s, activeLang).toLowerCase().contains(rawQ)) {
        results.add(s);
        if (results.length >= 60) break;
      }
    }
    return results;
  }
}
