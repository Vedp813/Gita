import '../models/gita_models.dart';

/// Concise, plain-language UI copy localized across all 9 offline languages
/// so both 60+ readers and younger users see familiar, native labels everywhere.
class GitaStrings {
  const GitaStrings({
    this.lang = GitaLanguage.english,
    required this.navShlok,
    required this.navChapters,
    required this.navSaved,
    required this.navSettings,
    required this.sanctuaryTitle,
    required this.settingsTitle,
    required this.actionSave,
    required this.actionSaved,
    required this.actionTag,
    required this.actionReadDeeply,
    required this.actionWatch,
    required this.actionShare,
    required this.swipeHint,
    required this.nextShlok,
    required this.prevShlok,
    required this.tabMeaning,
    required this.tabSanskrit,
    required this.tabCompare,
    required this.deeperInsight,
    required this.chapterContext,
    required this.dailyStreak,
    required this.daysStreakSuffix,
    required this.bestStreak,
    required this.totalDays,
    required this.readToday,
    required this.savedShloksTitle,
    required this.todaysShlok,
    required this.allTags,
    required this.shloksCountSuffix,
    required this.exploredPrefix,
    required this.exploredMiddle,
    required this.exploredSuffix,
    required this.searchHint,
    required this.noSavedShloks,
    required this.noSavedShloksHint,
    required this.widgetInviteTitle,
    required this.widgetInviteSubtitle,
    required this.widgetInviteAction,
    required this.onboardingContinue,
    required this.onboardingBegin,
    required this.onboardingRhythmTitle,
    required this.onboardingRhythmSubtitle,
    required this.onboardingDiscoveryTitle,
    required this.onboardingDiscoveryDesc,
    required this.onboardingSequentialTitle,
    required this.onboardingSequentialDesc,
    required this.shareCardTitle,
    required this.shareAsImage,
    required this.shareAsText,
    required this.copyText,
    required this.videoComingSoon,
  });

  final GitaLanguage lang;
  final String navShlok;
  final String navChapters;
  final String navSaved;
  final String navSettings;
  final String sanctuaryTitle;
  final String settingsTitle;
  final String actionSave;
  final String actionSaved;
  final String actionTag;
  final String actionReadDeeply;
  final String actionWatch;
  final String actionShare;
  final String swipeHint;
  final String nextShlok;
  final String prevShlok;
  final String tabMeaning;
  final String tabSanskrit;
  final String tabCompare;
  final String deeperInsight;
  final String chapterContext;
  final String dailyStreak;
  final String daysStreakSuffix;
  final String bestStreak;
  final String totalDays;
  final String readToday;
  final String savedShloksTitle;
  final String todaysShlok;
  final String allTags;
  final String shloksCountSuffix;
  final String exploredPrefix;
  final String exploredMiddle;
  final String exploredSuffix;
  final String searchHint;
  final String noSavedShloks;
  final String noSavedShloksHint;
  final String widgetInviteTitle;
  final String widgetInviteSubtitle;
  final String widgetInviteAction;
  final String onboardingContinue;
  final String onboardingBegin;
  final String onboardingRhythmTitle;
  final String onboardingRhythmSubtitle;
  final String onboardingDiscoveryTitle;
  final String onboardingDiscoveryDesc;
  final String onboardingSequentialTitle;
  final String onboardingSequentialDesc;
  final String shareCardTitle;
  final String shareAsImage;
  final String shareAsText;
  final String copyText;
  final String videoComingSoon;

  String shloksExplored(int read, int total) =>
      '$exploredPrefix$read$exploredMiddle$total$exploredSuffix';

  String get streakQuote => switch (lang) {
        GitaLanguage.hindi => 'प्रतिदिन एक श्लोक से मन में शांति बढ़ती है।',
        GitaLanguage.spanish => 'La calma crece un shlok cada día.',
        GitaLanguage.gujarati => 'દરરોજ એક શ્લોકથી મનમાં શાંતિ વધે છે.',
        GitaLanguage.marathi => 'दररोज एका श्लोकाने मनात शांतता वाढते.',
        GitaLanguage.tamil => 'தினமும் ஒரு ஸ்லோகம் மன அமைதியை வளர்க்கும்.',
        GitaLanguage.telugu => 'రోజుకు ఒక శ్లోకంతో మనశ్శాంతి పెరుగుతుంది.',
        GitaLanguage.kannada => 'ದಿನಕ್ಕೊಂದು ಶ್ಲೋಕದಿಂದ ಮನಸ್ಸಿನ ಶಾಂತಿ ಹೆಚ್ಚುತ್ತದೆ.',
        GitaLanguage.bengali => 'প্রতিদিন একটি শ্লোকে মনের প্রশান্তি বাড়ে।',
        GitaLanguage.sanskrit => 'प्रतिदिनम् एकश्लोकेन मनःशान्तिः वर्धते।',
        GitaLanguage.english => 'Stillness grows one shlok a day.',
      };

  String get pronunciationHeading => switch (lang) {
        GitaLanguage.hindi => 'उच्चारण',
        GitaLanguage.spanish => 'PRONUNCIACIÓN',
        GitaLanguage.gujarati => 'ઉચ્ચારણ',
        GitaLanguage.marathi => 'उच्चार',
        GitaLanguage.tamil => 'உச்சரிப்பு',
        GitaLanguage.telugu => 'ఉచ్చారణ',
        GitaLanguage.kannada => 'ಉಚ್ಚಾರಣೆ',
        GitaLanguage.bengali => 'উচ্চারণ',
        GitaLanguage.sanskrit => 'उच्चारणम्',
        GitaLanguage.english => 'PRONUNCIATION',
      };

  String get actionChange => switch (lang) {
        GitaLanguage.hindi => 'बदलें',
        GitaLanguage.spanish => 'Cambiar',
        GitaLanguage.gujarati => 'બદલો',
        GitaLanguage.marathi => 'बदला',
        GitaLanguage.tamil => 'மாற்று',
        GitaLanguage.telugu => 'మార్చండి',
        GitaLanguage.kannada => 'ಬದಲಿಸಿ',
        GitaLanguage.bengali => 'পরিবর্তন',
        GitaLanguage.sanskrit => 'परिवर्तयतु',
        GitaLanguage.english => 'Change',
      };

  String get clearSearch => switch (lang) {
        GitaLanguage.hindi => 'खोज साफ़ करें',
        GitaLanguage.spanish => 'Limpiar búsqueda',
        GitaLanguage.gujarati => 'શોધ સાફ કરો',
        GitaLanguage.marathi => 'शोध साफ करा',
        GitaLanguage.tamil => 'தேடலை அழி',
        GitaLanguage.telugu => 'శోధనను క్లియర్ చేయండి',
        GitaLanguage.kannada => 'ಹುಡುಕಾಟ ಅಳಿಸಿ',
        GitaLanguage.bengali => 'অনুসন্ধান মুছুন',
        GitaLanguage.sanskrit => 'अन्वेषणं शोधयतु',
        GitaLanguage.english => 'Clear Search',
      };

  String noSearchResults(String q) => switch (lang) {
        GitaLanguage.hindi => '"$q" के लिए कोई श्लोक नहीं मिला',
        GitaLanguage.spanish => 'No se encontraron shloks para "$q"',
        GitaLanguage.gujarati => '"$q" માટે કોઈ શ્લોક મળ્યો નથી',
        GitaLanguage.marathi => '"$q" साठी कोणताही श्लोक सापडला नाही',
        GitaLanguage.tamil => '"$q" க்கான ஸ்லோகம் எதுவும் கிடைக்கவில்லை',
        GitaLanguage.telugu => '"$q" కోసం శ్లోకాలు ఏవీ కనుగొనబడలేదు',
        GitaLanguage.kannada => '"$q" ಗಾಗಿ ಯಾವುದೇ ಶ್ಲೋಕ ಕಂಡುಬಂದಿಲ್ಲ',
        GitaLanguage.bengali => '"$q"-এর জন্য কোনো শ্লোক পাওয়া যায়নি',
        GitaLanguage.sanskrit => '"$q" कृते कोऽपि श्लोकः न लब्धः',
        GitaLanguage.english => 'No matching shloks found for "$q"',
      };

  String get readingAndAppearance => switch (lang) {
        GitaLanguage.hindi => 'पठन और रूप-रंग',
        GitaLanguage.spanish => 'LECTURA Y APARIENCIA',
        GitaLanguage.gujarati => 'વાંચન અને દેખાવ',
        GitaLanguage.marathi => 'वाचन आणि स्वरूप',
        GitaLanguage.tamil => 'வாசிப்பு & தோற்றம்',
        GitaLanguage.telugu => 'పఠనం & రూపం',
        GitaLanguage.kannada => 'ಓದು ಮತ್ತು ನೋಟ',
        GitaLanguage.bengali => 'পাঠ ও রূপ',
        GitaLanguage.sanskrit => 'पठनं स्वरूपं च',
        GitaLanguage.english => 'READING & APPEARANCE',
      };

  String get primaryLanguageTitle => switch (lang) {
        GitaLanguage.hindi => 'मुख्य श्लोक भाषा',
        GitaLanguage.spanish => 'Idioma del Shlok',
        GitaLanguage.gujarati => 'મુખ્ય શ્લોક ભાષા',
        GitaLanguage.marathi => 'मुख्य श्लोक भाषा',
        GitaLanguage.tamil => 'முதன்மை ஸ்லோக மொழி',
        GitaLanguage.telugu => 'ప్రధాన శ్లోక భాష',
        GitaLanguage.kannada => 'ಮುಖ್ಯ ಶ್ಲೋಕ ಭಾಷೆ',
        GitaLanguage.bengali => 'প্রধান শ্লোকের ভাষা',
        GitaLanguage.sanskrit => 'मुख्यश्लोकभाषा',
        GitaLanguage.english => 'Primary Shlok Language',
      };

  String get comparisonLanguageTitle => switch (lang) {
        GitaLanguage.hindi => 'तुलना की भाषा',
        GitaLanguage.spanish => 'Idioma de comparación',
        GitaLanguage.gujarati => 'તુલનાની ભાષા',
        GitaLanguage.marathi => 'तुलना भाषा',
        GitaLanguage.tamil => 'ஒப்பீட்டு மொழி',
        GitaLanguage.telugu => 'పోలిక భాష',
        GitaLanguage.kannada => 'ಹೋಲಿಕೆ ಭಾಷೆ',
        GitaLanguage.bengali => 'তুলনার ভাষা',
        GitaLanguage.sanskrit => 'तुलनाभाषा',
        GitaLanguage.english => 'Comparison Language',
      };

  String get themeTextVideoTitle => switch (lang) {
        GitaLanguage.hindi => 'थीम, अक्षर आकार और वीडियो',
        GitaLanguage.spanish => 'Tema, Tamaño de Texto y Video',
        GitaLanguage.gujarati => 'થીમ, અક્ષર કદ અને વિડિયો',
        GitaLanguage.marathi => 'थीम, अक्षर आकार आणि व्हिडिओ',
        GitaLanguage.tamil => 'தீம், எழுத்து அளவு & வீடியோ',
        GitaLanguage.telugu => 'థీమ్, అక్షర పరిమాణం & వీడియో',
        GitaLanguage.kannada => 'ಥೀಮ್, ಅಕ್ಷರ ಗಾತ್ರ ಮತ್ತು ವೀಡಿಯೊ',
        GitaLanguage.bengali => 'থিম, লেখার আকার ও ভিডিও',
        GitaLanguage.sanskrit => 'वर्णः, अक्षरप्रमाणं दृश्यं च',
        GitaLanguage.english => 'Theme, Text Size & Video',
      };

