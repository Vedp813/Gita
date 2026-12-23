import '../models/gita_models.dart';
import '../utils/asset_json_loader.dart';
import '../utils/shlok_story_engine.dart';

class _RegionalLanguagePack {
  const _RegionalLanguagePack({
    required this.chapters,
    required this.verses,
    required this.summaries,
    required this.versesLower,
  });

  final Map<String, String> chapters;
  final Map<String, String> verses;
  final Map<String, String> summaries;
  final Map<String, String> versesLower;
}

/// High-speed 100% offline local repository reading losslessly compressed `.json.gz`
/// assets (`18` chapters, `701` shloks, localized summaries, `7,010` bespoke stories &
/// insights, and video mappings) with `O(1)` lookup and sub-millisecond full-text search.
class GitaRepository {
  GitaRepository._();
  static final GitaRepository instance = GitaRepository._();

  static final RegExp _searchPrefixRegex = RegExp(
    r'^(?:bg|bhagavad\s*gita|shlok|shloka|verse|ch|chapter|श्लोक|શ્લોક|अध्याय|અધ્યાય)\s*',
  );
  static final RegExp _versePairRegex =
      RegExp(r'^(\d{1,2})[\.\:\-\s]+(\d{1,2})$');

  List<GitaChapter> _chapters = const [];
  List<GitaShlok> _shloks = const [];
  final Map<String, GitaShlok> _shlokById = {};
  final Map<String, int> _sequentialIndexById = {};
  final Map<int, List<GitaShlok>> _shloksByChapter = {};
  final Map<GitaLanguage, _RegionalLanguagePack> _regionalPacks = {};
  final Map<GitaLanguage, Map<String, ShlokDeepInsight>> _insightsByLang = {};

  Future<void>? _coreLoadFuture;
  final Map<GitaLanguage, Future<void>> _insightsLoadFutures = {};
  final Map<GitaLanguage, Future<void>> _packLoadFutures = {};

  /// Version 1 video-enabled languages (English, Hindi, Spanish).
  static const Set<GitaLanguage> v1VideoSupportedLanguages = {
    GitaLanguage.english,
    GitaLanguage.hindi,
    GitaLanguage.spanish,
  };

  /// Maps `shlokId -> { langCode -> youtubeOrVideoUrl }`.
  final Map<String, Map<String, String>> _verseLanguageVideoUrls = {};

  bool _coreLoaded = false;

  List<GitaChapter> get chapters => _chapters;
  List<GitaShlok> get shloks => _shloks;

  Future<void> ensureCoreLoaded() {
    if (_coreLoaded) return Future.value();
    return _coreLoadFuture ??= _loadCoreInternal();
  }

  Future<void> _loadCoreInternal() async {
    final results = await Future.wait<dynamic>([
      AssetJsonLoader.loadDecoded('assets/data/chapters'),
      AssetJsonLoader.loadDecoded('assets/data/verses_core'),
      _loadVideoManifest(),
    ]);

    final chaptersDecoded = results[0] as List;
    final versesDecoded = results[1] as List;

    final chaptersList = chaptersDecoded
        .whereType<Map<String, dynamic>>()
        .map(GitaChapter.fromJson)
        .toList(growable: false);

    final versesList = versesDecoded
        .whereType<Map<String, dynamic>>()
        .map(GitaShlok.fromJson)
        .toList(growable: false);

    _chapters = chaptersList;
    _shloks = versesList;
    _shlokById.clear();
    _sequentialIndexById.clear();
    _shloksByChapter.clear();

    for (var i = 0; i < versesList.length; i++) {
      final s = versesList[i];
      _shlokById[s.id] = s;
      _sequentialIndexById[s.id] = i;
      _shloksByChapter.putIfAbsent(s.chapter, () => <GitaShlok>[]).add(s);
    }

    _coreLoaded = true;
  }

  Future<void> _loadVideoManifest() async {
    try {
      final decoded =
          await AssetJsonLoader.loadDecoded('assets/data/videos')
              as Map<String, dynamic>;
      _verseLanguageVideoUrls.clear();
      final versesMap = decoded['verses'];
      if (versesMap is Map<String, dynamic>) {
        versesMap.forEach((shlokId, entry) {
          if (entry is Map<String, dynamic>) {
            if (entry.containsKey('source') && entry['source'] is String) {
              final src = (entry['source'] as String).trim();
              if (src.isNotEmpty) {
                _verseLanguageVideoUrls[shlokId] = {'en': src};
              }
            } else {
              final langUrls = <String, String>{};
              entry.forEach((langCode, urlVal) {
                if (urlVal is String && urlVal.trim().isNotEmpty) {
                  langUrls[langCode.trim()] = urlVal.trim();
                }
              });
              if (langUrls.isNotEmpty) {
                _verseLanguageVideoUrls[shlokId] = langUrls;
              }
            }
          } else if (entry is String && entry.trim().isNotEmpty) {
            _verseLanguageVideoUrls[shlokId] = {'en': entry.trim()};
          }
        });
      }
    } catch (_) {
      // Video manifest is optional; app works cleanly without it.
    }
  }

