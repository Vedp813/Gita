import '../models/gita_models.dart';

/// Converts Sanskrit Devanagari / IAST into the reader's selected language script:
/// - Hindi, Marathi, Sanskrit -> empty string (hidden, since original verse is already Devanagari)
/// - Gujarati, Bengali, Telugu, Kannada, Tamil -> native Brahmic phonetic script
/// - Spanish -> natural Spanish phonetic spelling (e.g. c -> ch, ś/ṣ -> sh, ṛ -> ri)
/// - English -> approachable reader phonetics without confusing academic diacritics
class SanskritPhonetics {
  SanskritPhonetics._();

  static String forLanguage({
    required String sanskritDevanagari,
    required String iast,
    required GitaLanguage language,
  }) {
    switch (language) {
      case GitaLanguage.hindi:
      case GitaLanguage.marathi:
      case GitaLanguage.sanskrit:
        return '';
      case GitaLanguage.gujarati:
        return _devanagariToBlockOffset(sanskritDevanagari, 0x0180);
      case GitaLanguage.bengali:
        return _devanagariToBengali(sanskritDevanagari);
      case GitaLanguage.telugu:
        return _devanagariToDravidian(sanskritDevanagari, 0x0300);
      case GitaLanguage.kannada:
        return _devanagariToDravidian(sanskritDevanagari, 0x0380);
      case GitaLanguage.tamil:
        return _devanagariToTamil(sanskritDevanagari);
      case GitaLanguage.spanish:
        return _iastToSpanishPhonetics(iast);
      case GitaLanguage.english:
        return _iastToEnglishPhonetics(iast);
    }
  }

  /// Strips optional leading speaker line ("श्रीभगवानुवाच |", "अर्जुन उवाच |")
  /// only if desired, or converts every line cleanly.
  static String _cleanDandas(String input, {bool usePipes = false}) {
    if (!usePipes) return input;
    return input.replaceAll('॥', '||').replaceAll('।', '|');
  }

  /// Direct ISCII/Unicode block-aligned conversion (Devanagari U+0900 -> Gujarati U+0A80).
  static String _devanagariToBlockOffset(String src, int offset) {
    final buf = StringBuffer();
    for (final rune in src.runes) {
      if (rune == 0x0964 || rune == 0x0965) {
        // Keep danda / double-danda punctuation universal across Indic scripts
        buf.writeCharCode(rune);
      } else if (rune >= 0x0901 && rune <= 0x097F) {
        final mapped = _remapSharedDevanagariCodePoint(rune, offset);
        buf.writeCharCode(mapped);
      } else {
        buf.writeCharCode(rune);
      }
    }
    return buf.toString().trim();
  }

  static int _remapSharedDevanagariCodePoint(int rune, int offset) {
    // Handle short e/o fallback if present in Devanagari input
    if (rune == 0x090E) return 0x090F + offset;
    if (rune == 0x0912) return 0x0913 + offset;
    if (rune == 0x0946) return 0x0947 + offset;
    if (rune == 0x094A) return 0x094B + offset;
    return rune + offset;
  }

  /// Devanagari (U+0900) -> Bengali (U+0980), mapping `व` (va/ba) -> `ব` (U+09AC).
  static String _devanagariToBengali(String src) {
    final buf = StringBuffer();
    for (final rune in src.runes) {
      if (rune == 0x0964 || rune == 0x0965) {
        buf.writeCharCode(rune);
      } else if (rune == 0x0935) {
        // Devanagari व -> Bengali ব
        buf.writeCharCode(0x09AC);
      } else if (rune == 0x0950) {
        // Devanagari ॐ -> Bengali ওঁ
        buf.write('ওঁ');
      } else if (rune >= 0x0901 && rune <= 0x096F) {
        buf.writeCharCode(_remapSharedDevanagariCodePoint(rune, 0x0080));
      } else {
        buf.writeCharCode(rune);
      }
    }
    return buf.toString().trim();
  }

  /// Devanagari (U+0900) -> Telugu (offset +0x0300) or Kannada (offset +0x0380).
  /// Note: Sanskrit `e` (ए/े) and `o` (ओ/ो) are always long (`ē`/`ō`), which match
  /// U+0C0F/U+0C47 (Telugu) and U+0C8F/U+0CC7 (Kannada) at the exact +0x0300/+0x0380 offsets.
  static String _devanagariToDravidian(String src, int offset) {
    final buf = StringBuffer();
    for (final rune in src.runes) {
      if (rune == 0x0964 || rune == 0x0965) {
        buf.write(rune == 0x0965 ? '||' : '|');
      } else if (rune == 0x0901) {
        // Candrabindu -> Anusvara in Telugu/Kannada
        buf.writeCharCode(0x0902 + offset);
      } else if (rune == 0x093C) {
        // Skip Devanagari nukta
      } else if (rune == 0x0950) {
        // Om
        buf.write(offset == 0x0300 ? 'ఓం' : 'ಓಂ');
      } else if (rune >= 0x0902 && rune <= 0x096F) {
        buf.writeCharCode(rune + offset);
      } else {
        buf.writeCharCode(rune);
      }
    }
    return _cleanDandas(buf.toString().trim(), usePipes: true);
  }

