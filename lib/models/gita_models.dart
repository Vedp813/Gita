/// All supported offline languages for the Bhagavad Gita shloks.
enum GitaLanguage {
  english('en', 'English', 'English', 'EN', isBundledInCore: true),
  hindi('hi', 'हिन्दी', 'Hindi', 'हिं', isBundledInCore: true),
  gujarati('gu', 'ગુજરાતી', 'Gujarati', 'ગુજ'),
  marathi('mr', 'मराठी', 'Marathi', 'मरा'),
  sanskrit('sa', 'संस्कृतम्', 'Sanskrit', 'संस्कृ', isBundledInCore: true),
  tamil('ta', 'தமிழ்', 'Tamil', 'தமி'),
  telugu('te', 'తెలుగు', 'Telugu', 'తెలు'),
  kannada('kn', 'ಕನ್ನಡ', 'Kannada', 'ಕನ್ನ'),
  bengali('bn', 'বাংলা', 'Bengali', 'বাং');

  const GitaLanguage(
    this.code,
    this.nativeName,
    this.englishName,
    this.shortBadge, {
    this.isBundledInCore = false,
  });

  final String code;
  final String nativeName;
  final String englishName;
  final String shortBadge;
  final bool isBundledInCore;

  static GitaLanguage fromCode(String? code) {
    return GitaLanguage.values.firstWhere(
      (lang) => lang.code == code,
      orElse: () => GitaLanguage.english,
    );
  }
}

/// How the vertical shlok feed orders verses.
enum FeedOrderMode {
  sequential('Sequential', 'Chapter 1 to 18 in order'),
  discovery('Discovery', 'Curated & shuffled wisdom flow');

  const FeedOrderMode(this.label, this.subtitle);
  final String label;
  final String subtitle;

  static FeedOrderMode fromName(String? name) {
    return FeedOrderMode.values.firstWhere(
      (m) => m.name == name,
      orElse: () => FeedOrderMode.sequential,
    );
  }
}

/// How the Home Screen widget chooses which shlok to display.
enum WidgetSyncMode {
  followCurrent(
    'Follow Current Shlok',
    'Updates automatically to whichever shlok you are reading',
  ),
  dailyShlok(
    'Daily Shlok',
    'Shows one dedicated shlok each day automatically',
  ),
  pinnedShlok(
    'Pinned Shlok',
    'Keeps your manually pinned shlok on the Home Screen',
  );

  const WidgetSyncMode(this.label, this.description);
  final String label;
  final String description;

  static WidgetSyncMode fromName(String? name) {
    return WidgetSyncMode.values.firstWhere(
      (m) => m.name == name,
      orElse: () => WidgetSyncMode.followCurrent,
    );
  }
}

/// Atmospheric visual themes for the vertical shlok feed.
enum GitaThemePreset {
  midnightSaffron('midnight_saffron', 'Midnight Saffron'),
  sacredParchment('sacred_parchment', 'Sacred Parchment'),
  kurukshetraDusk('kurukshetra_dusk', 'Kurukshetra Dusk'),
  vrindavanDawn('vrindavan_dawn', 'Vrindavan Dawn'),
  pureObsidian('pure_obsidian', 'Pure Obsidian');

  const GitaThemePreset(this.id, this.label);
  final String id;
  final String label;

  static GitaThemePreset fromId(String? id) {
    return GitaThemePreset.values.firstWhere(
      (t) => t.id == id,
      orElse: () => GitaThemePreset.midnightSaffron,
    );
  }
}

/// Optional one-tap reflection tags for organizing bookmarked shloks without folders.
enum BookmarkTag {
  peace('peace', 'Peace', 'शांति'),
  strength('strength', 'Strength', 'शक्ति'),
  clarity('clarity', 'Clarity', 'स्पष्टता'),
  devotion('devotion', 'Devotion', 'भक्ति'),
  daily('daily', 'Daily', 'दैनिक');

  const BookmarkTag(this.id, this.label, this.hindiLabel);
  final String id;
  final String label;
  final String hindiLabel;