  String get homeScreenWidgetHeading => switch (lang) {
        GitaLanguage.hindi => 'होम स्क्रीन विजेट',
        GitaLanguage.spanish => 'WIDGET DE PANTALLA DE INICIO',
        GitaLanguage.gujarati => 'હોમ સ્ક્રીન વિજેટ',
        GitaLanguage.marathi => 'होम स्क्रीन विजेट',
        GitaLanguage.tamil => 'முகப்புத் திரை விட்ஜெட்',
        GitaLanguage.telugu => 'హోమ్ స్క్రీన్ విడ్జెట్',
        GitaLanguage.kannada => 'ಹೋಮ್ ಸ್ಕ್ರೀನ್ ವಿಜೆಟ್',
        GitaLanguage.bengali => 'হোম স্ক্রিন উইজেট',
        GitaLanguage.sanskrit => 'मुख्यपटलविजेट्',
        GitaLanguage.english => 'HOME SCREEN WIDGET',
      };

  String get howToAddWidget => switch (lang) {
        GitaLanguage.hindi => 'होम विजेट जोड़ें',
        GitaLanguage.spanish => 'Añadir Widget de Inicio',
        GitaLanguage.gujarati => 'હોમ વિજેટ ઉમેરો',
        GitaLanguage.marathi => 'होम विजेट जोडा',
        GitaLanguage.tamil => 'முகப்பு விட்ஜெட்டைச் சேர்',
        GitaLanguage.telugu => 'హోమ్ విడ్జెట్ జోడించండి',
        GitaLanguage.kannada => 'ಹೋಮ್ ವಿಜೆಟ್ ಸೇರಿಸಿ',
        GitaLanguage.bengali => 'হোম উইজেট যোগ করুন',
        GitaLanguage.sanskrit => 'मुख्यपटलविजेट् योजयतु',
        GitaLanguage.english => 'Add Home Widget',
      };

  String get widgetTapNextHint => switch (lang) {
        GitaLanguage.hindi => 'अगले के लिए → दबाएँ',
        GitaLanguage.spanish => 'Toca → para el siguiente',
        GitaLanguage.gujarati => 'આગળ માટે → દબાવો',
        GitaLanguage.marathi => 'पुढीलसाठी → दाबा',
        GitaLanguage.tamil => 'அடுத்ததற்கு → தட்டவும்',
        GitaLanguage.telugu => 'తదుపరి కోసం → నొక్కండి',
        GitaLanguage.kannada => 'ಮುಂದಿನದಕ್ಕೆ → ಒತ್ತಿರಿ',
        GitaLanguage.bengali => 'পরবর্তীর জন্য → ট্যাপ করুন',
        GitaLanguage.sanskrit => 'अग्रिमाय → स्पृशतु',
        GitaLanguage.english => 'Tap → for next',
      };

  String get readingExperienceTitle => switch (lang) {
        GitaLanguage.hindi => 'पठन अनुभव',
        GitaLanguage.spanish => 'Experiencia de Lectura',
        GitaLanguage.gujarati => 'વાંચન અનુભવ',
        GitaLanguage.marathi => 'वाचन अनुभव',
        GitaLanguage.tamil => 'வாசிப்பு அனுபவம்',
        GitaLanguage.telugu => 'పఠన అనుభవం',
        GitaLanguage.kannada => 'ಓದುವ ಅನುಭವ',
        GitaLanguage.bengali => 'পাঠের অভিজ্ঞতা',
        GitaLanguage.sanskrit => 'पठनानुभवः',
        GitaLanguage.english => 'Reading Experience',
      };

  String get atmosphereHeading => switch (lang) {
        GitaLanguage.hindi => 'वातावरण (थीम)',
        GitaLanguage.spanish => 'TEMA VISUAL',
        GitaLanguage.gujarati => 'વાતાવરણ (થીમ)',
        GitaLanguage.marathi => 'वातावरण (थीम)',
        GitaLanguage.tamil => 'தீம் நிறம்',
        GitaLanguage.telugu => 'థీమ్ రంగు',
        GitaLanguage.kannada => 'ಥೀಮ್ ಬಣ್ಣ',
        GitaLanguage.bengali => 'থিমের রঙ',
        GitaLanguage.sanskrit => 'वातावरणम्',
        GitaLanguage.english => 'ATMOSPHERE',
      };

  String get scrollFlowHeading => switch (lang) {
        GitaLanguage.hindi => 'पठन क्रम',
        GitaLanguage.spanish => 'MODO DE LECTURA',
        GitaLanguage.gujarati => 'વાંચન ક્રમ',
        GitaLanguage.marathi => 'वाचन क्रम',
        GitaLanguage.tamil => 'வாசிப்பு வரிசை',
        GitaLanguage.telugu => 'పఠన క్రమం',
        GitaLanguage.kannada => 'ಓದುವ ಕ್ರಮ',
        GitaLanguage.bengali => 'পাঠের ক্রম',
        GitaLanguage.sanskrit => 'पठनक्रमः',
        GitaLanguage.english => 'SCROLL FLOW',
      };

  String get textSizeHeading => switch (lang) {
        GitaLanguage.hindi => 'अक्षर आकार',
        GitaLanguage.spanish => 'TAMAÑO DE TEXTO',
        GitaLanguage.gujarati => 'અક્ષરનું કદ',
        GitaLanguage.marathi => 'अक्षर आकार',
        GitaLanguage.tamil => 'எழுத்து அளவு',
        GitaLanguage.telugu => 'అక్షర పరిమాణం',
        GitaLanguage.kannada => 'ಅಕ್ಷರ ಗಾತ್ರ',
        GitaLanguage.bengali => 'লেখার আকার',
        GitaLanguage.sanskrit => 'अक्षरप्रमाणम्',
        GitaLanguage.english => 'TEXT SIZE',
      };

  String get toggleShowSanskrit => switch (lang) {
        GitaLanguage.hindi => 'मूल संस्कृत श्लोक दिखाएँ',
        GitaLanguage.spanish => 'Mostrar Sánscrito Original',
        GitaLanguage.gujarati => 'મૂળ સંસ્કૃત શ્લોક બતાવો',
        GitaLanguage.marathi => 'मूळ संस्कृत श्लोक दाखवा',
        GitaLanguage.tamil => 'மூல சமஸ்கிருத ஸ்லோகம் காட்டு',
        GitaLanguage.telugu => 'మూల సంస్కృత శ్లోకం చూపించు',
        GitaLanguage.kannada => 'ಮೂಲ ಸಂಸ್ಕೃತ ಶ್ಲೋಕ ತೋರಿಸಿ',
        GitaLanguage.bengali => 'মূল সংস্কৃত শ্লোক দেখান',
        GitaLanguage.sanskrit => 'मूलसंस्कृतश्लोकं दर्शयतु',
        GitaLanguage.english => 'Show Original Sanskrit (Devanagari)',
      };

  String get toggleShowTransliteration => switch (lang) {
        GitaLanguage.hindi => 'उच्चारण दिखाएँ',
        GitaLanguage.spanish => 'Mostrar Pronunciación Fonética',
        GitaLanguage.gujarati => 'ગુજરાતી લિપિમાં ઉચ્ચારણ બતાવો',
        GitaLanguage.marathi => 'उच्चार दाखवा',
        GitaLanguage.tamil => 'தமிழ் உச்சரிப்பு வரிகளைக் காட்டு',
        GitaLanguage.telugu => 'తెలుగు ఉచ్చారణ చూపించు',
        GitaLanguage.kannada => 'ಕನ್ನಡ ಉಚ್ಚಾರಣೆ ತೋರಿಸಿ',
        GitaLanguage.bengali => 'বাংলা উচ্চারণ দেখান',
        GitaLanguage.sanskrit => 'उच्चारणं दर्शयतु',
        GitaLanguage.english => 'Show Phonetic Pronunciation',
      };

  String get toggleAutoPlayVideo => switch (lang) {
        GitaLanguage.hindi => 'श्लोक वीडियो पृष्ठभूमि स्वतः चलाएँ',
        GitaLanguage.spanish => 'Reproducir Video de Fondo Automáticamente',
        GitaLanguage.gujarati => 'શ્લોક વિડિયો આપમેળે ચલાવો',
        GitaLanguage.marathi => 'श्लोक व्हिडिओ आपोआप चालवा',
        GitaLanguage.tamil => 'ஸ்லோக வீடியோ தானாக இயக்கு',
        GitaLanguage.telugu => 'శ్లోక వీడియో ఆటో-ప్లే చేయండి',
        GitaLanguage.kannada => 'ಶ್ಲೋಕ ವೀಡಿಯೊ ಸ್ವಯಂ-ಪ್ಲೇ ಮಾಡಿ',
        GitaLanguage.bengali => 'শ্লোক ভিডিও স্বয়ংক্রিয়ভাবে চালান',
        GitaLanguage.sanskrit => 'श्लोकदृश्यं स्वयमेव चालयतु',
        GitaLanguage.english => 'Auto-Play Shlok Video Backdrop',
      };

  // Language screen reactive headings (Onboarding Step 2 & LanguagePickerSheet)
  String get chooseLanguageOnboardingTitle => switch (lang) {
        GitaLanguage.hindi => 'अपनी पसंदीदा\nभाषा चुनें',
        GitaLanguage.spanish => 'Elige tu idioma\npreferido',
        GitaLanguage.gujarati => 'તમારી પસંદગીની\nભાષા પસંદ કરો',
        GitaLanguage.marathi => 'तुमची आवडती\nभाषा निवडा',
        GitaLanguage.tamil => 'உங்கள் விருப்பமான\nமொழியைத் தேர்ந்தெடுக்கவும்',
        GitaLanguage.telugu => 'మీకు ఇష్టమైన\nభాషను ఎంచుకోండి',
        GitaLanguage.kannada => 'ನಿಮ್ಮ ನೆಚ್ಚಿನ\nಭಾಷೆಯನ್ನು ಆಯ್ಕೆಮಾಡಿ',
        GitaLanguage.bengali => 'আপনার পছন্দের\nভাষা বেছে নিন',
        GitaLanguage.sanskrit => 'स्वकीयां प्रियां\nभाषां वृणुताम्',
        GitaLanguage.english => 'Choose your\npreferred language',
      };

  String get chooseLanguageSheetTitle => switch (lang) {
        GitaLanguage.hindi => 'श्लोक की भाषा चुनें',
        GitaLanguage.spanish => 'Elige el idioma del Shlok',
        GitaLanguage.gujarati => 'શ્લોકની ભાષા પસંદ કરો',
        GitaLanguage.marathi => 'श्लोकाची भाषा निवडा',
        GitaLanguage.tamil => 'ஸ்லோக மொழியைத் தேர்ந்தெடுக்கவும்',
        GitaLanguage.telugu => 'శ్లోక భాషను ఎంచుకోండి',
        GitaLanguage.kannada => 'ಶ್ಲೋಕದ ಭಾಷೆಯನ್ನು ಆಯ್ಕೆಮಾಡಿ',
        GitaLanguage.bengali => 'শ্লোকের ভাষা বেছে নিন',
        GitaLanguage.sanskrit => 'श्लोकभाषां वृणुताम्',
        GitaLanguage.english => 'Choose Shlok Language',
      };