  /// Devanagari -> Tamil phonetic script (mapping aspirated/voiced stops cleanly to Tamil letters + Grantha ज/ष/स/ह).
  static String _devanagariToTamil(String src) {
    const map = <int, String>{
      0x0950: 'ஓம்',
      0x0901: 'ம்',
      0x0902: 'ம்',
      0x0903: ':',
      // Independent vowels
      0x0905: 'அ',
      0x0906: 'ஆ',
      0x0907: 'இ',
      0x0908: 'ஈ',
      0x0909: 'உ',
      0x090A: 'ஊ',
      0x090B: 'ரு',
      0x0960: 'ரூ',
      0x090F: 'ஏ',
      0x0910: 'ஐ',
      0x0913: 'ஓ',
      0x0914: 'ஔ',
      // Consonants
      0x0915: 'க',
      0x0916: 'க',
      0x0917: 'க',
      0x0918: 'க',
      0x0919: 'ங',
      0x091A: 'ச',
      0x091B: 'ச',
      0x091C: 'ஜ',
      0x091D: 'ஜ',
      0x091E: 'ஞ',
      0x091F: 'ட',
      0x0920: 'ட',
      0x0921: 'ட',
      0x0922: 'ட',
      0x0923: 'ண',
      0x0924: 'த',
      0x0925: 'த',
      0x0926: 'த',
      0x0927: 'த',
      0x0928: 'ந',
      0x0929: 'ன',
      0x092A: 'ப',
      0x092B: 'ப',
      0x092C: 'ப',
      0x092D: 'ப',
      0x092E: 'ம',
      0x092F: 'ய',
      0x0930: 'ர',
      0x0932: 'ல',
      0x0933: 'ள',
      0x0935: 'வ',
      0x0936: 'ஶ',
      0x0937: 'ஷ',
      0x0938: 'ஸ',
      0x0939: 'ஹ',
      // Matras & Virama
      0x093D: '', // avagraha
      0x093E: 'ா',
      0x093F: 'ி',
      0x0940: 'ீ',
      0x0941: 'ு',
      0x0942: 'ூ',
      0x0943: '்ரு',
      0x0944: '்ரூ',
      0x0947: 'ே',
      0x0948: 'ை',
      0x094B: 'ோ',
      0x094C: 'ௌ',
      0x094D: '்',
      // Digits
      0x0966: '0',
      0x0967: '1',
      0x0968: '2',
      0x0969: '3',
      0x096A: '4',
      0x096B: '5',
      0x096C: '6',
      0x096D: '7',
      0x096E: '8',
      0x096F: '9',
      0x0964: '|',
      0x0965: '||',
    };

    final buf = StringBuffer();
    for (final rune in src.runes) {
      final hit = map[rune];
      if (hit != null) {
        buf.write(hit);
      } else if (rune == 0x093C) {
        // skip nukta
      } else {
        buf.writeCharCode(rune);
      }
    }
    return buf.toString().trim();
  }

  /// Reader-friendly English phonetic rendering (no academic under-dots; `c` -> `ch`, `ś/ṣ` -> `sh`).
  static String _iastToEnglishPhonetics(String iast) {
    if (iast.isEmpty) return '';
    var s = iast;
    // Protect existing 'ch' before mapping Sanskrit 'c' -> 'ch'
    s = s
        .replaceAll('ch', 'CH_TMP')
        .replaceAll('Ch', 'CH_CAP')
        .replaceAll('c', 'ch')
        .replaceAll('C', 'Ch')
        .replaceAll('CH_TMP', 'chh')
        .replaceAll('CH_CAP', 'Chh');
    const replacements = <String, String>{
      'ā': 'aa',
      'Ā': 'Aa',
      'ī': 'ee',
      'Ī': 'Ee',
      'ū': 'oo',
      'Ū': 'Oo',
      'ṛ': 'ri',
      'Ṛ': 'Ri',
      'ṝ': 'ree',
      'ḷ': 'li',
      'ś': 'sh',
      'Ś': 'Sh',
      'ṣ': 'sh',
      'Ṣ': 'Sh',
      'ñ': 'ny',
      'Ñ': 'Ny',
      'ṅ': 'n',
      'ṇ': 'n',
      'ṭ': 't',
      'ḍ': 'd',
      'ṁ': 'm',
      'ṃ': 'm',
      'ḥ': 'h',
    };
    replacements.forEach((k, v) => s = s.replaceAll(k, v));
    return s.trim();
  }

  /// Natural Hispanic Sanskrit phonetic rendering (`c` -> `ch`, `ś/ṣ` -> `sh`, `ṛ` -> `ri`, `ñ` preserved,
  /// preserving standard aspirated `bh/dh/ph/th/kh/gh` as in *Bhagavad*, *Dharma*, *phaleshu*).
  static String _iastToSpanishPhonetics(String iast) {
    if (iast.isEmpty) return '';
    var s = iast;
    s = s
        .replaceAll('ch', 'CH_TMP')
        .replaceAll('Ch', 'CH_CAP')
        .replaceAll('c', 'ch')
        .replaceAll('C', 'Ch')
        .replaceAll('CH_TMP', 'ch')
        .replaceAll('CH_CAP', 'Ch');
    const replacements = <String, String>{
      'ā': 'a',
      'Ā': 'A',
      'ī': 'i',
      'Ī': 'I',
      'ū': 'u',
      'Ū': 'U',
      'ṛ': 'ri',
      'Ṛ': 'Ri',
      'ṝ': 'ri',
      'ḷ': 'li',
      'ś': 'sh',
      'Ś': 'Sh',
      'ṣ': 'sh',
      'Ṣ': 'Sh',
      'ṅ': 'n',
      'ṇ': 'n',
      'ṭ': 't',
      'ḍ': 'd',
      'ṁ': 'm',
      'ṃ': 'm',
      'ḥ': 'h',
    };
    replacements.forEach((k, v) => s = s.replaceAll(k, v));
    return s.trim();
  }
}