  String displayLabel(GitaLanguage lang) {
    return switch ((this, lang)) {
      (_, GitaLanguage.hindi || GitaLanguage.marathi || GitaLanguage.sanskrit) =>
        hindiLabel,
      (BookmarkTag.peace, GitaLanguage.gujarati) => 'શાંતિ',
      (BookmarkTag.strength, GitaLanguage.gujarati) => 'શક્તિ',
      (BookmarkTag.clarity, GitaLanguage.gujarati) => 'સ્પષ્ટતા',
      (BookmarkTag.devotion, GitaLanguage.gujarati) => 'ભક્તિ',
      (BookmarkTag.daily, GitaLanguage.gujarati) => 'દૈનિક',
      (BookmarkTag.peace, GitaLanguage.tamil) => 'அமைதி',
      (BookmarkTag.strength, GitaLanguage.tamil) => 'வலிமை',
      (BookmarkTag.clarity, GitaLanguage.tamil) => 'தெளிவு',
      (BookmarkTag.devotion, GitaLanguage.tamil) => 'பக்தி',
      (BookmarkTag.daily, GitaLanguage.tamil) => 'தினசரி',
      (BookmarkTag.peace, GitaLanguage.telugu) => 'శాంతి',
      (BookmarkTag.strength, GitaLanguage.telugu) => 'బలం',
      (BookmarkTag.clarity, GitaLanguage.telugu) => 'స్పష్టత',
      (BookmarkTag.devotion, GitaLanguage.telugu) => 'భక్తి',
      (BookmarkTag.daily, GitaLanguage.telugu) => 'రోజువారీ',
      (BookmarkTag.peace, GitaLanguage.kannada) => 'ಶಾಂತಿ',
      (BookmarkTag.strength, GitaLanguage.kannada) => 'ಶಕ್ತಿ',
      (BookmarkTag.clarity, GitaLanguage.kannada) => 'ಸ್ಪಷ್ಟತೆ',
      (BookmarkTag.devotion, GitaLanguage.kannada) => 'ಭಕ್ತಿ',
      (BookmarkTag.daily, GitaLanguage.kannada) => 'ದೈನಂದಿನ',
      (BookmarkTag.peace, GitaLanguage.bengali) => 'শান্তি',
      (BookmarkTag.strength, GitaLanguage.bengali) => 'শক্তি',
      (BookmarkTag.clarity, GitaLanguage.bengali) => 'স্বচ্ছতা',
      (BookmarkTag.devotion, GitaLanguage.bengali) => 'ভক্তি',
      (BookmarkTag.daily, GitaLanguage.bengali) => 'দৈনিক',
      (_, GitaLanguage.english) => label,
    };
  }

  static BookmarkTag? fromId(String? id) {
    if (id == null) return null;
    for (final t in BookmarkTag.values) {
      if (t.id == id) return t;
    }
    return null;
  }
}

/// Video configuration for a shlok or chapter loaded from `assets/data/videos.json`.
class ShlokVideoEntry {
  const ShlokVideoEntry({
    required this.type,
    required this.source,
    required this.title,
    this.isAmbientFallback = false,
  });

  /// 'asset' (local bundled mp4) or 'network' (https mp4/hls stream).
  final String type;
  final String source;
  final String title;
  final bool isAmbientFallback;

  bool get isNetwork => type == 'network';