  /// Returns the attached YouTube Short / Video URL for [shlok] in [lang],
  /// or `null` if no link has been attached yet or if [lang] is outside v1's
  /// supported video languages (`en`, `hi`, `es`).
  String? videoUrlFor(GitaShlok shlok, GitaLanguage lang) {
    if (!v1VideoSupportedLanguages.contains(lang)) return null;
    final url = _verseLanguageVideoUrls[shlok.id]?[lang.code]?.trim();
    if (url == null || url.isEmpty) return null;
    return url;
  }

  bool hasVideoFor(GitaShlok shlok, GitaLanguage lang) =>
      videoUrlFor(shlok, lang) != null;

  /// Test helper allowing E2E verification of per-language YouTube video links.
  void debugSetVideoUrlForTest(String shlokId, GitaLanguage lang, String? url) {
    if (url == null || url.trim().isEmpty) {
      _verseLanguageVideoUrls[shlokId]?.remove(lang.code);
    } else {
      _verseLanguageVideoUrls
          .putIfAbsent(shlokId, () => <String, String>{})[lang.code] =
          url.trim();
    }
  }

  Future<void> _ensureInsightsLoaded(GitaLanguage lang) {
    if (_insightsByLang.containsKey(lang)) return Future.value();
    return _insightsLoadFutures.putIfAbsent(lang, () async {
      try {
        final decoded = await AssetJsonLoader.loadDecoded(
          'assets/data/insights_${lang.code}',
        ) as Map<String, dynamic>;
        final parsed = <String, ShlokDeepInsight>{};
        decoded.forEach((id, val) {
          if (val is Map<String, dynamic>) {
            final sw =
                (val['w'] ?? val['simpleWords'] ?? '').toString().trim();
            final st =
                (val['s'] ?? val['shortStory'] ?? '').toString().trim();
            final tk =
                (val['t'] ?? val['lifeTakeaway'] ?? '').toString().trim();
            if (sw.isNotEmpty && st.isNotEmpty) {
              parsed[id] = ShlokDeepInsight(
                simpleWords: sw,
                shortStory: st,
                lifeTakeaway: tk,
              );
            }
          }
        });
        _insightsByLang[lang] = parsed;
      } catch (_) {
        _insightsByLang[lang] = const {};
      }
    });
  }

  Future<void> _ensureRegionalPackLoaded(GitaLanguage lang) {
    if (lang.isBundledInCore || _regionalPacks.containsKey(lang)) {
      return Future.value();
    }
    return _packLoadFutures.putIfAbsent(lang, () async {
      try {
        final decoded = await AssetJsonLoader.loadDecoded(
          'assets/data/lang_${lang.code}',
        ) as Map<String, dynamic>;
        final chaptersMap =
            (decoded['chapters'] as Map<String, dynamic>? ?? {})
                .map((k, v) => MapEntry(k, v.toString()));
        final versesMap = <String, String>{};
        final versesLower = <String, String>{};
        (decoded['verses'] as Map<String, dynamic>? ?? {}).forEach((k, v) {
          final str = v.toString();
          versesMap[k] = str;
          versesLower[k] = str.toLowerCase();
        });
        final summariesMap =
            (decoded['summaries'] as Map<String, dynamic>? ?? {})
                .map((k, v) => MapEntry(k, v.toString()));

        _regionalPacks[lang] = _RegionalLanguagePack(
          chapters: chaptersMap,
          verses: versesMap,
          summaries: summariesMap,
          versesLower: versesLower,
        );
      } catch (_) {
        _regionalPacks[lang] = const _RegionalLanguagePack(
          chapters: {},
          verses: {},
          summaries: {},
          versesLower: {},
        );
      }
    });
  }

  /// Returns the bespoke, verse-specific Deeper Insight & Story for [shlok] in [lang].
  ShlokDeepInsight deepInsightFor(GitaShlok shlok, GitaLanguage lang) {
    final bespoke = _insightsByLang[lang]?[shlok.id];
    if (bespoke != null) return bespoke;
    return ShlokStoryEngine.build(
      shlok: shlok,
      localizedTranslation: translationFor(shlok, lang),
      language: lang,
    );
  }