  String get chooseLanguageSubtitle => switch (lang) {
        GitaLanguage.hindi =>
          'सभी १८ अध्याय और ७०१ श्लोक अपनी भाषा में पढ़ें। कभी भी एक टैप में बदलें।',
        GitaLanguage.spanish =>
          'Lee los 18 capítulos y 701 shloks en tu idioma. Cámbialo cuando quieras con un toque.',
        GitaLanguage.gujarati =>
          'બધા ૧૮ અધ્યાય અને ૭૦૧ શ્લોક તમારી ભાષામાં વાંચો. ગમે ત્યારે એક ટૅપથી બદલો.',
        GitaLanguage.marathi =>
          'सर्व १८ अध्याय आणि ७०१ श्लोक तुमच्या भाषेत वाचा. कधीही एका टॅपने बदला.',
        GitaLanguage.tamil =>
          '18 அத்தியாயங்கள் மற்றும் 701 ஸ்லோகங்களை உங்கள் மொழியில் படியுங்கள். எப்போது வேண்டுமானாலும் மாற்றலாம்.',
        GitaLanguage.telugu =>
          'మొత్తం 18 అధ్యాయాలు మరియు 701 శ్లోకాలను మీ భాషలో చదవండి. ఎప్పుడైనా మార్చుకోండి.',
        GitaLanguage.kannada =>
          'ಎಲ್ಲಾ 18 ಅಧ್ಯಾಯಗಳು ಮತ್ತು 701 ಶ್ಲೋಕಗಳನ್ನು ನಿಮ್ಮ ಭಾಷೆಯಲ್ಲಿ ಓದಿ. ಯಾವಾಗ ಬೇಕಾದರೂ ಬದಲಿಸಿ.',
        GitaLanguage.bengali =>
          'সব ১৮টি অধ্যায় ও ৭০১টি শ্লোক আপনার ভাষায় পড়ুন। যেকোনো সময় এক ট্যাপে বদলান।',
        GitaLanguage.sanskrit =>
          'अष्टादश अध्यायान् ७०१ श्लोकान् च पठतु। यदा कदापि एकस्पर्शेन परिवर्तयतु।',
        GitaLanguage.english =>
          'Read all 18 chapters and 701 shloks in your preferred language. Switch anytime with one tap.',
      };

  // Primary Learning CTA & Deeper Insight Story Headings
  String get storyAndInsightCta => switch (lang) {
        GitaLanguage.hindi => 'सरल अर्थ व कहानी',
        GitaLanguage.spanish => 'Historia y Sentido',
        GitaLanguage.gujarati => 'સરળ અર્થ અને વાર્તા',
        GitaLanguage.marathi => 'सोपा अर्थ व कथा',
        GitaLanguage.tamil => 'எளிய பொருள் & கதை',
        GitaLanguage.telugu => 'సరళ భావం & కథ',
        GitaLanguage.kannada => 'ಸರಳ ಅರ್ಥ & ಕಥೆ',
        GitaLanguage.bengali => 'সহজ অর্থ ও গল্প',
        GitaLanguage.sanskrit => 'सरलार्थः कथा च',
        GitaLanguage.english => 'Story & Insight',
      };

  String get inSimpleWordsHeading => switch (lang) {
        GitaLanguage.hindi => 'सरल शब्दों में',
        GitaLanguage.spanish => 'EN PALABRAS SIMPLES',
        GitaLanguage.gujarati => 'સરળ શબ્દોમાં',
        GitaLanguage.marathi => 'सोप्या शब्दांत',
        GitaLanguage.tamil => 'எளிய தமிழில்',
        GitaLanguage.telugu => 'సరళమైన మాటలలో',
        GitaLanguage.kannada => 'ಸರಳ ಮಾತುಗಳಲ್ಲಿ',
        GitaLanguage.bengali => 'সহজ কথায়',
        GitaLanguage.sanskrit => 'सरलशब्दैः',
        GitaLanguage.english => 'IN SIMPLE WORDS',
      };

  String get shortStoryHeading => switch (lang) {
        GitaLanguage.hindi => 'कहानी',
        GitaLanguage.spanish => 'LA HISTORIA',
        GitaLanguage.gujarati => 'વાર્તા',
        GitaLanguage.marathi => 'कथा',
        GitaLanguage.tamil => 'கதை',
        GitaLanguage.telugu => 'కథ',
        GitaLanguage.kannada => 'ಕಥೆ',
        GitaLanguage.bengali => 'গল্প',
        GitaLanguage.sanskrit => 'कथा',
        GitaLanguage.english => 'THE STORY',
      };

  String get dailyTakeawayHeading => switch (lang) {
        GitaLanguage.hindi => 'आज की सीख',
        GitaLanguage.spanish => 'ENSEÑANZA PARA HOY',
        GitaLanguage.gujarati => 'આજની શીખ',
        GitaLanguage.marathi => 'आजची शिकवण',
        GitaLanguage.tamil => 'இன்றைய சிந்தனை',
        GitaLanguage.telugu => 'నేటి సందేశం',
        GitaLanguage.kannada => 'ಇಂದಿನ ಸಂದೇಶ',
        GitaLanguage.bengali => 'আজকের শিক্ষা',
        GitaLanguage.sanskrit => 'अद्यतनः बोधः',
        GitaLanguage.english => 'TODAY’S TAKEAWAY',
      };

  String get keyShlokLegend => switch (lang) {
        GitaLanguage.hindi => 'प्रमुख श्लोक',
        GitaLanguage.spanish => 'Shlok clave',
        GitaLanguage.gujarati => 'મુખ્ય શ્લોક',
        GitaLanguage.marathi => 'महत्त्वाचा श्लोक',
        GitaLanguage.tamil => 'முக்கிய ஸ்லோகம்',
        GitaLanguage.telugu => 'ముఖ్య శ్లోకం',
        GitaLanguage.kannada => 'ಮುಖ್ಯ ಶ್ಲೋಕ',
        GitaLanguage.bengali => 'প্রধান শ্লোক',
        GitaLanguage.sanskrit => 'प्रमुखश्लोकः',
        GitaLanguage.english => 'Key shlok',
      };

  // On-Device Daily Reminder
  String get dailyReminderHeading => switch (lang) {
        GitaLanguage.hindi => 'दैनिक स्मारक (रिमाइंडर)',
        GitaLanguage.spanish => 'RECORDATORIO DIARIO',
        GitaLanguage.gujarati => 'દૈનિક રિમાઇન્ડર',
        GitaLanguage.marathi => 'दैनिक आठवण',
        GitaLanguage.tamil => 'தினசரி நினைவூட்டல்',
        GitaLanguage.telugu => 'రోజువారీ రిమైండర్',
        GitaLanguage.kannada => 'ದೈನಂದಿನ ಜ್ಞಾಪನೆ',
        GitaLanguage.bengali => 'দৈনিক রিমাইন্ডার',
        GitaLanguage.sanskrit => 'दैनिकस्मरणम्',
        GitaLanguage.english => 'DAILY REMINDER',
      };

  String get dailyReminderTitle => switch (lang) {
        GitaLanguage.hindi => 'प्रतिदिन श्लोक अधिसूचना',
        GitaLanguage.spanish => 'Notificación diaria de Shlok',
        GitaLanguage.gujarati => 'રોજિંદા શ્લોક નોટિફિકેશન',
        GitaLanguage.marathi => 'दररोज श्लोक सूचना',
        GitaLanguage.tamil => 'தினசரி ஸ்லோக அறிவிப்பு',
        GitaLanguage.telugu => 'రోజువారీ శ్లోక నోటిఫికేషన్',
        GitaLanguage.kannada => 'ದೈನಂದಿನ ಶ್ಲೋಕ ಅಧಿಸೂಚನೆ',
        GitaLanguage.bengali => 'প্রতিদিনের শ্লোক নোটিফিকেশন',
        GitaLanguage.sanskrit => 'प्रतिदिनश्लोकसूचना',
        GitaLanguage.english => 'Daily Shlok Notification',
      };

  String get reminderTimeLabel => switch (lang) {
        GitaLanguage.hindi => 'रिमाइंडर का समय',
        GitaLanguage.spanish => 'Hora del recordatorio',
        GitaLanguage.gujarati => 'રિમાઇન્ડરનો સમય',
        GitaLanguage.marathi => 'आठवणीची वेळ',
        GitaLanguage.tamil => 'நினைவூட்டல் நேரம்',
        GitaLanguage.telugu => 'రిమైండర్ సమయం',
        GitaLanguage.kannada => 'ಜ್ಞಾಪನೆಯ ಸಮಯ',
        GitaLanguage.bengali => 'রিমাইন্ডারের সময়',
        GitaLanguage.sanskrit => 'स्मरणसमयः',
        GitaLanguage.english => 'Reminder Time',
      };

  String get reminderNotificationTitle => switch (lang) {
        GitaLanguage.hindi => 'ॐ आज का गीता श्लोक आपकी प्रतीक्षा में है',
        GitaLanguage.spanish => 'ॐ Tu shlok diario te espera',
        GitaLanguage.gujarati => 'ॐ આજનો ગીતા શ્લોક તમારી રાહ જોઈ રહ્યો છે',
        GitaLanguage.marathi => 'ॐ आजचा गीता श्लोक तुमची वाट पाहत आहे',
        GitaLanguage.tamil => 'ॐ இன்றைய கீதை ஸ்லோகம் உங்களுக்காகக் காத்திருக்கிறது',
        GitaLanguage.telugu => 'ॐ నేటి గీతా శ్లోకం మీ కోసం వేచి ఉంది',
        GitaLanguage.kannada => 'ॐ ಇಂದಿನ ಗೀತಾ ಶ್ಲೋಕ ನಿಮಗಾಗಿ ಕಾಯುತ್ತಿದೆ',
        GitaLanguage.bengali => 'ॐ আজকের গীতা শ্লোক আপনার অপেক্ষায়',
        GitaLanguage.sanskrit => 'ॐ अद्यतनः गीताश्लोकः भवन्तं प्रतीक्षते',
        GitaLanguage.english => 'ॐ Your daily Gita shlok is waiting',
      };

  String get reminderNotificationBody => switch (lang) {
        GitaLanguage.hindi => 'एक शांत मिनट निकालें, एक श्लोक पढ़ें और अपनी दैनिक साधना जारी रखें।',
        GitaLanguage.spanish => 'Toma un minuto de calma, lee un shlok con Krishna y mantén tu racha.',
        GitaLanguage.gujarati => 'એક શાંત મિનિટ કાઢો, એક શ્લોક વાંચો અને તમારો દૈનિક ક્રમ જાળવી રાખો.',
        GitaLanguage.marathi => 'एक शांत मिनिट काढा, एक श्लोक वाचा आणि तुमचे सातत्य टिकवा.',
        GitaLanguage.tamil => 'ஒரு நிமிடம் அமைதியாக ஒரு ஸ்லோகம் படித்து உங்கள் தொடர்ச்சியைக் காத்திடுங்கள்.',
        GitaLanguage.telugu => 'ఒక నిమిషం ప్రశాంతంగా ఒక శ్లోకం చదివి మీ రోజువారీ క్రమాన్ని కొనసాగించండి.',
        GitaLanguage.kannada => 'ಒಂದು ನಿಮಿಷ ಶಾಂತವಾಗಿ ಒಂದು ಶ್ಲೋಕ ಓದಿ ನಿಮ್ಮ ದೈನಂದಿನ ಅಭ್ಯಾಸ ಮುಂದುವರಿಸಿ.',
        GitaLanguage.bengali => 'এক মিনিট শান্ত হয়ে একটি শ্লোক পড়ুন এবং আপনার দৈনিক ধারা বজায় রাখুন।',
        GitaLanguage.sanskrit => 'एकं शान्तक्षणं स्वीकृत्य श्लोकं पठतु, दैनिकनियमं च रक्षतु।',
        GitaLanguage.english => 'Take one calm minute to read today’s shlok and keep your streak glowing.',
      };