  factory ShlokVideoEntry.fromJson(Map<String, dynamic> json) {
    return ShlokVideoEntry(
      type: (json['type'] ?? 'asset').toString(),
      source: (json['source'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      isAmbientFallback: json['is_ambient_fallback'] == true,
    );
  }
}

class GitaChapter {
  const GitaChapter({
    required this.chapter,
    required this.versesCount,
    required this.sanskritName,
    required this.transliteration,
    required this.titleEn,
    required this.titleHi,
    required this.summaryEn,
    required this.summaryHi,
  });

  final int chapter;
  final int versesCount;
  final String sanskritName;
  final String transliteration;
  final String titleEn;
  final String titleHi;
  final String summaryEn;
  final String summaryHi;

  factory GitaChapter.fromJson(Map<String, dynamic> json) {
    return GitaChapter(
      chapter: (json['chapter'] as num).toInt(),
      versesCount: (json['verses_count'] as num).toInt(),
      sanskritName: (json['sanskrit_name'] ?? '').toString(),
      transliteration: (json['transliteration'] ?? '').toString(),
      titleEn: (json['title_en'] ?? '').toString(),
      titleHi: (json['title_hi'] ?? '').toString(),
      summaryEn: (json['summary_en'] ?? '').toString(),
      summaryHi: (json['summary_hi'] ?? '').toString(),
    );
  }
}

class GitaShlok {
  const GitaShlok({
    required this.id,
    required this.chapter,
    required this.verse,
    required this.speaker,
    required this.sanskrit,
    required this.transliteration,
    required this.en,
    required this.hi,
    required this.enCommentary,
    required this.hiCommentary,
  });

  final String id;
  final int chapter;
  final int verse;
  final String speaker; // krishna | arjuna | sanjaya | dhritarashtra
  final String sanskrit;
  final String transliteration;
  final String en;
  final String hi;
  final String enCommentary;
  final String hiCommentary;

  factory GitaShlok.fromJson(Map<String, dynamic> json) {
    final rawTrans = (json['transliteration'] ?? '').toString();
    final cleanTrans = rawTrans
        .replaceAllMapped(
          RegExp(r'([eoEO])\.a'),
          (m) => "${m[1]}'",
        )
        .replaceAll(' .', ' |')
        .trim();

    return GitaShlok(
      id: (json['id'] ?? '').toString(),
      chapter: (json['chapter'] as num).toInt(),
      verse: (json['verse'] as num).toInt(),
      speaker: (json['speaker'] ?? 'krishna').toString(),
      sanskrit: (json['sanskrit'] ?? '').toString(),
      transliteration: cleanTrans,
      en: (json['en'] ?? '').toString(),
      hi: (json['hi'] ?? '').toString(),
      enCommentary: (json['en_commentary'] ?? '').toString(),
      hiCommentary: (json['hi_commentary'] ?? '').toString(),
    );
  }

  /// Localized speaker label for subtle display above each shlok.
  String speakerLabel(GitaLanguage lang) {
    switch (speaker) {
      case 'arjuna':
        return switch (lang) {
          GitaLanguage.hindi || GitaLanguage.sanskrit || GitaLanguage.marathi =>
            'अर्जुन उवाच',
          GitaLanguage.gujarati => 'અર્જુન ઉવાચ',
          GitaLanguage.tamil => 'அர்ஜுனன்',
          GitaLanguage.telugu => 'అర్జునుడు',
          GitaLanguage.kannada => 'ಅರ್ಜುನ',
          GitaLanguage.bengali => 'অর্জুন',
          GitaLanguage.english => 'Arjuna',
        };
      case 'sanjaya':
        return switch (lang) {
          GitaLanguage.hindi || GitaLanguage.sanskrit || GitaLanguage.marathi =>
            'सञ्जय उवाच',
          GitaLanguage.gujarati => 'સંજય ઉવાચ',
          GitaLanguage.tamil => 'சஞ்சயன்',
          GitaLanguage.telugu => 'సంజయుడు',
          GitaLanguage.kannada => 'ಸಂಜಯ',
          GitaLanguage.bengali => 'সঞ্জয়',
          GitaLanguage.english => 'Sanjaya',
        };
      case 'dhritarashtra':
        return switch (lang) {
          GitaLanguage.hindi || GitaLanguage.sanskrit || GitaLanguage.marathi =>
            'धृतराष्ट्र उवाच',
          GitaLanguage.gujarati => 'ધૃતરાષ્ટ્ર ઉવાચ',
          GitaLanguage.tamil => 'திருதராஷ்டிரன்',
          GitaLanguage.telugu => 'ధృతరాష్ట్రుడు',
          GitaLanguage.kannada => 'ಧೃತರಾಷ್ಟ್ರ',
          GitaLanguage.bengali => 'ধৃতরাষ্ট্র',
          GitaLanguage.english => 'Dhritarashtra',
        };
      default:
        return switch (lang) {
          GitaLanguage.hindi || GitaLanguage.sanskrit || GitaLanguage.marathi =>
            'श्रीभगवानुवाच',
          GitaLanguage.gujarati => 'શ્રીભગવાન ઉવાચ',
          GitaLanguage.tamil => 'ஸ்ரீ பகவான்',
          GitaLanguage.telugu => 'శ్రీ భగవాన్',
          GitaLanguage.kannada => 'ಶ್ರೀ ಭಗವಾನ್',
          GitaLanguage.bengali => 'শ্রীভগবান',
          GitaLanguage.english => 'Lord Krishna',
        };
    }
  }
}