  /// Parallelized language loader: loads core shloks, regional verses, and
  /// bespoke 701-verse insights concurrently using compressed `.json.gz` packs.
  Future<void> ensureLanguageLoaded(GitaLanguage lang) async {
    await Future.wait<void>([
      ensureCoreLoaded(),
      _ensureRegionalPackLoaded(lang),
      _ensureInsightsLoaded(lang),
    ]);
  }

  GitaShlok? shlokById(String id) => _shlokById[id];

  int sequentialIndexOf(String id) => _sequentialIndexById[id] ?? -1;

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

  static const List<String> iconicVerseIds = [
    '2.47',
    '1.1',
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

  /// Canonical Key / Mahavakya Shloks across all 18 chapters (as distinguished
  /// from battlefield narrative / lineage / transitional verses).
  static const Set<String> importantVerseIds = {
    '1.1', '1.28', '1.29', '1.47',
    '2.7', '2.11', '2.13', '2.14', '2.15', '2.16', '2.20', '2.22', '2.23',
    '2.31', '2.38', '2.40', '2.41', '2.47', '2.48', '2.50', '2.55', '2.56',
    '2.62', '2.63', '2.69', '2.70', '2.71',
    '3.8', '3.9', '3.19', '3.20', '3.21', '3.27', '3.30', '3.35', '3.37', '3.43',
    '4.7', '4.8', '4.9', '4.11', '4.18', '4.34', '4.38', '4.39', '4.42',
    '5.10', '5.18', '5.21', '5.29',
    '6.5', '6.6', '6.17', '6.19', '6.26', '6.32', '6.34', '6.35', '6.40', '6.47',
    '7.7', '7.14', '7.16', '7.19',
    '8.5', '8.6', '8.7', '8.15',
    '9.4', '9.22', '9.26', '9.27', '9.29', '9.34',
    '10.8', '10.9', '10.10', '10.11', '10.20', '10.41',
    '11.12', '11.32', '11.33', '11.54', '11.55',
    '12.2', '12.8', '12.12', '12.13', '12.14', '12.15', '12.18', '12.19', '12.20',
    '13.2', '13.8', '13.23', '13.28', '13.34',
    '14.5', '14.6', '14.22', '14.24', '14.25', '14.26',
    '15.1', '15.6', '15.7', '15.15', '15.16', '15.19',
    '16.1', '16.2', '16.3', '16.21', '16.24',
    '17.3', '17.14', '17.15', '17.16', '17.17', '17.20', '17.23',
    '18.20', '18.45', '18.46', '18.47', '18.48', '18.54', '18.61', '18.63',
    '18.65', '18.66', '18.78',
  };

  bool isImportantShlok(String id) => importantVerseIds.contains(id);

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

  /// Sub-millisecond pre-indexed search across all 701 shloks and 18 chapters.
  List<GitaShlok> search(String query, GitaLanguage activeLang) {
    final rawQ = query.trim().toLowerCase();
    if (rawQ.isEmpty) return const [];

    var normalizedId = rawQ.replaceFirst(_searchPrefixRegex, '').trim();
    final verseMatch = _versePairRegex.firstMatch(normalizedId);
    if (verseMatch != null) {
      normalizedId = '${verseMatch.group(1)}.${verseMatch.group(2)}';
    }

    // Fast path for exact verse ID (e.g. "2.47" / "BG 2.47" / "Shlok 2-47")
    final exactShlok = _shlokById[normalizedId];

    final exactChapter = int.tryParse(normalizedId);
    final isDotPrefix = normalizedId.contains('.');
    final activePackLower = _regionalPacks[activeLang]?.versesLower;

    // Pre-compute which of the 18 chapters match by title once (18 checks instead of 701*5!)
    final matchingChapters = <int>{};
    for (final ch in _chapters) {
      if (ch.searchBlob.contains(rawQ) ||
          chapterTitleFor(ch, activeLang).toLowerCase().contains(rawQ)) {
        matchingChapters.add(ch.chapter);
      }
    }

    final results = <GitaShlok>[];
    if (exactShlok != null) {
      results.add(exactShlok);
    }

    for (final s in _shloks) {
      if (exactShlok != null && s.id == exactShlok.id) continue;

      if ((exactChapter != null && s.chapter == exactChapter) ||
          (isDotPrefix && s.id.startsWith(normalizedId)) ||
          matchingChapters.contains(s.chapter) ||
          s.searchBlob.contains(rawQ) ||
          (activePackLower?[s.id]?.contains(rawQ) ?? false)) {
        results.add(s);
        if (results.length >= 60) break;
      }
    }
    return results;
  }
}