  String get reminderPermissionDeniedHint => switch (lang) {
        GitaLanguage.hindi =>
          'फ़ोन की सिस्टम सेटिंग्स में अधिसूचना बंद है। दैनिक रिमाइंडर चालू करने के लिए सेटिंग्स में Gita के लिए अनुमति दें।',
        GitaLanguage.spanish =>
          'Las notificaciones están desactivadas en los ajustes del teléfono. Actívalas para Gita en Ajustes.',
        GitaLanguage.gujarati =>
          'ફોનની સિસ્ટમ સેટિંગ્સમાં નોટિફિકેશન બંધ છે. રિમાઇન્ડર ચાલુ કરવા સેટિંગ્સમાં Gita ને મંજૂરી આપો.',
        GitaLanguage.marathi =>
          'फोनच्या सिस्टम सेटिंग्जमध्ये सूचना बंद आहेत. आठवण चालू करण्यासाठी सेटिंग्जमध्ये Gita ला परवानगी द्या.',
        GitaLanguage.tamil =>
          'தொலைபேசி அமைப்புகளில் அறிவிப்புகள் முடக்கப்பட்டுள்ளன. நினைவூட்டலை இயக்க அமைப்புகளில் அனுமதிக்கவும்.',
        GitaLanguage.telugu =>
          'ఫోన్ సెట్టింగ్‌లలో నోటిఫికేషన్‌లు ఆఫ్‌లో ఉన్నాయి. రిమైండర్ కోసం సెట్టింగ్‌లలో Gita కు అనుమతి ఇవ్వండి.',
        GitaLanguage.kannada =>
          'ಫೋನ್ ಸೆಟ್ಟಿಂಗ್‌ಗಳಲ್ಲಿ ಅಧಿಸೂಚನೆಗಳನ್ನು ಆಫ್ ಮಾಡಲಾಗಿದೆ. ಜ್ಞಾಪನೆಗಾಗಿ ಸೆಟ್ಟಿಂಗ್‌ಗಳಲ್ಲಿ Gita ಗೆ ಅನುಮತಿಸಿ.',
        GitaLanguage.bengali =>
          'ফোনের সিস্টেম সেটিংসে নোটিফিকেশন বন্ধ আছে। রিমাইন্ডার চালু করতে সেটিংসে Gita-কে অনুমতি দিন।',
        GitaLanguage.sanskrit =>
          'दूरभाषव्यवस्थायां सूचनाः निष्क्रियाः सन्ति। स्मरणाय व्यवस्थायां Gita-अनुमतिं ददातु।',
        GitaLanguage.english =>
          'Notifications are turned off in your phone settings. Enable notifications for Gita in system Settings.',
      };

  String shareInsightHeader(String shlokId) => switch (lang) {
        GitaLanguage.hindi => '✨ गीता श्लोक $shlokId से आज की सीख:',
        GitaLanguage.spanish => '✨ Lo que nos enseña el Shlok $shlokId hoy:',
        GitaLanguage.gujarati => '✨ ગીતા શ્લોક $shlokId માંથી આજની શીખ:',
        GitaLanguage.marathi => '✨ गीता श्लोक $shlokId मधून आजची शिकवण:',
        GitaLanguage.tamil => '✨ கீதை ஸ்லோகம் $shlokId தரும் இன்றைய சிந்தனை:',
        GitaLanguage.telugu => '✨ గీతా శ్లోకం $shlokId నుండి నేటి సందేశం:',
        GitaLanguage.kannada => '✨ ಗೀತಾ ಶ್ಲೋಕ $shlokId ಇಂದಿನ ಸಂದೇಶ:',
        GitaLanguage.bengali => '✨ গীতা শ্লোক $shlokId থেকে আজকের শিক্ষা:',
        GitaLanguage.sanskrit => '✨ गीताश्लोकात् $shlokId अद्यतनः बोधः:',
        GitaLanguage.english => '✨ Deeper Insight · BG $shlokId',
      };

  String get shareReadStoryCta => switch (lang) {
        GitaLanguage.hindi => 'Gita ऐप पर पूरी कहानी और सरल अर्थ पढ़ें:',
        GitaLanguage.spanish => 'Lee la historia completa en la app Gita:',
        GitaLanguage.gujarati => 'Gita એપ પર આખી વાર્તા અને સરળ અર્થ વાંચો:',
        GitaLanguage.marathi => 'Gita अ‍ॅपवर पूर्ण कथा आणि सोपा अर्थ वाचा:',
        GitaLanguage.tamil => 'முழு கதையையும் Gita செயலியில் படியுங்கள்:',
        GitaLanguage.telugu => 'పూర్తి కథను Gita యాప్‌లో చదవండి:',
        GitaLanguage.kannada => 'ಸಂಪೂರ್ಣ ಕಥೆಯನ್ನು Gita ಆ್ಯಪ್‌ನಲ್ಲಿ ಓದಿ:',
        GitaLanguage.bengali => 'পুরো গল্পটি পড়ুন Gita অ্যাপে:',
        GitaLanguage.sanskrit => 'सम्पूर्णां कथां Gita-आप् मध्ये पठतु:',
        GitaLanguage.english => 'Read the full story on Gita:',
      };

  String get completionBadgeOverline => switch (lang) {
        GitaLanguage.hindi => 'सम्पूर्ण गीता · सम्मान बैज प्राप्त',
        GitaLanguage.spanish => 'SAMPURNA GITA · INSIGNIA DESBLOQUEADA',
        GitaLanguage.gujarati => 'સંપૂર્ણ ગીતા · સન્માન બેજ પ્રાપ્ત',
        GitaLanguage.marathi => 'संपूर्ण गीता · सन्मान बॅज प्राप्त',
        GitaLanguage.tamil => 'சம்பூர்ண கீதை · சாதனைப் பதக்கம்',
        GitaLanguage.telugu => 'సంపూర్ణ గీత · గౌరవ బ్యాడ్జ్ సాధించారు',
        GitaLanguage.kannada => 'ಸಂಪೂರ್ಣ ಗೀತೆ · ಸಾಧನೆಯ ಬ್ಯಾಡ್ಜ್',
        GitaLanguage.bengali => 'সম্পূর্ণ গীতা · সম্মাননা ব্যাজ অর্জিত',
        GitaLanguage.sanskrit => 'सम्पूर्णगीता · गौरवपदकं प्राप्तम्',
        GitaLanguage.english => 'SAMPURNA GITA · BADGE UNLOCKED',
      };

  String get completionBadgeTitle => switch (lang) {
        GitaLanguage.hindi => 'सभी 18 अध्याय पूर्ण हुए',
        GitaLanguage.spanish => 'Los 18 Capítulos Completados',
        GitaLanguage.gujarati => 'બધા 18 અધ્યાયો પૂર્ણ થયા',
        GitaLanguage.marathi => 'सर्व 18 अध्याय पूर्ण झाले',
        GitaLanguage.tamil => 'அனைத்து 18 அத்தியாயங்களும் நிறைவுற்றன',
        GitaLanguage.telugu => 'మొత్తం 18 అధ్యాయాలు పూర్తయ్యాయి',
        GitaLanguage.kannada => 'ಎಲ್ಲಾ 18 ಅಧ್ಯಾಯಗಳು ಪೂರ್ಣಗೊಂಡಿವೆ',
        GitaLanguage.bengali => 'সকল ১৮টি অধ্যায় সম্পন্ন হয়েছে',
        GitaLanguage.sanskrit => 'सर्वे १८ अध्यायाः सम्पूर्णाः',
        GitaLanguage.english => 'All 18 Chapters Completed',
      };

  String get completionBadgeSubtitle => switch (lang) {
        GitaLanguage.hindi =>
          'आपने एक-एक श्लोक पढ़ते हुए श्रीमद्भगवद्गीता के सभी 18 अध्याय और पूरे 701 अमर श्लोक पूर्ण कर लिए हैं।',
        GitaLanguage.spanish =>
          'Has leído cada capítulo y los 701 shloks eternos del Bhagavad Gita, un shlok a la vez.',
        GitaLanguage.gujarati =>
          'તમે એક પછી એક શ્લોક વાંચીને શ્રીમદ્ ભગવદ્ ગીતાના બધા 18 અધ્યાયો અને તમામ 701 અમર શ્લોકો પૂર્ણ કર્યા છે.',
        GitaLanguage.marathi =>
          'तुम्ही एकेक श्लोक वाचत श्रीमद्भगवद्गीतेचे सर्व 18 अध्याय आणि संपूर्ण 701 अमर श्लोक पूर्ण केले आहेत.',
        GitaLanguage.tamil =>
          'ஒரு நேரத்தில் ஒரு ஸ்லோகம் என பகவத் கீதையின் 18 அத்தியாயங்களையும் 701 ஸ்லோகங்களையும் முழுமையாகப் படித்து முடித்துள்ளீர்கள்.',
        GitaLanguage.telugu =>
          'ఒక్కొక్క శ్లోకంగా చదువుతూ భగవద్గీతలోని మొత్తం 18 అధ్యాయాలను, 701 అమర శ్లోకాలను మీరు పూర్తి చేశారు.',
        GitaLanguage.kannada =>
          'ಒಂದೊಂದೇ ಶ್ಲೋಕವನ್ನು ಓದುತ್ತಾ ಭಗವದ್ಗೀತೆಯ ಎಲ್ಲಾ 18 ಅಧ್ಯಾಯಗಳನ್ನು ಮತ್ತು 701 ಶ್ಲೋಕಗಳನ್ನು ನೀವು ಪೂರ್ಣಗೊಳಿಸಿದ್ದೀರಿ.',
        GitaLanguage.bengali =>
          'একটি করে শ্লোক পড়ে আপনি শ্রীমদ্ভগবদ্গীতার সবকটি ১৮টি অধ্যায় এবং ৭০১টি অমর শ্লোক সম্পন্ন করেছেন।',
        GitaLanguage.sanskrit =>
          'भवता एकैकश्लोकक्रमेण श्रीमद्भगवद्गीतायाः सर्वे अष्टादशाध्यायाः ७०१ श्लोकाश्च पठिताः।',
        GitaLanguage.english =>
          'You have read every chapter and all 701 timeless shloks of the Bhagavad Gita, one shlok at a time.',
      };

