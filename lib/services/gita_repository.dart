import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/gita_models.dart';
import '../utils/shlok_story_engine.dart';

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
  final Map<GitaLanguage, Map<String, ShlokDeepInsight>> _insightsByLang = {};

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
    await _ensureInsightsLoaded(GitaLanguage.english);
    _coreLoaded = true;
  }

  Future<void> _loadVideoManifest() async {
    try {
      final raw = await rootBundle.loadString('assets/data/videos.json');
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      _verseLanguageVideoUrls.clear();
      final versesMap = decoded['verses'];
      if (versesMap is Map<String, dynamic>) {
        versesMap.forEach((shlokId, entry) {
          if (entry is Map<String, dynamic>) {
            // Support either per-language map {"en": "https://...", "hi": "...", "es": "..."}
            // or legacy {"source": "https://..."}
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

  Future<void> _ensureInsightsLoaded(GitaLanguage lang) async {
    if (_insightsByLang.containsKey(lang)) return;
    try {
      final raw = await rootBundle
          .loadString('assets/data/insights_${lang.code}.json');
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final parsed = <String, ShlokDeepInsight>{};
      decoded.forEach((id, val) {
        if (val is Map<String, dynamic>) {
          final sw = (val['simpleWords'] ?? val['w'] ?? '').toString().trim();
          final st = (val['shortStory'] ?? val['s'] ?? '').toString().trim();
          final tk = (val['lifeTakeaway'] ?? val['t'] ?? '').toString().trim();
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

  /// Lazily loads a regional language JSON asset (`lang_gu.json`, etc.) and its
  /// bespoke 701-verse `insights_<lang>.json` pack on demand.
  Future<void> ensureLanguageLoaded(GitaLanguage lang) async {
    await ensureCoreLoaded();
    await _ensureInsightsLoaded(lang);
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

  /// Canonical Key / Mahavakya Shloks across all 18 chapters (as distinguished
  /// from battlefield narrative / lineage / transitional verses).
  static const Set<String> importantVerseIds = {
    // Ch 1: Arjuna's core moral crisis
    '1.1', '1.28', '1.29', '1.47',
    // Ch 2: Sankhya & Karma Yoga core teachings
    '2.7', '2.11', '2.13', '2.14', '2.15', '2.16', '2.20', '2.22', '2.23',
    '2.31', '2.38', '2.40', '2.41', '2.47', '2.48', '2.50', '2.55', '2.56',
    '2.62', '2.63', '2.69', '2.70', '2.71',
    // Ch 3: Karma Yoga & leading by example
    '3.8', '3.9', '3.19', '3.20', '3.21', '3.27', '3.30', '3.35', '3.37', '3.43',
    // Ch 4: Avatar & purifying fire of wisdom
    '4.7', '4.8', '4.9', '4.11', '4.18', '4.34', '4.38', '4.39', '4.42',
    // Ch 5: Lotus-leaf detachment & equal vision
    '5.10', '5.18', '5.21', '5.29',
    // Ch 6: Mind mastery & meditation
    '6.5', '6.6', '6.17', '6.19', '6.26', '6.32', '6.34', '6.35', '6.40', '6.47',
    // Ch 7: Thread through the pearls
    '7.7', '7.14', '7.16', '7.19',
    // Ch 8: Constant remembrance
    '8.5', '8.6', '8.7', '8.15',
    // Ch 9: A leaf, a flower, a fruit, or water
    '9.4', '9.22', '9.26', '9.27', '9.29', '9.34',
    // Ch 10: Divine spark in all excellence
    '10.8', '10.9', '10.10', '10.11', '10.20', '10.41',
    // Ch 11: Cosmic vision & becoming an instrument
    '11.12', '11.32', '11.33', '11.54', '11.55',
    // Ch 12: Qualities of a peaceful, beloved person
    '12.2', '12.8', '12.12', '12.13', '12.14', '12.15', '12.18', '12.19', '12.20',
    // Ch 13: Field & Knower of the field
    '13.2', '13.8', '13.23', '13.28', '13.34',
    // Ch 14: Rising above the three Gunas
    '14.5', '14.6', '14.22', '14.24', '14.25', '14.26',
    // Ch 15: Eternal tree & inner flame
    '15.1', '15.6', '15.7', '15.15', '15.16', '15.19',
    // Ch 16: Fearless virtues vs three gates of self-ruin
    '16.1', '16.2', '16.3', '16.21', '16.24',
    // Ch 17: Discipline of speech, mind & giving
    '17.3', '17.14', '17.15', '17.16', '17.17', '17.20', '17.23',
    // Ch 18: Final synthesis & fearless surrender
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