  String get completionBadgeBannerTitle => switch (lang) {
        GitaLanguage.hindi => 'सम्पूर्ण गीता बैज अर्जित',
        GitaLanguage.spanish => 'Insignia Sampurna Gita Obtenida',
        GitaLanguage.gujarati => 'સંપૂર્ણ ગીતા બેજ પ્રાપ્ત',
        GitaLanguage.marathi => 'संपूर्ण गीता बॅज प्राप्त',
        GitaLanguage.tamil => 'சம்பூர்ண கீதை பதக்கம் பெற்றீர்கள்',
        GitaLanguage.telugu => 'సంపూర్ణ గీత బ్యాడ్జ్ సాధించారు',
        GitaLanguage.kannada => 'ಸಂಪೂರ್ಣ ಗೀತೆ ಬ್ಯಾಡ್ಜ್ ಗಳಿಸಿದ್ದೀರಿ',
        GitaLanguage.bengali => 'সম্পূর্ণ গীতা ব্যাজ অর্জিত',
        GitaLanguage.sanskrit => 'सम्पूर्णगीता-पदकं प्राप्तम्',
        GitaLanguage.english => 'Sampurna Gita Badge Earned',
      };

  String get completionBadgeBannerSubtitle => switch (lang) {
        GitaLanguage.hindi => 'सभी 18 अध्याय व 701 श्लोक पूर्ण · बैज देखने के लिए टैप करें',
        GitaLanguage.spanish => '18 capítulos y 701 shloks leídos · Toca para ver tu insignia',
        GitaLanguage.gujarati => 'બધા 18 અધ્યાયો પૂર્ણ · બેજ જોવા માટે ટેપ કરો',
        GitaLanguage.marathi => 'सर्व 18 अध्याय पूर्ण · बॅज पाहण्यासाठी टॅप करा',
        GitaLanguage.tamil => '18 அத்தியாயங்களும் நிறைவு · பதக்கத்தைக் காண தட்டவும்',
        GitaLanguage.telugu => '18 అధ్యాయాలు పూర్తయ్యాయి · బ్యాడ్జ్ చూడటానికి నొక్కండి',
        GitaLanguage.kannada => '18 ಅಧ್ಯಾಯಗಳು ಪೂರ್ಣ · ಬ್ಯಾಡ್ಜ್ ನೋಡಲು ಟ್ಯಾಪ್ ಮಾಡಿ',
        GitaLanguage.bengali => '১৮টি অধ্যায় সম্পন্ন · ব্যাজ দেখতে ট্যাপ করুন',
        GitaLanguage.sanskrit => 'सर्वे १८ अध्यायाः पूर्णाः · पदकं द्रष्टुं स्पृशतु',
        GitaLanguage.english => 'All 18 chapters & 701 shloks read · Tap to view badge',
      };

  String get completionShareButton => switch (lang) {
        GitaLanguage.hindi => 'उपलब्धि साझा करें',
        GitaLanguage.spanish => 'Compartir Logro',
        GitaLanguage.gujarati => 'સિદ્ધિ શેર કરો',
        GitaLanguage.marathi => 'यश शेअर करा',
        GitaLanguage.tamil => 'சாதனையைப் பகிர்',
        GitaLanguage.telugu => 'విజయాన్ని పంచుకోండి',
        GitaLanguage.kannada => 'ಸಾಧನೆಯನ್ನು ಹಂಚಿಕೊಳ್ಳಿ',
        GitaLanguage.bengali => 'অর্জন শেয়ার করুন',
        GitaLanguage.sanskrit => 'गौरवं वितरतु',
        GitaLanguage.english => 'Share Achievement',
      };

  String get completionContinueButton => switch (lang) {
        GitaLanguage.hindi => 'यात्रा जारी रखें',
        GitaLanguage.spanish => 'Continuar Leyendo',
        GitaLanguage.gujarati => 'વાંચન ચાલુ રાખો',
        GitaLanguage.marathi => 'प्रवास सुरू ठेवा',
        GitaLanguage.tamil => 'பயணத்தைத் தொடரவும்',
        GitaLanguage.telugu => 'ప్రయాణాన్ని కొనసాగించండి',
        GitaLanguage.kannada => 'ಪಯಣ ಮುಂದುವರಿಸಿ',
        GitaLanguage.bengali => 'যাত্রা চালিয়ে যান',
        GitaLanguage.sanskrit => 'स्वाध्यायं अनुवर्तताम्',
        GitaLanguage.english => 'Continue Journey',
      };

  String get completionShareCaption => switch (lang) {
        GitaLanguage.hindi =>
          '🏆 मैंने Gita ऐप पर एक-एक श्लोक पढ़ते हुए श्रीमद्भगवद्गीता के सभी 18 अध्याय (701 श्लोक) पूर्ण किए!\n\nअपनी दैनिक गीता यात्रा शुरू करें:\n',
        GitaLanguage.spanish =>
          '🏆 ¡He completado los 18 capítulos y los 701 shloks del Bhagavad Gita en la app Gita!\n\nComienza tu lectura diaria:\n',
        GitaLanguage.gujarati =>
          '🏆 મેં Gita એપ પર શ્રીમદ્ ભગવદ્ ગીતાના બધા 18 અધ્યાયો (701 શ્લોકો) પૂર્ણ કર્યા!\n\nતમારી દૈનિક ગીતા યાત્રા શરૂ કરો:\n',
        GitaLanguage.marathi =>
          '🏆 मी Gita अ‍ॅपवर श्रीमद्भगवद्गीतेचे सर्व 18 अध्याय (701 श्लोक) पूर्ण केले!\n\nतुमचा दैनिक गीता प्रवास सुरू करा:\n',
        GitaLanguage.tamil =>
          '🏆 Gita செயலியில் பகவத் கீதையின் அனைத்து 18 அத்தியாயங்களையும் (701 ஸ்லோகங்கள்) படித்து முடித்தேன்!\n\nஉங்கள் தினசரி கீதை பயணத்தைத் தொடங்குங்கள்:\n',
        GitaLanguage.telugu =>
          '🏆 నేను Gita యాప్‌లో భగవద్గీతలోని మొత్తం 18 అధ్యాయాలను (701 శ్లోకాలు) పూర్తి చేశాను!\n\nమీ రోజువారీ గీతా ప్రయాణాన్ని ప్రారంభించండి:\n',
        GitaLanguage.kannada =>
          '🏆 ನಾನು Gita ಆ್ಯಪ್‌ನಲ್ಲಿ ಭಗವದ್ಗೀತೆಯ ಎಲ್ಲಾ 18 ಅಧ್ಯಾಯಗಳನ್ನು (701 ಶ್ಲೋಕಗಳು) ಪೂರ್ಣಗೊಳಿಸಿದ್ದೇನೆ!\n\nನಿಮ್ಮ ದೈನಂದಿನ ಗೀತಾ ಪಯಣವನ್ನು ಪ್ರಾರಂಭಿಸಿ:\n',
        GitaLanguage.bengali =>
          '🏆 আমি Gita অ্যাপে শ্রীমদ্ভগবদ্গীতার সবকটি ১৮টি অধ্যায় (৭০১টি শ্লোক) সম্পন্ন করেছি!\n\nআপনার দৈনিক গীতা যাত্রা শুরু করুন:\n',
        GitaLanguage.sanskrit =>
          '🏆 मया Gita-आप् मध्ये श्रीमद्भगवद्गीतायाः सर्वे १८ अध्यायाः (७०१ श्लोकाः) पठिताः!\n\nदैनिकस्वाध्यायम् आरभताम्:\n',
        GitaLanguage.english =>
          '🏆 I just completed all 18 chapters and 701 shloks of the Bhagavad Gita on Gita, one shlok at a time.\n\nStart your daily journey:\n',
      };

  static GitaStrings of(GitaLanguage lang) {
    switch (lang) {
      case GitaLanguage.hindi:
        return const GitaStrings(
          lang: GitaLanguage.hindi,
          navShlok: 'श्लोक',
          navChapters: 'अध्याय',
          navSaved: 'सहेजे',
          navSettings: 'विजेट',
          sanctuaryTitle: 'साधना कक्ष',
          settingsTitle: 'सेटिंग्स',
          actionSave: 'सहेजें',
          actionSaved: 'सहेजा गया',
          actionTag: 'टैग',
          actionReadDeeply: 'विस्तार',
          actionWatch: 'वीडियो',
          actionShare: 'साझा',
          swipeHint: 'अगले श्लोक के लिए ऊपर स्वाइप करें',
          nextShlok: 'अगला श्लोक',
          prevShlok: 'पिछला',
          tabMeaning: 'भावार्थ',
          tabSanskrit: 'संस्कृत',
          tabCompare: 'तुलना',
          deeperInsight: 'गहन व्याख्या',
          chapterContext: 'अध्याय का सार',
          dailyStreak: 'दैनिक साधना',
          daysStreakSuffix: 'दिन लगातार',
          bestStreak: 'सर्वश्रेष्ठ',
          totalDays: 'कुल दिन',
          readToday: 'आज पढ़े',
          savedShloksTitle: 'सहेजे गए श्लोक',
          todaysShlok: 'आज का श्लोक',
          allTags: 'सभी',
          shloksCountSuffix: 'श्लोक',
          exploredPrefix: '',
          exploredMiddle: ' / ',
          exploredSuffix: ' श्लोक पढ़े गए',
          searchHint: 'श्लोक खोजें (जैसे 2.47, कर्म, धर्म)...',
          noSavedShloks: 'अभी कोई सहेजा गया श्लोक नहीं है',
          noSavedShloksHint:
              'किसी भी श्लोक पर बुकमार्क आइकन दबाएँ या श्लोक पर डबल-टैप करके यहाँ सहेजें।',
          widgetInviteTitle: 'होम स्क्रीन पर गीता श्लोक रखें',
          widgetInviteSubtitle: '10 सेकंड में दैनिक विजेट जोड़ें।',
          widgetInviteAction: 'जोड़ें',
          onboardingContinue: 'आगे बढ़ें',
          onboardingBegin: 'पढ़ना शुरू करें',
          onboardingRhythmTitle: 'आप गीता कैसे पढ़ना\nपसंद करेंगे?',
          onboardingRhythmSubtitle:
              'अगले श्लोक के लिए ऊपर स्वाइप करें, सहेजने के लिए डबल-टैप करें, या होम स्क्रीन विजेट जोड़ें।',
          onboardingDiscoveryTitle: 'प्रेरणा प्रवाह (अनुशंसित)',
          onboardingDiscoveryDesc:
              'BG 2.47 जैसे प्रसिद्ध श्लोकों से शुरुआत करें और प्रतिदिन नए श्लोक पढ़ें।',
          onboardingSequentialTitle: 'क्रमानुसार यात्रा (1.1 → 18.78)',
          onboardingSequentialDesc:
              'अध्याय 1 से अध्याय 18 तक क्रमबद्ध रूप से प्रत्येक श्लोक का अध्ययन करें।',
          shareCardTitle: 'श्लोक साझा करें',
          shareAsImage: 'सुंदर कार्ड साझा करें',
          shareAsText: 'टेक्स्ट साझा करें',
          copyText: 'कॉपी करें',
          videoComingSoon: 'इस श्लोक का वीडियो शीघ्र आ रहा है · शांत मोड',
        );
      case GitaLanguage.gujarati:
        return const GitaStrings(
          lang: GitaLanguage.gujarati,
          navShlok: 'શ્લોક',
          navChapters: 'અધ્યાય',
          navSaved: 'સાચવેલા',
          navSettings: 'વિજેટ',
          sanctuaryTitle: 'સાધના કક્ષ',
          settingsTitle: 'સેટિંગ્સ',
          actionSave: 'સાચવો',
          actionSaved: 'સાચવેલ',
          actionTag: 'ટૅગ',
          actionReadDeeply: 'વિસ્તાર',
          actionWatch: 'વિડિયો',
          actionShare: 'શેર',
          swipeHint: 'આગળના શ્લોક માટે ઉપર સ્વાઇપ કરો',
          nextShlok: 'આગળનો શ્લોક',
          prevShlok: 'પાછળ',
          tabMeaning: 'ભાવાર્થ',
          tabSanskrit: 'સંસ્કૃત',
          tabCompare: 'તુલના',
          deeperInsight: 'ઊંડો અર્થ',
          chapterContext: 'અધ્યાયનો સાર',
          dailyStreak: 'દૈનિક ક્રમ',
          daysStreakSuffix: 'દિવસ સતત',
          bestStreak: 'શ્રેષ્ઠ',
          totalDays: 'કુલ દિવસ',
          readToday: 'આજે વાંચ્યા',
          savedShloksTitle: 'સાચવેલા શ્લોકો',
          todaysShlok: 'આજનો શ્લોક',
          allTags: 'બધા',
          shloksCountSuffix: 'શ્લોક',
          exploredPrefix: '',
          exploredMiddle: ' માંથી ',
          exploredSuffix: ' શ્લોક વાંચ્યા',
          searchHint: 'શ્લોક શોધો (દા.ત. 2.47, કર્મ, ધર્મ)...',
          noSavedShloks: 'હજુ સુધી કોઈ શ્લોક સાચવ્યો નથી',
          noSavedShloksHint:
              'કોઈપણ શ્લોક પર બુકમાર્ક આઇકન દબાવો અથવા શ્લોક પર ડબલ-ટૅપ કરીને અહીં સાચવો.',
          widgetInviteTitle: 'હોમ સ્ક્રીન પર શ્લોક રાખો',
          widgetInviteSubtitle: '10 સેકન્ડમાં દૈનિક વિજેટ ઉમેરો.',
          widgetInviteAction: 'ઉમેરો',
          onboardingContinue: 'આગળ વધો',
          onboardingBegin: 'વાંચવાનું શરૂ કરો',
          onboardingRhythmTitle: 'તમે ગીતા કેવી રીતે\nવાંચવા માંગો છો?',
          onboardingRhythmSubtitle:
              'આગળના શ્લોક માટે ઉપર સ્વાઇપ કરો, સાચવવા ડબલ-ટૅપ કરો અને હોમ વિજેટ ઉમેરો.',
          onboardingDiscoveryTitle: 'પ્રેરણા પ્રવાહ (ભલામણ કરેલ)',
          onboardingDiscoveryDesc:
              'BG 2.47 જેવા લોકપ્રિય શ્લોકોથી શરૂઆત કરો અને દરરોજ નવા શ્લોકો જાણો.',
          onboardingSequentialTitle: 'ક્રમશઃ યાત્રા (1.1 → 18.78)',
          onboardingSequentialDesc:
              'અધ્યાય 1 થી અધ્યાય 18 સુધી ક્રમમાં દરેક શ્લોક વાંચો.',
          shareCardTitle: 'શ્લોક શેર કરો',
          shareAsImage: 'કાર્ડ ઇમેજ શેર કરો',
          shareAsText: 'ટેક્સ્ટ શેર કરો',
          copyText: 'કોપી કરો',
          videoComingSoon: 'આ શ્લોકનો વિડિયો ટૂંક સમયમાં આવી રહ્યો છે',
        );
      case GitaLanguage.marathi:
        return const GitaStrings(
          lang: GitaLanguage.marathi,
          navShlok: 'श्लोक',
          navChapters: 'अध्याय',
          navSaved: 'जतन',
          navSettings: 'विजेट',
          sanctuaryTitle: 'साधना कक्ष',
          settingsTitle: 'सेटिंग्ज',
          actionSave: 'जतन करा',
          actionSaved: 'जतन केले',
          actionTag: 'टॅग',
          actionReadDeeply: 'सविस्तर',
          actionWatch: 'व्हिडिओ',
          actionShare: 'शेअर',
          swipeHint: 'पुढील श्लोकासाठी वर स्वाइप करा',
          nextShlok: 'पुढील श्लोक',
          prevShlok: 'मागील',
          tabMeaning: 'भावार्थ',
          tabSanskrit: 'संस्कृत',
          tabCompare: 'तुलना',
          deeperInsight: 'सखोल अर्थ',
          chapterContext: 'अध्यायाचा सारांश',
          dailyStreak: 'दैनिक सातत्य',
          daysStreakSuffix: 'दिवस सलग',
          bestStreak: 'सर्वोत्तम',
          totalDays: 'एकूण दिवस',
          readToday: 'आज वाचले',
          savedShloksTitle: 'जतन केलेले श्लोक',
          todaysShlok: 'आजचा श्लोक',
          allTags: 'सर्व',
          shloksCountSuffix: 'श्लोक',
          exploredPrefix: '',
          exploredMiddle: ' / ',
          exploredSuffix: ' श्लोक वाचले',
          searchHint: 'श्लोक शोधा (उदा. 2.47, कर्म, धर्म)...',
          noSavedShloks: 'अद्याप कोणतेही श्लोक जतन केलेले नाहीत',
          noSavedShloksHint:
              'कोणत्याही श्लोकावरील बुकमार्क चिन्ह दाबा किंवा श्लोकावर डबल-टॅप करून येथे जतन करा.',
          widgetInviteTitle: 'होम स्क्रीनवर गीता श्लोक ठेवा',
          widgetInviteSubtitle: '१० सेकंदात दैनिक विजेट जोडा.',
          widgetInviteAction: 'जोडा',
          onboardingContinue: 'पुढे चला',
          onboardingBegin: 'वाचायला सुरुवात करा',
          onboardingRhythmTitle: 'तुम्हाला गीता कशी\nवाचायला आवडेल?',
          onboardingRhythmSubtitle:
              'पुढील श्लोकासाठी वर स्वाइप करा, जतन करण्यासाठी डबल-टॅप करा किंवा होम विजेट जोडा.',
          onboardingDiscoveryTitle: 'प्रेरणा प्रवाह (शिफारस केलेले)',
          onboardingDiscoveryDesc:
              'BG 2.47 सारख्या लोकप्रिय श्लोकांपासून सुरुवात करा.',
          onboardingSequentialTitle: 'क्रमानुसार प्रवास (1.1 → 18.78)',
          onboardingSequentialDesc:
              'अध्याय १ पासून अध्याय १८ पर्यंत क्रमाने प्रत्येक श्लोक वाचा.',
          shareCardTitle: 'श्लोक शेअर करा',
          shareAsImage: 'सुंदर कार्ड शेअर करा',
          shareAsText: 'मजकूर शेअर करा',
          copyText: 'कॉपी करा',
          videoComingSoon: 'या श्लोकाचा व्हिडिओ लवकरच येत आहे',
        );
      case GitaLanguage.tamil:
        return const GitaStrings(
          lang: GitaLanguage.tamil,
          navShlok: 'ஸ்லோகம்',
          navChapters: 'அத்தியாயம்',
          navSaved: 'சேமிப்பு',
          navSettings: 'விட்ஜெட்',
          sanctuaryTitle: 'தியான அறை',
          settingsTitle: 'அமைப்புகள்',
          actionSave: 'சேமி',
          actionSaved: 'சேமித்தது',
          actionTag: 'குறி',
          actionReadDeeply: 'விளக்கம்',
          actionWatch: 'வீடியோ',
          actionShare: 'பகிர்',
          swipeHint: 'அடுத்த ஸ்லோகத்திற்கு மேலே ஸ்வைப் செய்க',
          nextShlok: 'அடுத்த ஸ்லோகம்',
          prevShlok: 'முந்தைய',
          tabMeaning: 'பொருள்',
          tabSanskrit: 'சமஸ்கிருதம்',
          tabCompare: 'ஒப்பிடு',
          deeperInsight: 'ஆழமான விளக்கம்',
          chapterContext: 'அத்தியாயச் சுருக்கம்',
          dailyStreak: 'தினசரி தொடர்ச்சி',
          daysStreakSuffix: 'நாட்கள் தொடர்ந்து',
          bestStreak: 'சிறந்தது',
          totalDays: 'மொத்த நாட்கள்',
          readToday: 'இன்று படித்தவை',
          savedShloksTitle: 'சேமித்த ஸ்லோகங்கள்',
          todaysShlok: 'இன்றைய ஸ்லோகம்',
          allTags: 'அனைத்தும்',
          shloksCountSuffix: 'ஸ்லோகங்கள்',
          exploredPrefix: '',
          exploredMiddle: ' / ',
          exploredSuffix: ' ஸ்லோகங்கள் படித்தவை',
          searchHint: 'ஸ்லோகம் தேடுக (எ.கா. 2.47, கர்மம்)...',
          noSavedShloks: 'சேமித்த ஸ்லோகங்கள் இன்னும் இல்லை',
          noSavedShloksHint:
              'எந்த ஸ்லோகத்திலும் சேமி பொத்தானைத் தட்டவும் அல்லது ஸ்லோகத்தை இருமுறை தட்டவும்.',
          widgetInviteTitle: 'முகப்புத் திரையில் ஸ்லோகம் வைக்கவும்',
          widgetInviteSubtitle: '10 விநாடிகளில் விட்ஜெட்டைச் சேர்க்கவும்.',
          widgetInviteAction: 'சேர்',
          onboardingContinue: 'தொடர்க',
          onboardingBegin: 'வாசிக்கத் தொடங்குக',
          onboardingRhythmTitle: 'கீதையை எப்படி\nவாசிக்க விரும்புகிறீர்கள்?',
          onboardingRhythmSubtitle:
              'அடுத்த ஸ்லோகத்திற்கு மேலே ஸ்வைப் செய்யவும், சேமிக்க இருமுறை தட்டவும்.',
          onboardingDiscoveryTitle: 'தேர்ந்தெடுத்த ஓட்டம் (பரிந்துரை)',
          onboardingDiscoveryDesc:
              'BG 2.47 போன்ற புகழ்பெற்ற ஸ்லோகங்களுடன் தொடங்குங்கள்.',
          onboardingSequentialTitle: 'வரிசைப் பயணம் (1.1 → 18.78)',
          onboardingSequentialDesc:
              'அத்தியாயம் 1 முதல் 18 வரை வரிசையாக அனைத்து ஸ்லோகங்களையும் படியுங்கள்.',
          shareCardTitle: 'ஸ்லோகத்தைப் பகிர்',
          shareAsImage: 'பட அட்டையாக பகிர்',
          shareAsText: 'உரையாக பகிர்',
          copyText: 'நகலெடு',
          videoComingSoon: 'இந்த ஸ்லோக வீடியோ விரைவில் வருகிறது',
        );
      case GitaLanguage.telugu:
        return const GitaStrings(
          lang: GitaLanguage.telugu,
          navShlok: 'శ్లోకం',
          navChapters: 'అధ్యాయం',
          navSaved: 'సేవ్',
          navSettings: 'విడ్జెట్',
          sanctuaryTitle: 'ధ్యాన మందిరం',
          settingsTitle: 'సెట్టింగ్‌లు',
          actionSave: 'సేవ్',
          actionSaved: 'సేవ్ అయింది',
          actionTag: 'ట్యాగ్',
          actionReadDeeply: 'వివరణ',
          actionWatch: 'వీడియో',
          actionShare: 'షేర్',
          swipeHint: 'తదుపరి శ్లోకం కోసం పైకి స్వైప్ చేయండి',
          nextShlok: 'తదుపరి శ్లోకం',
          prevShlok: 'మునుపటి',
          tabMeaning: 'భావం',
          tabSanskrit: 'సంస్కృతం',
          tabCompare: 'పోల్చండి',
          deeperInsight: 'లోతైన వివరణ',
          chapterContext: 'అధ్యాయ సారాంశం',
          dailyStreak: 'రోజువారీ క్రమం',
          daysStreakSuffix: 'రోజులు వరుసగా',
          bestStreak: 'ఉత్తమం',
          totalDays: 'మొత్తం రోజులు',
          readToday: 'ఈరోజు చదివినవి',
          savedShloksTitle: 'సేవ్ చేసిన శ్లోకాలు',
          todaysShlok: 'నేటి శ్లోకం',
          allTags: 'అన్నీ',
          shloksCountSuffix: 'శ్లోకాలు',
          exploredPrefix: '',
          exploredMiddle: ' / ',
          exploredSuffix: ' శ్లోకాలు చదివారు',
          searchHint: 'శ్లోకం వెతకండి (ఉదా. 2.47, కర్మ)...',
          noSavedShloks: 'ఇంకా ఏ శ్లోకాలు సేవ్ చేయలేదు',
          noSavedShloksHint:
              'ఏదైనా శ్లోకంపై సేవ్ చిహ్నాన్ని నొక్కండి లేదా శ్లోకంపై డబుల్-ట్యాప్ చేయండి.',
          widgetInviteTitle: 'హోమ్ స్క్రీన్‌పై శ్లోకం ఉంచండి',
          widgetInviteSubtitle: '10 సెకన్లలో రోజువారీ విడ్జెట్ జోడించండి.',
          widgetInviteAction: 'జోడించు',
          onboardingContinue: 'కొనసాగించు',
          onboardingBegin: 'చదవడం ప్రారంభించండి',
          onboardingRhythmTitle: 'మీరు గీతను ఎలా\nచదవాలనుకుంటున్నారు?',
          onboardingRhythmSubtitle:
              'తదుపరి శ్లోకం కోసం పైకి స్వైప్ చేయండి, సేవ్ చేయడానికి డబుల్-ట్యాప్ చేయండి.',
          onboardingDiscoveryTitle: 'స్ఫూర్తి ప్రవాహం (సిఫార్సు)',
          onboardingDiscoveryDesc:
              'BG 2.47 వంటి ప్రసిద్ధ శ్లోకాలతో ప్రారంభించండి.',
          onboardingSequentialTitle: 'వరుస ప్రయాణం (1.1 → 18.78)',
          onboardingSequentialDesc:
              'అధ్యాయం 1 నుండి 18 వరకు వరుసగా ప్రతి శ్లోకం చదవండి.',
          shareCardTitle: 'శ్లోకం షేర్ చేయండి',
          shareAsImage: 'కార్డ్ ఇమేజ్ షేర్ చేయండి',
          shareAsText: 'టెక్స్ట్ షేర్ చేయండి',
          copyText: 'కాపీ చేయండి',
          videoComingSoon: 'ఈ శ్లోక వీడియో త్వరలో వస్తోంది',
        );
      case GitaLanguage.kannada:
        return const GitaStrings(
          lang: GitaLanguage.kannada,
          navShlok: 'ಶ್ಲೋಕ',
          navChapters: 'ಅಧ್ಯಾಯ',
          navSaved: 'ಉಳಿಸಿದ',
          navSettings: 'ವಿಜೆಟ್',
          sanctuaryTitle: 'ಧ್ಯಾನ ಮಂದಿರ',
          settingsTitle: 'ಸೆಟ್ಟಿಂಗ್‌ಗಳು',
          actionSave: 'ಉಳಿಸಿ',
          actionSaved: 'ಉಳಿಸಲಾಗಿದೆ',
          actionTag: 'ಟ್ಯಾಗ್',
          actionReadDeeply: 'ವಿವರಣೆ',
          actionWatch: 'ವೀಡಿಯೊ',
          actionShare: 'ಹಂಚಿ',
          swipeHint: 'ಮುಂದಿನ ಶ್ಲೋಕಕ್ಕಾಗಿ ಮೇಲೆ ಸ್ವೈಪ್ ಮಾಡಿ',
          nextShlok: 'ಮುಂದಿನ ಶ್ಲೋಕ',
          prevShlok: 'ಹಿಂದಿನ',
          tabMeaning: 'ಭಾವಾರ್ಥ',
          tabSanskrit: 'ಸಂಸ್ಕೃತ',
          tabCompare: 'ಹೋಲಿಸಿ',
          deeperInsight: 'ಆಳವಾದ ವಿವರಣೆ',
          chapterContext: 'ಅಧ್ಯಾಯ ಸಾರಾಂಶ',
          dailyStreak: 'ದೈನಂದಿನ ಅಭ್ಯಾಸ',
          daysStreakSuffix: 'ದಿನ ಸತತ',
          bestStreak: 'ಅತ್ಯುತ್ತಮ',
          totalDays: 'ಒಟ್ಟು ದಿನಗಳು',
          readToday: 'ಇಂದು ಓದಿದ್ದು',
          savedShloksTitle: 'ಉಳಿಸಿದ ಶ್ಲೋಕಗಳು',
          todaysShlok: 'ಇಂದಿನ ಶ್ಲೋಕ',
          allTags: 'ಎಲ್ಲಾ',
          shloksCountSuffix: 'ಶ್ಲೋಕಗಳು',
          exploredPrefix: '',
          exploredMiddle: ' / ',
          exploredSuffix: ' ಶ್ಲೋಕಗಳನ್ನು ಓದಲಾಗಿದೆ',
          searchHint: 'ಶ್ಲೋಕ ಹುಡುಕಿ (ಉದಾ. 2.47, ಕರ್ಮ)...',
          noSavedShloks: 'ಇನ್ನೂ ಯಾವುದೇ ಶ್ಲೋಕ ಉಳಿಸಿಲ್ಲ',
          noSavedShloksHint:
              'ಯಾವುದೇ ಶ್ಲೋಕದ ಉಳಿಸಿ ಚಿಹ್ನೆಯನ್ನು ಒತ್ತಿರಿ ಅಥವಾ ಶ್ಲೋಕದ ಮೇಲೆ ಡಬಲ್-ಟ್ಯಾಪ್ ಮಾಡಿ.',
          widgetInviteTitle: 'ಹೋಮ್ ಸ್ಕ್ರೀನ್‌ನಲ್ಲಿ ಶ್ಲೋಕ ಇರಿಸಿ',
          widgetInviteSubtitle: '10 ಸೆಕೆಂಡುಗಳಲ್ಲಿ ದೈನಂದಿನ ವಿಜೆಟ್ ಸೇರಿಸಿ.',
          widgetInviteAction: 'ಸೇರಿಸಿ',
          onboardingContinue: 'ಮುಂದುವರಿಸಿ',
          onboardingBegin: 'ಓದಲು ಪ್ರಾರಂಭಿಸಿ',
          onboardingRhythmTitle: 'ನೀವು ಗೀತೆಯನ್ನು ಹೇಗೆ\nಓದಲು ಬಯಸುತ್ತೀರಿ?',
          onboardingRhythmSubtitle:
              'ಮುಂದಿನ ಶ್ಲೋಕಕ್ಕಾಗಿ ಮೇಲೆ ಸ್ವೈಪ್ ಮಾಡಿ, ಉಳಿಸಲು ಡಬಲ್-ಟ್ಯಾಪ್ ಮಾಡಿ.',
          onboardingDiscoveryTitle: 'ಸ್ಫೂರ್ತಿ ಪ್ರವಾಹ (ಶಿಫಾರಸು)',
          onboardingDiscoveryDesc:
              'BG 2.47 ನಂತಹ ಪ್ರಸಿದ್ಧ ಶ್ಲೋಕಗಳಿಂದ ಪ್ರಾರಂಭಿಸಿ.',
          onboardingSequentialTitle: 'ಕ್ರಮಬದ್ಧ ಪ್ರಯಾಣ (1.1 → 18.78)',
          onboardingSequentialDesc:
              'ಅಧ್ಯಾಯ 1 ರಿಂದ 18 ರವರೆಗೆ ಕ್ರಮವಾಗಿ ಪ್ರತಿಯೊಂದು ಶ್ಲೋಕವನ್ನು ಓದಿ.',
          shareCardTitle: 'ಶ್ಲೋಕ ಹಂಚಿಕೊಳ್ಳಿ',
          shareAsImage: 'ಕಾರ್ಡ್ ಚಿತ್ರ ಹಂಚಿ',
          shareAsText: 'ಪಠ್ಯ ಹಂಚಿ',
          copyText: 'ನಕಲಿಸಿ',
          videoComingSoon: 'ಈ ಶ್ಲೋಕದ ವೀಡಿಯೊ ಶೀಘ್ರದಲ್ಲೇ ಬರಲಿದೆ',
        );
      case GitaLanguage.bengali:
        return const GitaStrings(
          lang: GitaLanguage.bengali,
          navShlok: 'শ্লোক',
          navChapters: 'অধ্যায়',
          navSaved: 'সংরক্ষিত',
          navSettings: 'উইজেট',
          sanctuaryTitle: 'সাধনা কক্ষ',
          settingsTitle: 'সেটিংস',
          actionSave: 'সংরক্ষণ',
          actionSaved: 'সংরক্ষিত',
          actionTag: 'ট্যাগ',
          actionReadDeeply: 'বিস্তারিত',
          actionWatch: 'ভিডিও',
          actionShare: 'শেয়ার',
          swipeHint: 'পরবর্তী শ্লোকের জন্য উপরে সোয়াইপ করুন',
          nextShlok: 'পরবর্তী শ্লোক',
          prevShlok: 'পূর্ববর্তী',
          tabMeaning: 'ভাবার্থ',
          tabSanskrit: 'সংস্কৃত',
          tabCompare: 'তুলনা',
          deeperInsight: 'গভীর ব্যাখ্যা',
          chapterContext: 'অধ্যায়ের সারসংক্ষেপ',
          dailyStreak: 'দৈনিক ধারা',
          daysStreakSuffix: 'দিন টানা',
          bestStreak: 'সেরা ধারা',
          totalDays: 'মোট দিন',
          readToday: 'আজ পঠিত',
          savedShloksTitle: 'সংরক্ষিত শ্লোক',
          todaysShlok: 'আজকের শ্লোক',
          allTags: 'সব',
          shloksCountSuffix: 'শ্লোক',
          exploredPrefix: '',
          exploredMiddle: ' / ',
          exploredSuffix: ' শ্লোক পঠিত',
          searchHint: 'শ্লোক খুঁজুন (যেমন 2.47, কর্ম, ধর্ম)...',
          noSavedShloks: 'এখনও কোনো শ্লোক সংরক্ষিত নেই',
          noSavedShloksHint:
              'যেকোনো শ্লোকে সংরক্ষণ আইকনে ট্যাপ করুন অথবা শ্লোকে ডাবল-ট্যাপ করুন।',
          widgetInviteTitle: 'হোম স্ক্রিনে গীতার শ্লোক রাখুন',
          widgetInviteSubtitle: '১০ সেকেন্ডে দৈনিক উইজেট যোগ করুন।',
          widgetInviteAction: 'যোগ করুন',
          onboardingContinue: 'এগিয়ে যান',
          onboardingBegin: 'পড়া শুরু করুন',
          onboardingRhythmTitle: 'আপনি কীভাবে গীতা\nপড়তে চান?',
          onboardingRhythmSubtitle:
              'পরবর্তী শ্লোকের জন্য উপরে সোয়াইপ করুন, সংরক্ষণ করতে ডাবল-ট্যাপ করুন।',
          onboardingDiscoveryTitle: 'অনুপ্রেরণা প্রবাহ (প্রস্তাবিত)',
          onboardingDiscoveryDesc:
              'BG 2.47-এর মতো জনপ্রিয় শ্লোক দিয়ে শুরু করুন।',
          onboardingSequentialTitle: 'ধারাবাহিক যাত্রা (1.1 → 18.78)',
          onboardingSequentialDesc:
              'অধ্যায় ১ থেকে ১৮ পর্যন্ত ক্রমানুসারে প্রতিটি শ্লোক পড়ুন।',
          shareCardTitle: 'শ্লোক শেয়ার করুন',
          shareAsImage: 'কার্ড ইমেজ শেয়ার করুন',
          shareAsText: 'টেক্সট শেয়ার করুন',
          copyText: 'কপি করুন',
          videoComingSoon: 'এই শ্লোকের ভিডিও শীঘ্রই আসছে',
        );
      case GitaLanguage.sanskrit:
        return const GitaStrings(
          lang: GitaLanguage.sanskrit,
          navShlok: 'श्लोकः',
          navChapters: 'अध्यायाः',
          navSaved: 'सङ्ग्रहाः',
          navSettings: 'विजेट्',
          sanctuaryTitle: 'स्वाध्यायकक्षः',
          settingsTitle: 'व्यवस्थाः',
          actionSave: 'सङ्ग्रहः',
          actionSaved: 'सङ्गृहीतः',
          actionTag: 'चिह्नम्',
          actionReadDeeply: 'विवरणम्',
          actionWatch: 'दृश्यम्',
          actionShare: 'वितरणम्',
          swipeHint: 'अग्रिमश्लोकाय ऊर्ध्वं कर्षतु',
          nextShlok: 'अग्रिमः श्लोकः',
          prevShlok: 'पूर्वः',
          tabMeaning: 'अर्थः',
          tabSanskrit: 'संस्कृतम्',
          tabCompare: 'तुलना',
          deeperInsight: 'गूढार्थः',
          chapterContext: 'अध्यायसारः',
          dailyStreak: 'दैनिकनियमः',
          daysStreakSuffix: 'दिनानि',
          bestStreak: 'श्रेष्ठम्',
          totalDays: 'कुलदिनानि',
          readToday: 'अद्य पठिताः',
          savedShloksTitle: 'सङ्गृहीताः श्लोकाः',
          todaysShlok: 'अद्यतनः श्लोकः',
          allTags: 'सर्वे',
          shloksCountSuffix: 'श्लोकाः',
          exploredPrefix: '',
          exploredMiddle: ' / ',
          exploredSuffix: ' श्लोकाः पठिताः',
          searchHint: 'श्लोकम् अन्विष्यताम् (यथा 2.47, कर्म, धर्मः)...',
          noSavedShloks: 'अद्यावधि कोऽपि श्लोकः न सङ्गृहीतः',
          noSavedShloksHint:
              'कस्मिंश्चित् श्लोके सङ्ग्रहचिह्नं नुदतु अथवा श्लोकं द्विवारं स्पृशतु।',
          widgetInviteTitle: 'मुख्यपटले गीताश्लोकं स्थापयतु',
          widgetInviteSubtitle: 'दशसु क्षणेषु विजेट् योजयतु।',
          widgetInviteAction: 'योजयतु',
          onboardingContinue: 'अग्रसरतु',
          onboardingBegin: 'पठनम् आरभताम्',
          onboardingRhythmTitle: 'कथं श्रीमद्भगवद्गीतां\nपठितुम् इच्छति?',
          onboardingRhythmSubtitle:
              'अग्रिमश्लोकाय ऊर्ध्वं कर्षतु, सङ्ग्रहाय द्विवारं स्पृशतु।',
          onboardingDiscoveryTitle: 'प्रेरणाप्रवाहः (शस्तः)',
          onboardingDiscoveryDesc:
              'BG 2.47 सदृशैः प्रसिद्धश्लोकैः आरम्भं करोतु।',
          onboardingSequentialTitle: 'क्रमशः पठनम् (1.1 → 18.78)',
          onboardingSequentialDesc:
              'प्रथमाध्यायात् अष्टादशाध्यायपर्यन्तं क्रमेण पठतु।',
          shareCardTitle: 'श्लोकं वितरतु',
          shareAsImage: 'चित्रं वितरतु',
          shareAsText: 'पाठं वितरतु',
          copyText: 'प्रतिलिपिः',
          videoComingSoon: 'अस्य श्लोकस्य दृश्यं शीघ्रम् आगमिष्यति',
        );
      case GitaLanguage.spanish:
        return const GitaStrings(
          lang: GitaLanguage.spanish,
          navShlok: 'Shlok',
          navChapters: 'Capítulos',
          navSaved: 'Guardados',
          navSettings: 'Widget',
          sanctuaryTitle: 'Guardados',
          settingsTitle: 'Ajustes',
          actionSave: 'Guardar',
          actionSaved: 'Guardado',
          actionTag: 'Etiqueta',
          actionReadDeeply: 'Sentido',
          actionWatch: 'Ver',
          actionShare: 'Compartir',
          swipeHint: 'Desliza hacia arriba para el siguiente shlok',
          nextShlok: 'Siguiente Shlok',
          prevShlok: 'Anterior',
          tabMeaning: 'Sentido',
          tabSanskrit: 'Sánscrito',
          tabCompare: 'Comparar',
          deeperInsight: 'Enseñanza Profunda',
          chapterContext: 'Resumen del Capítulo',
          dailyStreak: 'Racha Diaria',
          daysStreakSuffix: 'días seguidos',
          bestStreak: 'Mejor Racha',
          totalDays: 'Días Totales',
          readToday: 'Leídos Hoy',
          savedShloksTitle: 'Shloks Guardados',
          todaysShlok: 'Shlok de Hoy',
          allTags: 'Todos',
          shloksCountSuffix: 'shloks',
          exploredPrefix: '',
          exploredMiddle: ' de ',
          exploredSuffix: ' shloks leídos',
          searchHint: 'Buscar shlok (ej. 2.47, karma, धर्म)...',
          noSavedShloks: 'Aún no hay shloks guardados',
          noSavedShloksHint:
              'Toca el icono de guardar en cualquier shlok, o haz doble toque en el verso para guardarlo aquí.',
          widgetInviteTitle: 'Lleva un shlok en tu Pantalla de Inicio',
          widgetInviteSubtitle: 'Añade el widget con tu racha en 10 segundos.',
          widgetInviteAction: 'Añadir',
          onboardingContinue: 'Continuar',
          onboardingBegin: 'Comenzar a Leer',
          onboardingRhythmTitle: '¿Cómo te gustaría\nleer el Gita?',
          onboardingRhythmSubtitle:
              'Desliza hacia arriba para avanzar, haz doble toque para guardar o añade el widget de inicio.',
          onboardingDiscoveryTitle: 'Flujo de Descubrimiento (Recomendado)',
          onboardingDiscoveryDesc:
              'Empieza con los shloks más esenciales como BG 2.47 y descubre sabiduría nueva cada día.',
          onboardingSequentialTitle: 'Viaje Secuencial (1.1 → 18.78)',
          onboardingSequentialDesc:
              'Lee capítulo por capítulo desde el Capítulo 1 hasta el 18 siguiendo toda la obra.',
          shareCardTitle: 'Compartir Shlok',
          shareAsImage: 'Compartir Imagen',
          shareAsText: 'Compartir Texto',
          copyText: 'Copiar',
          videoComingSoon: 'Video personalizado próximamente · Vista previa',
        );
      case GitaLanguage.english:
        return const GitaStrings(
          lang: GitaLanguage.english,
          navShlok: 'Shlok',
          navChapters: 'Chapters',
          navSaved: 'Saved',
          navSettings: 'Widget',
          sanctuaryTitle: 'Sanctuary',
          settingsTitle: 'Settings',
          actionSave: 'Save',
          actionSaved: 'Saved',
          actionTag: 'Tag',
          actionReadDeeply: 'Meaning',
          actionWatch: 'Watch',
          actionShare: 'Share',
          swipeHint: 'Swipe up or tap Next for another shlok',
          nextShlok: 'Next Shlok',
          prevShlok: 'Previous',
          tabMeaning: 'Meaning',
          tabSanskrit: 'Sanskrit',
          tabCompare: 'Compare',
          deeperInsight: 'Deeper Insight',
          chapterContext: 'Chapter Overview',
          dailyStreak: 'Daily Rhythm',
          daysStreakSuffix: 'day streak',
          bestStreak: 'Best Streak',
          totalDays: 'Total Days',
          readToday: 'Read Today',
          savedShloksTitle: 'Saved Shloks',
          todaysShlok: "Today's Shlok",
          allTags: 'All',
          shloksCountSuffix: 'shloks',
          exploredPrefix: '',
          exploredMiddle: ' of ',
          exploredSuffix: ' shloks explored',
          searchHint: 'Search shlok (e.g. 2.47, karma, धर्म)...',
          noSavedShloks: 'No saved shloks yet',
          noSavedShloksHint:
              'Tap the bookmark icon on any shlok, or double-tap a verse to save it here.',
          widgetInviteTitle: 'Keep a shlok on your Home Screen',
          widgetInviteSubtitle: 'Add the daily widget in 10 seconds.',
          widgetInviteAction: 'Add',
          onboardingContinue: 'Continue',
          onboardingBegin: 'Begin Reading',
          onboardingRhythmTitle: 'How would you like\nto scroll the Gita?',
          onboardingRhythmSubtitle:
              'Swipe up for the next shlok, double-tap to save, or add the Home Screen widget to carry wisdom all day.',
          onboardingDiscoveryTitle: 'Discovery Flow (Recommended)',
          onboardingDiscoveryDesc:
              'Start with the most beloved shloks like BG 2.47, then flow effortlessly through daily discoveries.',
          onboardingSequentialTitle: 'Sequential Journey (1.1 → 18.78)',
          onboardingSequentialDesc:
              'Read chapter by chapter from Kurukshetra to Moksha Sanyasa Yoga, tracking every verse.',
          shareCardTitle: 'Share Shlok',
          shareAsImage: 'Share Image Card',
          shareAsText: 'Share Text',
          copyText: 'Copy',
          videoComingSoon: 'Custom shlok video coming soon · Ambient preview',
        );
    }
  }
}
