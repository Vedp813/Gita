import '../models/gita_models.dart';

class ShlokDeepInsight {
  const ShlokDeepInsight({
    required this.simpleWords,
    required this.shortStory,
    required this.lifeTakeaway,
  });

  final String simpleWords;
  final String shortStory;
  final String lifeTakeaway;
}

/// Produces a clear, zero-jargon "In Simple Words" interpretation + a relatable
/// "Short Story" + a 1-line "Today's Takeaway" for all 701 shloks across all 10 languages
/// (with zero transliteration and zero English leakage in non-English modes).
class ShlokStoryEngine {
  ShlokStoryEngine._();

  static ShlokDeepInsight build({
    required GitaShlok shlok,
    required String localizedTranslation,
    required GitaLanguage language,
  }) {
    final archetype = _pickArchetype(shlok);
    final storyData = _storyFor(archetype, language);
    final simple = _buildSimpleWords(
      localizedTranslation: localizedTranslation,
      connectiveExplanation: storyData.$1,
      language: language,
    );
    return ShlokDeepInsight(
      simpleWords: simple,
      shortStory: storyData.$2,
      lifeTakeaway: storyData.$3,
    );
  }

  static String _buildSimpleWords({
    required String localizedTranslation,
    required String connectiveExplanation,
    required GitaLanguage language,
  }) {
    // Strip formal epithets / archaic openings so the reader gets direct, everyday clarity
    var clean = localizedTranslation.trim();
    clean = clean
        .replaceFirst(
          RegExp(
            r'^(The Supreme Personality of Godhead said:|The Blessed Lord said:|Lord Krishna said:|Arjuna said:|Sanjaya said:|Dhritarashtra said:)\s*',
            caseSensitive: false,
          ),
          '',
        )
        .replaceFirst(
          RegExp(
            r'^(श्रीभगवान् ने कहा|भगवान श्रीकृष्ण ने कहा|अर्जुन ने कहा|संजय ने कहा|धृतराष्ट्र ने कहा)\s*[:—\-–]?\s*',
          ),
          '',
        )
        .replaceFirst(
          RegExp(
            r'^(La Suprema Personalidad de Dios dijo:|El Señor Supremo dijo:|Arjuna dijo:|Sanjaya dijo:|Dhritarashtra dijo:)\s*',
            caseSensitive: false,
          ),
          '',
        )
        .trim();

    if (clean.isEmpty) return connectiveExplanation;
    return '$connectiveExplanation\n\n$clean';
  }

  /// Maps every one of the 701 shloks to its closest real-life story archetype
  /// using exact verse checks first, then English keyword semantics, then chapter context.
  static int _pickArchetype(GitaShlok s) {
    final id = s.id;
    // 0: Detached Action (2.47)
    if (const {'2.47', '2.49', '2.50', '2.51', '3.7', '3.8', '18.9', '18.11'}
        .contains(id)) {
      return 0;
    }
    // 1: Passing Seasons / Pleasure & Pain (2.14)
    if (const {'2.13', '2.14', '2.15', '5.20', '5.22'}.contains(id)) {
      return 1;
    }
    // 2: Eternal Soul / Traveler's Coat (2.20, 2.22)
    if (s.chapter == 2 && s.verse >= 16 && s.verse <= 30) {
      return 2;
    }
    // 3: Calm Ocean vs Waves / Equanimity (2.48, 2.56, 2.70, 12.13-19)
    if (const {'2.48', '2.55', '2.56', '2.57', '2.70', '2.71'}.contains(id) ||
        (s.chapter == 12 && s.verse >= 13)) {
      return 3;
    }
    // 4: Spark of Desire & Anger (2.62-63, 3.37, 16.21)
    if (const {
      '2.60',
      '2.61',
      '2.62',
      '2.63',
      '2.67',
      '3.37',
      '3.38',
      '3.39',
      '3.40',
      '16.21',
    }.contains(id)) {
      return 4;
    }
    // 5: Lantern in the Wind / Training the Restless Mind (Ch 6)
    if (const {'6.5', '6.6', '6.19', '6.26', '6.34', '6.35', '6.36'}
        .contains(id)) {
      return 5;
    }
    // 6: Leading by Quiet Example (3.20-26)
    if (s.chapter == 3 && s.verse >= 20 && s.verse <= 26) {
      return 6;
    }
    // 7: Your Own Authentic Path / Potter & Musician (3.35, 18.45-48)
    if (const {'3.35', '18.45', '18.46', '18.47', '18.48', '2.31'}
        .contains(id)) {
      return 7;
    }
    // 8: Child's Single Leaf / Pure Love & Gratitude (9.22, 9.26, 9.27)
    if (const {'9.22', '9.26', '9.27', '9.29', '9.30', '12.2', '12.8'}
        .contains(id)) {
      return 8;
    }
    // 9: Letting Go / Surrender & Trust (18.65, 18.66, 18.78, 4.7-8)
    if (const {'4.7', '4.8', '18.61', '18.62', '18.65', '18.66', '18.78'}
        .contains(id)) {
      return 9;
    }

    final en = s.en.toLowerCase();
    if (en.contains('anger') || en.contains('lust') || en.contains('greed')) {
      return 4;
    }
    if (en.contains('mind') &&
        (en.contains('control') ||
            en.contains('restless') ||
            en.contains('meditat') ||
            en.contains('friend'))) {
      return 5;
    }
    if (en.contains('fruits') ||
        en.contains('attachment') && en.contains('duty')) {
      return 0;
    }
    if (en.contains('equal') ||
        (en.contains('praise') && en.contains('blame')) ||
        (en.contains('happiness') && en.contains('distress'))) {
      return 3;
    }
    if (en.contains('goodness') ||
        en.contains('passion') ||
        en.contains('ignorance')) {
      return 10; // Three Lamps (Gunas)
    }

    // Chapter-based thematic parable so every single verse 1.1..18.78 fits naturally
    return switch (s.chapter) {
      1 => 11, // Honest Doubt Before a Big Step
      2 => 2, // Eternal Inner Self
      3 => 12, // Planting Shade Trees (Selfless Service)
      4 => 13, // Cleaning a Dusty Mirror (Living Wisdom)
      5 => 12, // Peaceful Action in the World
      6 => 5, // Training the Mind Gently
      7 => 14, // Thread Through the Pearls
      8 => 15, // Daily Habits Shape Who We Become
      9 => 8, // Simple Sincerity & Love
      10 => 14, // Seeing Wonder in Every Talent
      11 => 16, // Looking Up at the Night Sky (Humility)
      12 => 3, // Gentle Heart & Steady Calm
      13 => 17, // The Screen Behind the Movie (Inner Witness)
      14 => 10, // Three Moods of Energy
      15 => 17, // Roots Above, Branches Below
      16 => 18, // Two Trees in a Storm (Integrity vs Ego)
      17 => 10, // Everyday Choices, Speech & Kindness
      18 => 9, // Doing Your Best & Letting Go
      _ => 0,
    };
  }

  /// Returns `(simpleContextLine, shortStory, lifeTakeaway)` in the chosen language.
  static (String, String, String) _storyFor(int idx, GitaLanguage lang) {
    switch (lang) {
      case GitaLanguage.hindi:
        return _hindiStories[idx] ?? _hindiStories[0]!;
      case GitaLanguage.spanish:
        return _spanishStories[idx] ?? _spanishStories[0]!;
      case GitaLanguage.gujarati:
        return _gujaratiStories[idx] ?? _gujaratiStories[0]!;
      case GitaLanguage.marathi:
        return _marathiStories[idx] ?? _marathiStories[0]!;
      case GitaLanguage.sanskrit:
        return _sanskritStories[idx] ?? _sanskritStories[0]!;
      case GitaLanguage.tamil:
        return _tamilStories[idx] ?? _tamilStories[0]!;
      case GitaLanguage.telugu:
        return _teluguStories[idx] ?? _teluguStories[0]!;
      case GitaLanguage.kannada:
        return _kannadaStories[idx] ?? _kannadaStories[0]!;
      case GitaLanguage.bengali:
        return _bengaliStories[idx] ?? _bengaliStories[0]!;
      case GitaLanguage.english:
        return _englishStories[idx] ?? _englishStories[0]!;
    }
  }

  static const Map<int, (String, String, String)> _englishStories = {
    0: (
      'You control the effort you put in today, never the final score or other people’s reactions. When you stop worrying about the outcome, all your energy goes into doing great work.',
      'Before a national championship, a young archer noticed her hands shaking every time she looked at the scoreboard. Her coach quietly turned the scoreboard off and said, "Your job ends the moment the arrow leaves the bow. Where the wind carries it is not your burden." Freed from watching the points, her breathing slowed, her aim steadied, and she shot the cleanest round of her life.',
      'Give 100% to the step right in front of you, and let go of stressing over the result.',
    ),
    1: (
      'Good days and hard days both come and go like changing weather. Neither lasts forever, so don’t let a temporary wave shake your inner peace.',
      'An old mountain farmer never panicked during freezing winter storms and never bragged during golden spring harvests. When his grandson asked how he stayed so steady, the farmer pointed to the valley clouds: "If I fought January for being cold, I would exhaust myself before April arrived. Dress warmly, keep walking, and let the season pass."',
      'Treat today’s stress like passing weather. Acknowledge it calmly without letting it define you.',
    ),
    2: (
      'Your deepest self is stronger and more permanent than any changing circumstance, age, or setback. External stages change, while your core awareness stays whole.',
      'A little girl cried when her favorite childhood coat finally tore at the seams. Her grandmother smiled, wrapped a warm new shawl around her shoulders, and asked, "Did you disappear when the old coat wore out?" The girl laughed and shook her head. In the same way, life changes roles, seasons, and bodies, while the light within remains untouched.',
      'Remember that you are bigger than any temporary loss or life transition.',
    ),
    3: (
      'True strength is inner balance: not getting carried away when people praise you, and not collapsing when things go wrong.',
      'During a coastal storm, a teenager watched choppy waves crash noisily against the pier and asked an old diver if the whole ocean was angry. The diver shook his head: "Only the top ten feet are thrashing. Dive thirty feet down, and the water is completely still." A wise mind lives in those calm depths even when the surface gets noisy.',
      'Pause for one deep breath before reacting to praise, criticism, or sudden news today.',
    ),
    4: (
      'Obsessing over what we don’t have quietly turns into frustration, anger, and poor judgment. Catching the spark early keeps your mind clear.',
      'A camper dropped a tiny glowing ember onto dry grass and thought, "It’s too small to matter." Two minutes later, the breeze fanned it into a blaze that took buckets of water to put out. One cup of water at the first second would have been effortless. Our cravings and irritations work the exact same way.',
      'Notice frustration in its first ten seconds today, and pause before a small spark turns into anger.',
    ),
    5: (
      'Your mind can be your greatest ally or your loudest critic. You don’t tame a restless mind by fighting it angrily; you train it gently, one calm return at a time.',
      'A boy tried to keep a clay oil lamp lit on an open balcony, getting frustrated every time the wind blew it out. His mother moved the lamp inside a clear glass lantern: "You don’t need to stop the wind outside, just shelter the flame." Quiet daily habits build that glass shelter around your attention.',
      'When your mind wanders or spirals today, bring it back gently without judging yourself.',
    ),
    6: (
      'People, especially younger eyes watching us, rarely learn from lectures. They naturally copy how we actually behave under pressure.',
      'A father kept telling his children to put down their phones and read, yet spent every evening scrolling at the dinner table. One week he stopped lecturing, silenced his phone, and opened a book in the living room. Within three days, his fifteen-year-old quietly sat beside him with a book of her own.',
      'Live out one calm habit today that you wish to see in the people around you.',
    ),
    7: (
      'It is far healthier to walk your own honest path imperfectly than to live a fake copy of someone else’s life.',
      'A gifted village potter felt insecure watching a celebrated court violinist receive loud applause, so he abandoned his wheel to imitate the musician and became miserable. One rainy evening he returned to his clay and shaped a simple water pitcher that cooled a thirsty traveler. Looking at his hands, he felt an unmistakable peace no borrowed applause could ever give.',
      'Focus on your own strengths today instead of comparing your chapter to someone else’s.',
    ),
    8: (
      'Sincerity matters infinitely more than size or status. Even the smallest act done with genuine love and gratitude carries immense beauty.',
      'At a grand celebration where wealthy guests arrived with expensive hampers, a shy seven-year-old brought a single hand-picked tulsi leaf and a cup of clean water for her grandfather. Years later, none of the expensive boxes were remembered, only the warmth in that child’s eyes as she offered what she truly had.',
      'Do one small, ordinary gesture today with complete sincerity and warmth.',
    ),
    9: (
      'Once you have done your honest best, release the heavy weight of fear and overthinking. Trusting life brings instant lightness to the heart.',
      'A weary passenger boarded a train, sat down, yet kept his heavy suitcase balanced on his own head for an hour. The conductor gently tapped his shoulder: "Friend, the train is already carrying both you and your luggage. You can set the bag down." Often we keep carrying worries long after we have already done everything we can.',
      'Do what is yours to do honestly today, then set the mental suitcase down.',
    ),
    10: (
      'Every choice we make, from how we speak and eat to how we work and rest, feeds either calm clarity, restless rush, or heavy sluggishness.',
      'A craftsman had three lamps on his workbench: one burned clean oil with a steady bright glow, one sputtered wildly with sparks, and one smoked so heavily it darkened the room. Whenever his work felt chaotic, he didn’t blame the tools; he simply checked which lamp he was feeding.',
      'Choose one small habit today, such as a calm meal, kind words, or tidy focus, that feeds clarity.',
    ),
    11: (
      'Feeling overwhelmed before a difficult responsibility doesn’t make you weak. Admitting your confusion honestly is where real wisdom begins.',
      'On the morning of his first major surgery, a young resident froze outside the operating theater, afraid of making a mistake. Instead of pretending to be fearless, he spoke honestly to the senior surgeon beside him. That honest pause steadied his hands and opened the door to mentorship.',
      'When you feel stuck, trade silent panic for honest reflection and clear guidance.',
    ),
    12: (
      'Work becomes light and joyful when we treat it as a contribution to others rather than just "What do I get out of this?"',
      'An eighty-year-old woman spent an afternoon planting mango saplings along her lane. A neighbor asked, "You won’t be here in ten years when these bear fruit, so why bother?" She smiled: "All my life I ate mangoes from trees planted by people I never met. Today is simply my turn to say thank you."',
      'Approach one task today as a quiet gift to someone else rather than a chore.',
    ),
    13: (
      'Real knowledge isn’t memorizing big words. It is clear vision that clears away self-doubt and helps you see people with kindness.',
      'A boy thought the mountain across his window had turned dull and gray, until his grandfather handed him a cloth to wipe the dusty glass. Nothing outside needed fixing; once the window was clean, the sunlit peaks were brilliant. Wisdom simply cleans the lens we look through.',
      'Before judging a tough situation today, clean your mental lens with a moment of stillness.',
    ),
    14: (
      'Behind every different person, talent, and miracle of nature runs one shared thread of life connecting everything together.',
      'A jeweler held up a necklace of twenty different gemstones (ruby, emerald, pearl, and amber) and asked his apprentice what kept them from scattering across the floor. "The single cotton thread hidden inside them all," the apprentice realized. Seeing that shared thread turns arrogance into respect.',
      'Look for the shared humanity connecting you with everyone you meet today.',
    ),
    15: (
      'Who we are in life’s biggest moments is built quietly by what we return our thoughts to every ordinary day.',
      'When a sudden blackout plunged a concert hall into pitch darkness, a blindfolded-practice pianist kept playing the melody without missing a single note. Asked how she didn’t panic, she said, "In the dark, your fingers only know what you practiced every quiet morning."',
      'Spend two quiet minutes today nurturing the calm mindset you want under pressure.',
    ),
    16: (
      'Stepping back to see the vastness of the universe shrinks our ego and makes our daily grudges feel wonderfully small.',
      'After an argument at work, an astronomer walked outside and looked up at a clear desert sky filled with millions of stars whose light had traveled for thousands of years. Within seconds, the petty office dispute melted away into quiet awe and humility.',
      'Step back and take the wider view whenever a small irritation tries to consume your day.',
    ),
    17: (
      'Situations, moods, and thoughts move across your life continuously, while the quiet awareness watching them inside you stays steady and free.',
      'In a movie theater, fire, rainstorms, and chases flashed across the white screen. When the film ended and the lights came up, a child touched the screen in surprise: it wasn’t burned by the fire or wet from the rain. Your inner awareness is that untouched screen.',
      'Step back and observe stressful thoughts like scenes passing on a screen.',
    ),
    18: (
      'Fearless honesty, humility, and kindness build lasting strength, whereas pride and harshness eventually break under their own weight.',
      'When a fierce monsoon wind swept through a valley, a proud, rigid dry tree snapped in half, while the flexible green bamboo bent gracefully and stood tall the next morning. Gentle humility is never weakness; it is the strongest root a person can have.',
      'Choose calm honesty and gentleness over ego in every conversation today.',
    ),
  };

  static const Map<int, (String, String, String)> _hindiStories = {
    0: (
      'हमारे हाथ में केवल आज की सच्ची मेहनत है, परिणाम या दूसरों की प्रतिक्रिया नहीं। जब फल की चिंता छूट जाती है, तो पूरी ऊर्जा काम को बेहतरीन बनाने में लगती है।',
      'एक युवा तीरंदाज़ प्रतियोगिता में बार-बार स्कोरबोर्ड देखकर घबरा रही थी और उसके हाथ काँप रहे थे। कोच ने स्कोरबोर्ड बंद कर दिया और मुस्कुराकर कहा, "तुम्हारा काम तीर छूटने तक ही है, हवा उसे कहाँ ले जाएगी यह तुम्हारा बोझ नहीं।" अंकों की चिंता हटते ही उसकी साँस शांत हो गई और उसने अपने जीवन का सबसे सटीक निशाना लगाया।',
      'आज अपने सामने के काम में १००% दें और परिणाम की चिंता छोड़ दें।',
    ),
    1: (
      'सुख और दुख दोनों मौसम की तरह आते-जाते हैं। कोई भी स्थिति हमेशा नहीं रहती, इसलिए अस्थायी उतार-चढ़ाव से मन की शांति न खोएँ।',
      'पहाड़ का एक अनुभवी किसान न कड़ाके की सर्दी में घबराता था और न बसंत की फसल पर घमंड करता था। पोते के पूछने पर उसने बादलों की ओर इशारा किया: "अगर मैं जनवरी की ठंड से लड़ने लगूँ तो अप्रैल आने से पहले ही थक जाऊँगा। गर्म कपड़े पहनो, चलते रहो, मौसम अपने आप बदल जाएगा।"',
      'आज की कठिनाई को गुज़रते मौसम की तरह शांत मन से स्वीकार करें।',
    ),
    2: (
      'आपका वास्तविक स्वरूप किसी भी बदलती परिस्थिति, उम्र या कठिनाई से कहीं अधिक स्थायी और अटूट है। बाहरी पड़ाव बदलते हैं, पर भीतर की चेतना सुरक्षित रहती है।',
      'बचपन का पसंदीदा कोट फट जाने पर एक छोटी बच्ची रोने लगी। दादी ने प्यार से उसे नई गर्म शॉल ओढ़ाई और पूछा, "पुराना कोट फटने से क्या तुम गायब हो गईं?" बच्ची हँस पड़ी। ठीक वैसे ही जीवन में अवस्थाएँ बदलती हैं, पर भीतर की आत्मा अजर-अमर रहती है।',
      'याद रखें कि आप किसी भी अस्थायी बदलाव या नुकसान से कहीं बड़े हैं।',
    ),
    3: (
      'सच्ची शक्ति मन के संतुलन में है, न प्रशंसा में अहंकार से फूलना और न कठिनाई में टूटना।',
      'तूफ़ान के समय किनारे पर उफनती लहरें देखकर एक किशोर ने गोताखोर से पूछा, "क्या पूरा समुद्र इतना ही अशांत है?" गोताखोर बोला, "शोर केवल ऊपर की लहरों में है; तीस फुट नीचे उतरो तो पानी बिल्कुल शांत है।" समझदार इंसान उसी गहरी शांति में जीता है।',
      'आज किसी भी प्रशंसा या आलोचना पर प्रतिक्रिया देने से पहले एक गहरी साँस लें।',
    ),
    4: (
      'किसी इच्छा या तुलना को बार-बार मन में घुमाने से ही चिड़चिड़ापन और क्रोध पैदा होता है। चिंगारी को शुरू में ही पहचान लेना बुद्धिमानी है।',
      'सूखी घास पर गिरी एक छोटी-सी चिंगारी को यात्री ने मामूली समझकर छोड़ दिया। दो मिनट में हवा ने उसे बड़ी आग बना दिया जिसे बुझाने में बाल्टियों पानी लगा, जबकि पहले सेकंड में एक घूँट पानी काफ़ी था। क्रोध और लालसा भी बिल्कुल ऐसे ही बढ़ते हैं।',
      'आज गुस्से या चिड़चिड़ाहट को शुरुआती दस सेकंड में ही शांत साँस से रोक लें।',
    ),
    5: (
      'मन ही हमारा सबसे अच्छा मित्र है और अनियंत्रित होने पर सबसे बड़ा शत्रु। चंचल मन को डाँटकर नहीं, बल्कि धैर्य और अभ्यास से साधा जाता है।',
      'एक बालक खुली छत पर मिट्टी का दीपक जलाने की कोशिश कर रहा था, पर हवा उसे बार-बार बुझा देती। माँ ने दीपक के चारों ओर काँच की चिमनी रख दी और कहा, "बाहर की हवा को रोकना ज़रूरी नहीं, बस लौ को सुरक्षा दे दो।" रोज़ का थोड़ा-सा शांत अभ्यास मन के लिए वही कवच बनता है।',
      'आज जब भी मन भटके, बिना खुद को कोसे प्यार से उसे वापस वर्तमान में लाएँ।',
    ),
    6: (
      'लोग, विशेषकर बच्चे और युवा, हमारे उपदेशों से नहीं, बल्कि हमारे आचरण को देखकर सीखते हैं।',
      'एक पिता रोज़ बच्चों को मोबाइल छोड़कर किताब पढ़ने की नसीहत देते थे, पर स्वयं रात को फोन देखते रहते थे। एक दिन उन्होंने बोलना बंद किया और शांत बैठकर स्वयं किताब पढ़नी शुरू की। तीन ही दिनों में उनकी पंद्रह वर्षीया बेटी चुपचाप अपनी किताब लेकर उनके पास आ बैठी।',
      'आज वह एक अच्छी आदत स्वयं जीकर दिखाएँ जो आप दूसरों में देखना चाहते हैं।',
    ),
    7: (
      'दूसरों की नकल करके नकली जीवन जीने से कहीं बेहतर है कि हम अपनी स्वाभाविक राह पर ईमानदारी से चलें।',
      'गाँव का एक कुशल कुम्हार दरबार के संगीतकार की तालियाँ देखकर अपनी चाक छोड़कर उसकी नकल करने लगा और दुखी हो गया। एक शाम वह वापस अपनी मिट्टी के पास लौटा और एक सुंदर घड़ा बनाया जिससे प्यासे राहगीर को शीतल जल मिला। उस क्षण उसे जो सुकून मिला वह उधार की तालियों में कभी नहीं था।',
      'आज दूसरों से तुलना छोड़कर अपनी स्वाभाविक क्षमता पर भरोसा करें।',
    ),
    8: (
      'दिखावे या बड़ी वस्तु से ज़्यादा भावना की सच्चाई मायने रखती है। प्रेम और कृतज्ञता से किया गया छोटा-सा काम भी अमूल्य होता है।',
      'एक बड़े उत्सव में जहाँ सब महँगे उपहार लाए थे, एक नन्हीं बच्ची अपने दादाजी के लिए बगीचे से एक तुलसी का पत्ता और साफ पानी का गिलास लाई। वर्षों बाद किसी को महँगे डिब्बे याद नहीं रहे, पर उस बच्ची की आँखों का निश्छल प्रेम आज भी सबको याद है।',
      'आज कोई एक छोटा-सा काम पूरे दिल और सच्चे स्नेह के साथ करें।',
    ),
    9: (
      'अपनी ओर से ईमानदार प्रयास करने के बाद डर और अधिक सोचने का बोझ उतार दें। ईश्वर और जीवन पर भरोसा मन को तुरंत हल्का कर देता है।',
      'एक यात्री ट्रेन में बैठने के बाद भी अपनी भारी गठरी सिर पर ही रखे रहा। टीटीई ने मुस्कुराकर कहा, "भाई, ट्रेन तुम्हें और तुम्हारे सामान दोनों को ले जा रही है, गठरी नीचे रख दो।" हम भी अक्सर पूरा प्रयास करने के बाद चिंता की गठरी सिर पर उठाए घूमते हैं।',
      'आज अपना कर्तव्य ईमानदारी से निभाएँ और बेवजह की चिंता नीचे रख दें।',
    ),
    10: (
      'हमारे रोज़ के छोटे चुनाव (वाणी, भोजन, काम और विचार) या तो मन में सात्त्विक शांति बढ़ाते हैं, या बेचैनी और आलस्य।',
      'एक कारीगर की मेज़ पर तीन दीये थे: एक शुद्ध तेल से शांत और उजला जलता था, दूसरा चिंगारियाँ उड़ाता था, और तीसरा काला धुआँ फैलाता था। जब भी काम बिगड़ता, वह औज़ारों को दोष देने के बजाय देखता कि वह किस दीये में तेल डाल रहा है।',
      'आज शांत वाणी, सादा आहार या एकाग्र काम का एक सात्त्विक चुनाव करें।',
    ),
    11: (
      'किसी बड़ी ज़िम्मेदारी से पहले मन का घबराना कमज़ोरी नहीं है; अपनी उलझन को ईमानदारी से स्वीकार करना ही समाधान की पहली सीढ़ी है।',
      'अपनी पहली बड़ी सर्जरी से पहले एक युवा डॉक्टर ऑपरेशन कक्ष के बाहर ठिठक गया। झूठा आत्मविश्वास दिखाने के बजाय उसने वरिष्ठ सर्जन से अपनी घबराहट साझा की। उस ईमानदार संवाद ने उसके हाथों को स्थिरता और सही मार्गदर्शन दिया।',
      'उलझन के समय अकेले घबराने के बजाय शांत मन से सही मार्गदर्शन लें।',
    ),
    12: (
      'जब काम को केवल निजी स्वार्थ के बजाय सेवा और योगदान मानकर किया जाता है, तो थकान की जगह आनंद मिलता है।',
      'अस्सी वर्ष की एक दादी गली के किनारे आम के पौधे लगा रही थीं। पड़ोसी ने पूछा, "दस साल बाद जब फल आएँगे तब तो आप शायद न रहें, फिर इतनी मेहनत क्यों?" दादी मुस्कुराईं, "मैंने जीवन भर उन पेड़ों के आम खाए जो अनजान लोगों ने लगाए थे; आज मेरी बारी धन्यवाद कहने की है।"',
      'आज का कोई एक काम बिना स्वार्थ किसी दूसरे की सुविधा के लिए करें।',
    ),
    13: (
      'सच्चा ज्ञान भारी शब्दों को रटना नहीं, बल्कि वह साफ दृष्टि है जो संदेह मिटाकर हर प्राणी के प्रति करुणा जगाती है।',
      'एक बालक को खिड़की से सामने का पहाड़ धुँधला और मटमैला दिख रहा था। दादाजी ने उसे कपड़ा देकर खिड़की का काँच साफ करवाया, बाहर कुछ नहीं बदला था, बस धूल हटते ही धूप में चमकती चोटियाँ साफ दिखने लगीं। ज्ञान हमारे मन के काँच को साफ करता है।',
      'आज किसी परिस्थिति पर राय बनाने से पहले मन के दर्पण को शांत करें।',
    ),
    14: (
      'प्रकृति की हर सुंदरता, हर प्रतिभा और हर जीव के भीतर एक ही अदृश्य जीवन-सूत्र पिरोया हुआ है।',
      'एक जौहरी ने मोती, पन्ना और माणिक की माला दिखाकर शिष्य से पूछा कि इन अलग-अलग रत्नों को बिखरने से किसने रोका है? शिष्य ने ध्यान से देखा: "भीतर छिपे एक ही सूती धागे ने।" उस एक सूत्र को पहचानते ही अहंकार सम्मान में बदल जाता है।',
      'आज मिलने वाले हर व्यक्ति में वही साझा मानवीय प्रकाश देखने का अभ्यास करें।',
    ),
    15: (
      'बड़ी परीक्षा की घड़ी में हमारा मन वैसा ही व्यवहार करता है जैसा अभ्यास हम हर साधारण दिन में करते हैं।',
      'संगीत समारोह के बीच अचानक बिजली चली गई, फिर भी पियानो वादिका ने अँधेरे में बिना एक सुर चूके पूरी धुन बजाई। पूछने पर उसने कहा, "अँधेरे में उँगलियाँ वही बजाती हैं जिसका अभ्यास हर शांत सुबह किया गया हो।"',
      'आज दो मिनट शांत बैठकर उस मानसिक स्थिरता का अभ्यास करें जो आप कठिन समय में चाहते हैं।',
    ),
    16: (
      'सृष्टि की विशालता को याद करते ही हमारा छोटा-सा अहंकार और रोज़ की तुच्छ नाराज़गियाँ अपने आप पिघल जाती हैं।',
      'दफ़्तर की एक बहस से नाराज़ होकर एक खगोलशास्त्री रात को खुले आसमान के नीचे निकला। करोड़ों तारों की अनंत रोशनी देखते ही कुछ ही पलों में उसकी छोटी-सी शिकायत विनम्रता और कृतज्ञता में बदल गई।',
      'जब कोई छोटी बात मन को बड़ा बोझ लगे, तो जीवन के विशाल परिदृश्य को याद करें।',
    ),
    17: (
      'परिस्थितियाँ और विचार आते-जाते रहते हैं, पर भीतर उन्हें शांति से देखने वाली आपकी चेतना हमेशा स्वतंत्र और सुरक्षित रहती है।',
      'सिनेमाघर के पर्दे पर कभी आग दिखी तो कभी भारी बारिश। फिल्म खत्म होने पर एक बच्चे ने पर्दे को छूकर देखा, पर्दा न जला था और न भीगा था। आपके भीतर का साक्षी भाव भी ठीक वैसा ही अछूता पर्दा है।',
      'आज तनावपूर्ण विचारों से उलझने के बजाय उन्हें पर्दे पर गुज़रते दृश्यों की तरह देखें।',
    ),
    18: (
      'सच्चाई, विनम्रता और करुणा स्थायी शक्ति देती हैं, जबकि घमंड और कठोरता अंततः अपने ही भार से टूट जाते हैं।',
      'तेज़ तूफ़ान आने पर घाटी का अकड़ा हुआ सूखा पेड़ बीच से टूट गया, जबकि विनम्र हरा बाँस हवा के साथ झुका और अगली सुबह फिर सीधा खड़ा मुस्कुरा रहा था। विनम्रता कमज़ोरी नहीं, सबसे गहरी मज़बूती है।',
      'आज हर बातचीत में अहंकार के बजाय विनम्रता और सच्चाई चुनें।',
    ),
  };

  static const Map<int, (String, String, String)> _spanishStories = {
    0: (
      'Tú controlas el esfuerzo sincero que pones hoy, nunca el marcador final ni la reacción de los demás. Al soltar la ansiedad por el resultado, toda tu energía fluye hacia hacer bien tu tarea.',
      'Antes de una final nacional, a una joven arquera le temblaban las manos cada vez que miraba el marcador. Su entrenador apagó la pantalla y le dijo: "Tu trabajo termina en el instante en que la flecha deja el arco; adónde la lleve el viento ya no es tu carga." Libre de contar puntos, respiró hondo y lanzó la ronda más limpia de su vida.',
      'Entrega tu 100% al paso que tienes frente a ti hoy y suelta la ansiedad por el resultado.',
    ),
    1: (
      'Los días fáciles y los días difíciles llegan y pasan como las estaciones del año. Ninguno dura para siempre; no permitas que una ola pasajera robe tu calma.',
      'Un viejo agricultor de montaña nunca entraba en pánico en las heladas de enero ni presumía en la cosecha de abril. Cuando su nieto le preguntó su secreto, señaló las nubes del valle: "Si me peleara con el invierno por ser frío, me agotaría antes de la primavera. Abrígate, sigue caminando y deja que la estación pase."',
      'Mira el estrés de hoy como clima pasajero: obsérvalo con calma sin dejar que te defina.',
    ),
    2: (
      'Tu esencia interior es mucho más firme y duradera que cualquier etapa, cambio o pérdida externa. Los escenarios cambian, pero tu luz consciente permanece intacta.',
      'Una niña lloraba porque su abrigo favorito de la infancia se había roto. Su abuela la envolvió con un chal nuevo y le preguntó con ternura: "¿Acaso desapareciste tú cuando se gastó el abrigo viejo?" La niña sonrió. Del mismo modo, las etapas cambian, pero el ser interior sigue completo.',
      'Recuerda hoy que eres mucho más grande que cualquier cambio o tropiezo temporal.',
    ),
    3: (
      'La verdadera fortaleza es el equilibrio interior: no perder el suelo con los elogios ni derrumbarse ante las dificultades.',
      'Durante una tormenta costera, un joven vio las olas golpear el muelle y preguntó a un buzo veterano si todo el océano estaba furioso. El buzo respondió: "Solo los primeros tres metros se agitan; a diez metros de profundidad el agua está en total silencio." Una mente sabia habita en esa calma profunda.',
      'Toma una respiración lenta antes de reaccionar ante un elogio o una crítica hoy.',
    ),
    4: (
      'Dar vueltas sin freno a un deseo o comparación enciende poco a poco la frustración y la ira. Apagar la chispa a tiempo protege tu claridad.',
      'Un excursionista dejó caer una diminuta brasa sobre pasto seco pensando que era inofensiva. En dos minutos el viento levantó un fuego enorme, cuando en el primer segundo habría bastado medio vaso de agua. Así exactamente crecen el enojo y la obsesión.',
      'Detecta la irritación en sus primeros diez segundos hoy y cálmala antes de que crezca.',
    ),
    5: (
      'Tu mente puede ser tu mejor amiga o tu crítica más dura. No se entrena peleando con ella, sino devolviéndola al presente con paciencia una y otra vez.',
      'Un niño intentaba mantener encendida una vela en un balcón ventoso y se frustraba cada vez que se apagaba. Su madre colocó un farol de cristal alrededor de la llama: "No necesitas detener el viento del mundo, solo proteger tu luz." Los hábitos tranquilos son ese cristal protector.',
      'Cuando tu mente se disperse hoy, tráela de vuelta con amabilidad y sin juzgarte.',
    ),
    6: (
      'Las personas, especialmente los más jóvenes, rara vez aprenden de sermones; aprenden observando cómo actuamos realmente.',
      'Un padre pedía cada noche a sus hijos que dejaran el teléfono y leyeran, mientras él mismo miraba su pantalla en la cena. Una semana dejó de dar discursos, guardó su móvil y abrió un libro en silencio. Al tercer día, su hija adolescente se sentó a su lado con su propio libro.',
      'Practica hoy en silencio un hábito sereno que desees inspirar en los demás.',
    ),
    7: (
      'Es mucho más sano caminar tu propio camino con autenticidad que vivir imitando la vida de otra persona.',
      'Un talentoso alfarero sintió envidia al ver los aplausos que recibía un violinista, dejó su torno para imitarlo y terminó frustrado. Una tarde volvió a su arcilla y moldeó una vasija que refrescó a un viajero sediento; entonces sintió una paz genuina que ningún aplauso prestado podía darle.',
      'Honra tus propios talentos hoy en lugar de comparar tu camino con el ajeno.',
    ),
    8: (
      'La sinceridad vale infinitamente más que las apariencias. Hasta el gesto más pequeño hecho con amor y gratitud tiene un valor inmenso.',
      'En una gran fiesta llena de regalos costosos, una niña pequeña llevó a su abuelo una simple hoja fresca del jardín y un vaso de agua limpia. Años después nadie recordaba las cajas lujosas, pero todos recordaban la ternura sincera en los ojos de aquella niña.',
      'Haz hoy un gesto sencillo con total presencia, cariño y gratitud.',
    ),
    9: (
      'Después de haber hecho tu mejor esfuerzo honesto, suelta la mochila del miedo y el exceso de control. Confiar devuelve ligereza inmediata al corazón.',
      'Un viajero cansado subió al tren, se sentó en su asiento, pero siguió cargando su pesada maleta sobre los hombros. El revisor le sonrió: "Amigo, el tren ya nos lleva a ti y a tu equipaje; puedes bajar la maleta al suelo." Así seguimos cargando preocupaciones incluso después de haber cumplido nuestra parte.',
      'Haz lo que te corresponde con honestidad hoy y baja al suelo la maleta mental.',
    ),
    10: (
      'Cada elección diaria, como la forma en que hablamos, descansamos y trabajamos, alimenta la claridad serena, la prisa ansiosa o la pesadez.',
      'Un artesano tenía tres lámparas en su taller: una ardía limpia y clara, otra chisporroteaba con agitación y la tercera llenaba el cuarto de humo oscuro. Cuando su día se volvía caótico, no culpaba a sus herramientas: revisaba qué lámpara estaba alimentando.',
      'Elige hoy una acción pequeña, como palabras amables o un enfoque tranquilo, que alimente tu claridad.',
    ),
    11: (
      'Sentirse abrumado ante una decisión difícil no es debilidad; reconocer tu duda con honestidad es el comienzo de la verdadera sabiduría.',
      'Antes de su primera cirugía importante, un médico joven sintió temor frente al quirófano. En vez de fingir arrogancia, compartió su inquietud con su maestro cirujano, cuya guía serena firmó su pulso y su confianza.',
      'Cuando te sientas bloqueado, cambia la angustia silenciosa por reflexión honesta.',
    ),
    12: (
      'El trabajo se vuelve ligero y luminoso cuando lo vivimos como servicio y aporte, no solo pensando en nuestra ganancia.',
      'Una abuela de ochenta años plantaba pequeños árboles de mango en su calle. Un vecino le preguntó por qué trabajaba tanto si tardarían diez años en dar fruto. Ella sonrió: "Toda mi vida disfruté la sombra de árboles que plantaron desconocidos; hoy es mi turno de dar las gracias."',
      'Realiza una tarea de hoy como un regalo silencioso para el bienestar de otros.',
    ),
    13: (
      'La sabiduría real no es acumular teorías, sino limpiar la mirada para ver la vida sin prejuicios ni dudas.',
      'Un niño creía que la montaña frente a su casa estaba gris y apagada, hasta que su abuelo le dio un paño para limpiar el vidrio polvoriento de la ventana. Afuera nada había cambiado; al limpiar el cristal, las cumbres brillaron al sol.',
      'Antes de juzgar un problema hoy, limpia tu ventana interior con un minuto de calma.',
    ),
    14: (
      'Detrás de cada persona, talento y maravilla de la naturaleza existe un mismo hilo invisible de vida que nos une a todos.',
      'Un joyero mostró un collar de distintas piedras preciosas y preguntó a su aprendiz qué impedía que se dispersaran. "El único hilo sencillo que pasa en silencio por el centro de todas", comprendió el joven.',
      'Reconoce hoy ese hilo humano compartido en cada persona con la que cruces palabra.',
    ),
    15: (
      'La calma que mostramos en los momentos decisivos se construye con los pensamientos que cultivamos cada día normal.',
      'Cuando un apagón dejó a oscuras una sala de conciertos, la pianista siguió tocando toda la pieza sin fallar una nota. Al preguntarle cómo mantuvo la serenidad, dijo: "En la oscuridad, tus manos solo recuerdan lo que practicaste cada mañana tranquila."',
      'Dedica dos minutos hoy a practicar la serenidad que deseas tener bajo presión.',
    ),
    16: (
      'Contemplar la inmensidad de la vida disuelve el orgullo y vuelve pequeños nuestros enojos cotidianos.',
      'Tras una discusión tensa en la oficina, un astrónomo salió a mirar el cielo nocturno lleno de millones de estrellas. En pocos segundos, aquel pleito pequeño perdió todo su peso frente a la grandeza del universo.',
      'Toma perspectiva amplia hoy cada vez que un detalle pequeño intente robar tu paz.',
    ),
    17: (
      'Las emociones y problemas pasan como escenas cambiantes, mientras tu conciencia interior que las observa permanece libre y en paz.',
      'En el cine, escenas de fuego y tormenta iluminaban la pantalla blanca. Al encenderse las luces, un niño tocó la tela asombrado: no estaba quemada ni mojada. Tu observador interior es esa pantalla intacta.',
      'Observa hoy los pensamientos tensos como escenas que pasan sin dañarte.',
    ),
    18: (
      'La honestidad, la humildad y la compasión crean raíces firmes, mientras que la arrogancia rígida termina quebrándose.',
      'En una fuerte tormenta, un árbol seco y rígido se partió por la mitad, mientras el bambú verde se inclinó con flexibilidad y amaneció erguido al día siguiente. La humildad amable es la forma más pura de fortaleza.',
      'Elige hoy la amabilidad firme por encima del orgullo en cada conversación.',
    ),
  };

  static const Map<int, (String, String, String)> _gujaratiStories = {
    0: (
      'આપણા હાથમાં ફક્ત આજની પ્રમાણિક મહેનત છે, પરિણામ કે બીજાનો અભિપ્રાય નહીં. ફળની ચિંતા છોડતાં જ બધી શક્તિ કામને શ્રેષ્ઠ બનાવવામાં લાગે છે.',
      'એક યુવાન તીરંદાજ સ્પર્ધામાં વારંવાર સ્કોરબોર્ડ જોઈને ગભરાતી હતી. કોચે સ્કોરબોર્ડ બંધ કરી કહ્યું, "તારું કામ તીર છૂટે ત્યાં સુધી જ છે; પવન તેને ક્યાં લઈ જશે તે તારો ભાર નથી." ગુણની ચિંતા છૂટતાં જ તેનો શ્વાસ શાંત થયો અને તેણે શ્રેષ્ઠ નિશાન લગાવ્યું.',
      'આજે સામે રહેલા કામમાં ૧૦૦% આપો અને પરિણામની ચિંતા છોડી દો.',
    ),
    1: (
      'સુખ અને દુઃખ બંને ઋતુઓની જેમ આવે છે અને જાય છે. કોઈ સ્થિતિ કાયમી નથી, તેથી મનની શાંતિ જાળવી રાખો.',
      'પર્વતનો એક અનુભવી ખેડૂત શિયાળાના તોફાનમાં ગભરાતો નહીં અને વસંતના પાકમાં અભિમાન કરતો નહીં. પૌત્રને તેણે કહ્યું, "જો હું જાન્યુઆરીની ઠંડી સામે લડવા બેસું તો એપ્રિલ આવતા પહેલાં જ થાકી જઈશ. ધીરજ રાખો, ઋતુ આપોઆપ બદલાશે."',
      'આજના તણાવને પસાર થતા હવામાનની જેમ શાંતિથી સ્વીકારો.',
    ),
    2: (
      'તમારું સાચું આંતરિક સ્વરૂપ કોઈપણ બદલાતી પરિસ્થિતિ કે મુશ્કેલી કરતાં વધુ અટલ અને શાશ્વત છે.',
      'બાળપણનો જૂનો કોટ ફાટી જતાં એક નાની બાળકી રડવા લાગી. દાદીએ તેને નવી ગરમ શાલ ઓઢાડી પૂછ્યું, "જૂનો કોટ ઘસાઈ જવાથી શું તું ખોવાઈ ગઈ?" બાળકી હસી પડી. જીવનમાં અવસ્થાઓ બદલાય છે, પણ આત્મા અખંડ રહે છે.',
      'યાદ રાખો કે તમે કોઈપણ ક્ષણિક પરિવર્તન કરતાં ઘણા મોટા છો.',
    ),
    3: (
      'સાચી શક્તિ મનની સમતામાં છે, વખાણથી ફૂલાઈ ન જવું અને મુશ્કેલીમાં ભાંગી ન પડવું.',
      'દરિયાકાંઠે તોફાની મોજાં જોઈ એક કિશોરે મરજીવાને પૂછ્યું, "શું આખો સમુદ્ર આવો જ અશાંત છે?" મરજીવાએ કહ્યું, "તોફાન માત્ર ઉપરની સપાટી પર છે; ત્રીસ ફૂટ નીચે પાણી એકદમ શાંત છે." સમજદાર મન એ ઊંડી શાંતિમાં રહે છે.',
      'આજે વખાણ કે ટીકા પર પ્રતિક્રિયા આપતા પહેલાં એક ઊંડો શ્વાસ લો.',
    ),
    4: (
      'ઈચ્છા અને સરખામણીને મનમાં વારંવાર ઘૂંટવાથી જ ગુસ્સો જન્મે છે. તણખલાને શરૂઆતમાં જ ઓળખી લેવું ડહાપણ છે.',
      'સૂકા ઘાસ પર પડેલા નાનકડા અંગારાને મુસાફરે સામાન્ય ગણી છોડી દીધો. બે મિનિટમાં પવને તેને મોટી આગ બનાવી દીધી, જ્યારે પહેલી સેકન્ડે અડધો પ્યાલો પાણી પૂરતું હતું. ગુસ્સો પણ આમ જ વધે છે.',
      'આજે ગુસ્સા કે અકળામણને પહેલી દસ સેકન્ડમાં જ શાંત શ્વાસથી રોકી લો.',
    ),
    5: (
      'મન જ આપણો શ્રેષ્ઠ મિત્ર છે. ચંચળ મનને ગુસ્સાથી નહીં, પણ ધીરજ અને નિયમિત અભ્યાસથી શાંત કરી શકાય છે.',
      'એક છોકરો ખુલ્લી અગાશીમાં દીવો સળગાવતો હતો પણ પવનથી તે ઓલવાઈ જતો. માતાએ દીવા પર કાચની ચિમની મૂકી કહ્યું, "પવનને રોકવાની જરૂર નથી, બસ જ્યોતને રક્ષણ આપો." રોજની થોડી શાંતિ મનનું એ જ કવચ છે.',
      'આજે મન ભટકે ત્યારે પોતાની જાતને કોસ્યા વિના પ્રેમથી પાછું વર્તમાનમાં લાવો.',
    ),
    6: (
      'લોકો અને બાળકો આપણા ઉપદેશથી નહીં, પણ આપણા રોજિંદા વર્તનને જોઈને શીખે છે.',
      'એક પિતા રોજ બાળકોને ફોન મૂકી પુસ્તક વાંચવાનું કહેતા, પણ પોતે ફોન જોતા રહેતા. એક અઠવાડિયે તેમણે ઉપદેશ બંધ કરી પોતે શાંતિથી પુસ્તક વાંચવાનું શરૂ કર્યું; ત્રીજા જ દિવસે તેમની દીકરી પોતાનું પુસ્તક લઈને પાસે બેસી ગઈ.',
      'તમે બીજામાં જે સારી આદત જોવા માંગો છો તે આજે પોતે જીવી બતાવો.',
    ),
    7: (
      'બીજાની નકલ કરવા કરતાં પોતાનો સાચો અને પ્રમાણિક માર્ગ અપનાવવો હંમેશા વધુ શાંતિ આપે છે.',
      'ગામનો એક કુશળ કુંભાર સંગીતકારની તાળીઓ જોઈ પોતાનો ચાકડો છોડી તેની નકલ કરવા લાગ્યો અને દુઃખી થયો. એક સાંજે તે પાછો માટી પાસે ફર્યો અને સુંદર માટલું ઘડ્યું જેનાથી તરસ્યા મુસાફરને ઠંડું પાણી મળ્યું, ત્યારે તેને સાચો આનંદ મળ્યો.',
      'આજે બીજા સાથે સરખામણી છોડી તમારી પોતાની શક્તિ પર વિશ્વાસ રાખો.',
    ),
    8: (
      'દેખાવ કે મોંઘી વસ્તુ કરતાં ભાવની સાચાઈ મહત્ત્વની છે. પ્રેમથી કરેલું નાનું કામ પણ અમૂલ્ય હોય છે.',
      'મોટા સમારંભમાં જ્યાં સૌ મોંઘી ભેટો લાવ્યા હતા, એક નાની બાળકી દાદાજી માટે બગીચામાંથી તુલસીનું પાન અને ચોખ્ખું પાણી લાવી. વર્ષો પછી મોંઘા બોક્સ કોઈને યાદ ન રહ્યા, પણ બાળકીનો નિર્મળ પ્રેમ સૌના હૃદયમાં રહ્યો.',
      'આજે કોઈ એક નાનું કામ પૂરા પ્રેમ અને કૃતજ્ઞતાથી કરો.',
    ),
    9: (
      'પ્રમાણિક પ્રયત્ન કર્યા પછી ડર અને વધુ પડતા વિચારોનો ભાર ઉતારી દો. શ્રદ્ધા મનને તરત હળવું કરે છે.',
      'એક મુસાફર ટ્રેનમાં બેઠા પછી પણ ભારે પોટલું માથા પર જ મૂકીને બેઠો રહ્યો. ટિકિટ ચેકરે હસીને કહ્યું, "ભાઈ, ટ્રેન તને અને તારા સામાન બંનેને લઈ જાય છે, પોટલું નીચે મૂકી દે." આપણે પણ ઘણીવાર પ્રયત્ન કર્યા પછી ચિંતા માથે ઊંચકી રાખીએ છીએ.',
      'આજે તમારી ફરજ નિષ્ઠાથી બજાવો અને વધારાની ચિંતા નીચે મૂકી દો.',
    ),
    10: ('આપણા રોજિંદા ખોરાક, વાણી અને વિચારો જ મનમાં શાંતિ કે બેચેની નક્કી કરે છે.', 'એક કારીગરના ટેબલ પર ત્રણ દીવા હતા, એક સ્વચ્છ તેલથી શાંત બળતો, બીજો તણખા ઉડાડતો અને ત્રીજો ધુમાડો કરતો. કામ બગડે ત્યારે તે જોતો કે પોતે કયા દીવાને પોષી રહ્યો છે.', 'આજે શાંત વાણી અને એકાગ્રતાથી સાત્ત્વિકતા પસંદ કરો.'),
    11: ('મોટી જવાબદારી પહેલાં મન મૂંઝાય તે સ્વાભાવિક છે; મૂંઝવણનો પ્રમાણિક સ્વીકાર જ સાચા માર્ગદર્શનની શરૂઆત છે.', 'પહેલા મોટા ઓપરેશન પહેલાં એક યુવાન ડૉક્ટર ખચકાઈ ગયો. ખોટો દેખાવ કરવાને બદલે તેણે વરિષ્ઠ ડૉક્ટર પાસેથી માર્ગદર્શન લીધું અને તેનો હાથ સ્થિર થઈ ગયો.', 'મૂંઝવણમાં એકલા ગભરાવાને બદલે શાંત મને યોગ્ય માર્ગદર્શન લો.'),
    12: ('જ્યારે કામ માત્ર સ્વાર્થને બદલે સેવા બની જાય છે ત્યારે થાકને બદલે આનંદ મળે છે.', 'એંસી વર્ષનાં દાદી શેરીમાં આંબાના રોપા વાવતાં હતાં. પાડોશીએ પૂછ્યું ત્યારે દાદી હસ્યાં: "મેં આખી જિંદગી અજાણ્યા લોકોએ વાવેલા આંબાનાં ફળ ખાધાં છે; આજે મારો આભાર માનવાનો વારો છે."', 'આજનું એક કામ બીજાની મદદ માટે નિઃસ્વાર્થ ભાવે કરો.'),
    13: ('સાચું જ્ઞાન મોટા શબ્દો ગોખવામાં નથી, પણ મનનો અરીસો સાફ કરી સૌમાં સારપ જોવામાં છે.', 'બારીના ધૂળવાળા કાચને લીધે બાળકને સામેનો પર્વત ઝાંખો લાગતો હતો. દાદાએ કાચ લૂછાવ્યો કે તરત જ સૂર્યપ્રકાશમાં શિખરો ચમકી ઊઠ્યાં.', 'કોઈ પરિસ્થિતિને દોષ દેતા પહેલાં આજે મનને એક ક્ષણ શાંત કરો.'),
    14: ('દરેક જીવ અને દરેક કળાની પાછળ એક જ અદૃશ્ય જીવન-દોરો પરોવાયેલો છે.', 'ઝવેરીએ અલગ-અલગ રત્નોની માળા બતાવી પૂછ્યું કે આ રત્નોને કોણે જોડી રાખ્યા છે? શિષ્ય સમજ્યો: "અંદર રહેલા એક જ સાદા દોરાએ."', 'આજે મળતી દરેક વ્યક્તિમાં સમાન માનવતા અને આદર જુઓ.'),
    15: ('કસોટીની ક્ષણે આપણું મન એ જ કરે છે જેનો અભ્યાસ આપણે રોજની શાંત ક્ષણોમાં કરીએ છીએ.', 'કોન્સર્ટ હોલમાં અચાનક લાઇટ ગઈ છતાં પિયાનો વાદિકાએ અંધારામાં એક પણ સૂર ચૂક્યા વિના ધૂન પૂરી કરી, કારણ કે તે રોજ સવારે શાંતિથી અભ્યાસ કરતી હતી.', 'આજે બે મિનિટ શાંત બેસી મનની સ્થિરતા કેળવો.'),
    16: ('બ્રહ્માંડની વિશાળતા યાદ કરતાં જ આપણો નાનો અહંકાર અને રોજની ફરિયાદો ઓગળી જાય છે.', 'ઓફિસની ચર્ચાથી અકળાયેલા ખગોળશાસ્ત્રીએ રાત્રે કરોડો તારાઓથી ભરેલું આકાશ જોયું અને પળવારમાં તેનો ગુસ્સો વિનમ્રતામાં બદલાઈ ગયો.', 'નાની વાત મોટી લાગે ત્યારે જીવનના વિશાળ ચિત્રને યાદ કરો.'),
    17: ('પરિસ્થિતિઓ બદલાતી રહે છે, પણ અંદરથી તેને શાંતિથી નિહાળનાર તમારી ચેતના હંમેશા મુક્ત છે.', 'સિનેમાના પડદા પર આગ અને વરસાદનાં દૃશ્યો ચાલ્યાં, પણ ફિલ્મ પૂરી થતાં પડદો ન બળ્યો હતો કે ન ભીંજાયો હતો. તમારો આત્મા એ જ અલિપ્ત પડદો છે.', 'તણાવભર્યા વિચારોને પડદા પર પસાર થતાં દૃશ્યોની જેમ શાંતિથી જુઓ.'),
    18: ('પ્રમાણિકતા અને નમ્રતા કાયમી શક્તિ આપે છે, જ્યારે કઠોર અભિમાન પોતાના જ ભારથી તૂટી જાય છે.', 'વાવાઝોડામાં અક્કડ સૂકું ઝાડ તૂટી ગયું, પણ લીલો વાંસ નમ્રતાથી ઝૂક્યો અને સવારે ફરી અડીખમ ઊભો રહ્યો. નમ્રતા જ સૌથી મોટી તાકાત છે.', 'આજે દરેક વાતચીતમાં અહંકારને બદલે નમ્રતા અને સત્ય પસંદ કરો.'),
  };

  static const Map<int, (String, String, String)> _marathiStories = {
    0: (
      'आपल्या हातात फक्त आजचे प्रामाणिक प्रयत्न आहेत, अंतिम निकाल नाही. फळाची चिंता सोडली की सर्व शक्ती काम उत्कृष्ट करण्यात लागते.',
      'एका राष्ट्रीय स्पर्धेत तरुण तिरंदाज मुलगी पुन्हा पुन्हा स्कोअरबोर्ड पाहून घाबरत होती. प्रशिक्षकाने स्कोअरबोर्ड बंद केला आणि सांगितले, "तुझे काम बाण सुटेपर्यंतच आहे; वारा त्याला कुठे नेईल हे तुझे ओझे नाही." गुणांची चिंता मिटताच तिचा श्वास शांत झाला आणि तिने सर्वोत्तम अचूक बाण सोडला.',
      'आज समोरच्या कामात १००% द्या आणि निकालाची काळजी सोडून द्या.',
    ),
    1: ('सुख आणि दुःख ऋतूंप्रमाणे येतात आणि जातात; कोणतीही परिस्थिती कायम राहत नाही.', 'डोंगरावरील एक अनुभवी शेतकरी हिवाळ्यात घाबरत नसे आणि वसंतात गर्व करत नसे. तो नातवाला म्हणाला, "थंडीशी भांडत बसलो तर वसंत येण्याआधीच थकून जाईन; शांतपणे चालत राहा, ऋतू नक्की बदलेल."', 'आजचा ताण जाणाऱ्या ढगांसारखा शांतपणे स्वीकारून पुढे चला.'),
    2: ('तुमचे खरे अंतरंग कोणत्याही बदलत्या परिस्थितीपेक्षा अधिक शाश्वत आणि अभंग आहे.', 'लहानपणीचा आवडता कोट फाटल्यावर एक चिमुरडी रडू लागली. आजीने तिला नवीन उबदार शाल पांघरली आणि विचारले, "जुना कोट फाटल्याने तू नाहीशी झालीस का?" मुलगी हसली. तसेच बाह्य टप्पे बदलतात, पण आत्मा अखंड राहतो.', 'लक्षात ठेवा, तुम्ही कोणत्याही तात्पुरत्या बदलापेक्षा खूप मोठे आहात.'),
    3: ('खरे सामर्थ्य मनाच्या समतेत आहे, स्तुतीने हुरळून न जाणे आणि संकटात खचून न जाणे.', 'वादळात किनाऱ्यावर आदळणाऱ्या लाटा पाहून एका मुलाने पाणबुड्याला विचारले, "संपूर्ण समुद्र असाच खवळलेला असतो का?" पाणबुड्या म्हणाला, "गोंगाट फक्त पृष्ठभागावर आहे; तीस फूट खाली पाणी पूर्ण शांत आहे."', 'आज स्तुती किंवा टीकेवर प्रतिक्रिया देण्यापूर्वी एक दीर्घ श्वास घ्या.'),
    4: ('तुलना आणि हव्यासाचा सतत विचार केल्यानेच चिडचिड व राग निर्माण होतो.', 'वाळलेल्या गवतावर पडलेली लहानशी ठिणगी प्रवाशाने दुर्लक्षित केली आणि दोन मिनिटांत वाऱ्याने तिचा मोठा वणवा केला, पहिल्या सेकंदाला घोटभर पाणी पुरेसे होते. रागही असाच वाढतो.', 'आज रागाची पहिली ठिणगी दहा सेकंदांतच शांत श्वासाने विझवा.'),
    5: ('मन हाच आपला सर्वोत्तम मित्र आहे; चंचल मनाला रागाने नव्हे तर संयम आणि सरावाने शांत करता येते.', 'उघड्या गच्चीवर पणती लावताना वाऱ्याने ती विझत होती. आईने पणतीभोवती काचेची चिमणी ठेवली: "वाऱ्याला थांबवण्याची गरज नाही, फक्त ज्योतीला आधार द्या." रोजची थोडी शांतता मनाचे तेच कवच आहे.', 'आज मन भटकले तर स्वतःला दोष न देता प्रेमाने परत वर्तमानात आणा.'),
    6: ('मुले आणि समाज आपल्या उपदेशातून नव्हे, तर आपल्या प्रत्यक्ष वागण्यातून शिकतात.', 'वडील मुलांना मोबाईल ठेवून पुस्तक वाचायला सांगायचे पण स्वतः स्क्रीन पाहत बसायचे. एका आठवड्यात त्यांनी उपदेश थांबवून स्वतः शांतपणे पुस्तक उघडले; तिसऱ्याच दिवशी मुलगी स्वतःचे पुस्तक घेऊन शेजारी येऊन बसली.', 'इतरांमध्ये जी चांगली सवय पाहायची आहे ती आज स्वतः आचरणात आणा.'),
    7: ('इतरांची नक्कल करण्यापेक्षा स्वतःचा प्रामाणिक मार्ग चालणे नेहमीच खरी शांतता देते.', 'गावातील कुशल कुंभार गायकाच्या टाळ्या पाहून स्वतःचे चाक सोडून त्याची नक्कल करू लागला आणि अस्वस्थ झाला. संध्याकाळी परत मातीकडे वळून त्याने सुंदर माठ घडवला ज्याने तहानलेल्या वाटसरूला गार पाणी मिळाले, तेव्हा त्याला खरे समाधान लाभले.', 'आज इतरांशी तुलना न करता स्वतःच्या नैसर्गिक क्षमतेवर विश्वास ठेवा.'),
    8: ('मोठ्या प्रदर्शनापेक्षा भावनेचा प्रामाणिकपणा महत्त्वाचा असतो; प्रेमाने केलेली लहानशी कृतीही अनमोल ठरते.', 'एका सोहळ्यात सर्वजण महागड्या भेटवस्तू घेऊन आले, पण एका लहान मुलीने आजोबांसाठी तुळशीचे पान आणि स्वच्छ पाणी आणले. वर्षांनंतर महागडे खोके कोणाच्याही लक्षात राहिले नाहीत, पण तिचे निर्मळ प्रेम सर्वांच्या स्मरणात राहिले.', 'आज एक लहानशी कृती संपूर्ण मनाने आणि कृतज्ञतेने करा.'),
    9: ('प्रामाणिक प्रयत्न केल्यानंतर भीती आणि अतिविचारांचे ओझे खाली ठेवा; विश्वासाने मन लगेच हलके होते.', 'एक प्रवासी रेल्वेत बसल्यावरही जड गाठोडे डोक्यावरच घेऊन बसला होता. तिकीट तपासनीस हसून म्हणाला, "मित्रा, गाडी तुला आणि तुझ्या सामानाला दोघांनाही नेत आहे, गाठोडे खाली ठेव."', 'आज तुमचे कर्तव्य प्रामाणिकपणे करा आणि काळजीचे गाठोडे खाली ठेवा.'),
    10: ('आपले रोजचे बोलणे, आहार आणि सवयी मनात शांतता किंवा अस्वस्थता निर्माण करतात.', 'कारागिराच्या टेबलावर तीन दिवे होते, एक स्वच्छ व शांत जळणारा, दुसरा ठिणग्या उडवणारा आणि तिसरा धूर करणारा. काम बिघडले की तो आपण कोणता दिवा पेटवत आहोत ते पाहायचा.', 'आज शांत शब्द आणि एकाग्र कामाची सात्त्विक निवड करा.'),
    11: ('मोठ्या जबाबदारीपूर्वी मन गोंधळणे नैसर्गिक आहे; आपला गोंधळ प्रामाणिकपणे मान्य करणे हीच शहाणपणाची सुरुवात आहे.', 'पहिल्या मोठ्या शस्त्रक्रियेपूर्वी तरुण डॉक्टरने खोटा आव न आणता वरिष्ठ डॉक्टरांना आपली भीती सांगितली आणि त्यांच्या शांत मार्गदर्शनाने त्याचे हात स्थिर झाले.', 'अडचणीत एकटे घाबरण्यापेक्षा शांत मनाने योग्य मार्गदर्शन घ्या.'),
    12: ('जेव्हा काम केवळ स्वार्थाऐवजी सेवेच्या भावनेने केले जाते तेव्हा थकव्याऐवजी आनंद मिळतो.', 'ऐंशी वर्षांच्या आजी रस्त्याकडेला आंब्याची रोपे लावत होत्या. शेजाऱ्याने विचारताच त्या हसून म्हणाल्या, "आयुष्यभर अनोळखी लोकांनी लावलेल्या झाडांची फळे खाल्ली; आज आभार मानण्याची माझी वेळ आहे."', 'आजचे एक काम दुसऱ्याच्या मदतीसाठी निःस्वार्थ भावनेने करा.'),
    13: ('खरे ज्ञान म्हणजे मोठे शब्द पाठ करणे नव्हे, तर मनाचा आरसा स्वच्छ करून सर्वांकडे करुणेने पाहणे.', 'खिडकीच्या धुळीमुळे मुलाला समोरचा डोंगर मळकट दिसत होता; आजोबांनी काच पुसायला लावताच उन्हात चमकणारी शिखरे स्पष्ट दिसू लागली.', 'परिस्थितीला दोष देण्यापूर्वी आज मनाची काच शांततेने स्वच्छ करा.'),
    14: ('प्रत्येक व्यक्ती आणि निसर्गाच्या प्रत्येक चमत्कारामागे एकच अदृश्य जीवन-धागा गुंफलेला आहे.', 'सोनाराने वेगवेगळ्या रत्नांचा हार दाखवून विचारले की यांना एकत्र कोणी धरून ठेवले आहे? शिष्याला समजले: "आत दडलेल्या एकाच साध्या धाग्याने."', 'आज भेटणाऱ्या प्रत्येक व्यक्तीमध्ये तोच समान मानवी प्रकाश पाहा.'),
    15: ('कसोटीच्या क्षणी आपले मन तसेच वागते जसा सराव आपण रोजच्या शांत दिवसांत करतो.', 'मैफलीत अचानक वीज गेल्यावरही वादकाने अंधारात एकही सूर न चुकता धून पूर्ण केली, कारण तिने रोज सकाळी शांतपणे तो सराव केला होता.', 'आज दोन मिनिटे शांत बसून मानसिक स्थिरतेचा सराव करा.'),
    16: ('विश्वाची विशालता आठवताच आपला छोटा अहंकार आणि किरकोळ तक्रारी सहज विरून जातात.', 'कार्यालयातील वादानंतर एका खगोलशास्त्रज्ञाने रात्रीचे कोट्यवधी ताऱ्यांचे आकाश पाहिले आणि क्षणात त्याचा राग नम्रतेत बदलला.', 'छोटी गोष्ट मोठी वाटू लागली की जीवनाच्या व्यापक चित्राकडे पाहा.'),
    17: ('परिस्थिती आणि विचार बदलत राहतात, पण आतून त्यांना शांतपणे पाहणारी तुमची जाणीव नेहमी मुक्त असते.', 'चित्रपटगृहाच्या पडद्यावर आग आणि पाऊस दिसला, पण चित्रपट संपल्यावर पडदा जळालाही नव्हता आणि भिजलाही नव्हता. तुमचा आत्मा तोच अलिप्त पडदा आहे.', 'ताणतणावाच्या विचारांना पडद्यावर जाणाऱ्या दृश्यांसारखे शांतपणे पाहा.'),
    18: ('प्रामाणिकपणा आणि नम्रता चिरंतन बळ देतात, तर ताठर गर्व स्वतःच्याच भाराने मोडतो.', 'वादळात ताठ वाळलेले झाड मोडून पडले, पण हिरवा बांबू नम्रतेने वाकला आणि दुसऱ्या दिवशी पुन्हा ताठ उभा राहिला.', 'आज प्रत्येक संवादात अहंकाराऐवजी नम्रता आणि सत्य निवडा.'),
  };

  static const Map<int, (String, String, String)> _sanskritStories = {
    0: (
      'तव हस्ते केवलम् अद्यतनः निष्ठापूर्णः प्रयत्नः अस्ति, न तु फलम्। फलचिन्तां त्यक्त्वा सम्पूर्णशक्तिः उत्तमकार्ये प्रवहति।',
      'स्पर्धायां एका धनुर्धरा पुनः पुनः अङ्कपटलं दृष्ट्वा कम्पते स्म। गुरुः पटलं पिधाय अवदत्: "बाणमोचनपर्यन्तम् एव तव कार्यम्, वायुः तं कुत्र नयति इति तव भारः न।" चिन्तामुक्ता सा शान्तश्वासेन श्रेष्ठं लक्ष्यम् अभेदयत्।',
      'अद्य स्वकर्तव्ये पूर्णं मनोयोगं ददातु, फलचिन्तां च मुञ्चतु।',
    ),
    1: ('सुखदुःखे ऋतुवत् आगच्छतः गच्छतः च; काचित् अपि अवस्था शाश्वती नास्ति।', 'पर्वतकृषकः शीतकाले न बिभेति स्म, वसन्ते च न गर्वं करोति स्म। सः पौत्रम् अवदत्: "शीतेन सह कलहं कृत्वा को लाभः? धैर्येण चलतु, ऋतुः स्वयमेव परिवर्तिष्यते।"', 'अद्यतनं कष्टं गच्छन्तं मेघमिव शान्तमनसा पश्यतु।'),
    2: ('तव वास्तविकं स्वरूपं बाह्यपरिवर्तनेभ्यः अतीतं शाश्वतं च अस्ति।', 'जीर्णवस्त्रे छिन्ने सति बालिका अरोदीत्। पितामही नूतनं प्रावारं दत्त्वा अपृच्छत्: "पुराणवस्त्रनाशेन किं त्वं नष्टा असि?" बालिका अहसत्। एवमेव आत्मा नित्यः तिष्ठति।', 'स्मर्यतां यत् भवान् तात्कालिकपरिवर्तनात् महत्तरः अस्ति।'),
    3: ('प्रशंसायां निन्दायां च मनसः समत्वम् एव वास्तविकं बलम् अस्ति।', 'समुद्रतीरे तरङ्गकोलाहलं दृष्ट्वा युवकः अपृच्छत्। निमज्जकः अवदत्: "क्षोभः केवलम् उपरिभागे अस्ति, गभीरे जले तु सम्पूर्णा शान्तिः विद्यते।" धीरः तस्मिन् गभीरशान्तौ वसति।', 'प्रतिक्रियायाः पूर्वम् अद्य एकं शान्तं दीर्घश्वासं स्वीकरोतु।'),
    4: ('अनियन्त्रिततृष्णायाः एव क्रोधः मोहः च जायेते; आदौ एव स्फुलिङ्गस्य शमनं श्रेयस्करम्।', 'शुष्कतृणे पतितः अल्पः अग्निस्फुलिङ्गः उपेक्षितः सन् महाग्निः अभवत्, यः प्रथमक्षणे जलबिन्दुना एव शाम्यति स्म। क्रोधः अपि तथैव वर्धते।', 'अद्य क्रोधस्य प्रथमक्षणे एव शान्तश्वासेन संयमं करोतु।'),
    5: ('मनः एव मनुष्यस्य श्रेष्ठं मित्रम्; चञ्चलं मनः धैर्येण अभ्यासेन च वशीक्रियते।', 'वायुना पुनः पुनः निर्वापितं दीपं दृष्ट्वा माता काचभाजनं परितः अस्थापयत्: "वायोः रोधः न आवश्यकः, केवलं शिखायाः रक्षणं कार्यम्।"', 'यदा मनः भ्रमति तदा स्नेहेन शान्त्या च वर्तमानं प्रति आनयतु।'),
    6: ('जनाः उपदेशात् न, अपि तु श्रेष्ठजनस्य प्रत्यक्षानुष्ठानं दृष्ट्वा शिक्षन्ते।', 'पिता उपदेशं त्यक्त्वा स्वयं शान्त्या पुस्तकपठनम् आरभत; तृतीये अहनि पुत्री अपि स्वपुस्तकम् आदाय समीपे उपाविशत्।', 'यत् शुभम् आचरणम् अन्येषु इच्छति तत् अद्य स्वयम् आचरतु।'),
    7: ('परधर्मस्य अनुकरणात् स्वकीये सहजमार्गे निष्ठया गमनं परमां शान्तिं ददाति।', 'कुम्भकारः गायकस्य प्रशंसां दृष्ट्वा स्वचक्रं त्यक्त्वा दुःखी अभवत्; पुनः मृत्तिकया घटं निर्माय तृषितपथिकाय शीतलं जलम् अयच्छत् तदा परमानन्दम् अलभत।', 'अन्यैः तुलनां त्यक्त्वा अद्य स्वकीयां सहजशक्तिं विश्वसितु।'),
    8: ('आडम्बरात् भक्त्या स्नेहेन च समर्पितं तुलसीदलमात्रम् अपि अनन्तमूल्यं भवति।', 'महोत्सवे धनिकानां महार्घोपायनानां मध्ये बालिकायाः स्नेहपूर्णं तुलसीदलं शुद्धजलं च सर्वेषां हृदये चिरं न्यवसत्।', 'अद्य एकं लघुकर्म पूर्णस्नेहेन कृतज्ञतया च करोतु।'),
    9: ('निष्ठया स्वकर्तव्यं कृत्वा भयचिन्ताभारं त्यजतु; विश्वासेन हृदयम् अविलम्बं लघु भवति।', 'रेलगाड्यां उपविष्टः अपि यात्री भारं शिरसि एव अधारयत्। निरीक्षकः अवदत्: "मित्र, यानं त्वां भारं च वहति, गठरीम् अधः स्थापयतु।"', 'अद्य स्वकर्तव्यं सम्यक् कृत्वा चिन्ताभारम् अधः स्थापयतु।'),
    10: ('अस्माकं दैनन्दिनवाणी आहारः कर्म च मनसि सत्त्वशान्तिं वा रजस्तमसी वा वर्धयन्ति।', 'शिल्पिनः मञ्चे त्रयः दीपाः आसन्, एकः निर्मलप्रकाशः, द्वितीयः चञ्चलस्फुलिङ्गः, तृतीयः धूमपूर्णः। सः नित्यं निर्मलदीपम् एव अपोषयत्।', 'अद्य मधुरवाणीं एकाग्रकर्म च चित्वा सत्त्वं वर्धयतु।'),
    11: ('महत्कर्तव्यात् पूर्वं संशयः स्वाभाविकः; सरलतया मार्गदर्शनग्रहणम् एव प्रज्ञायाः आरम्भः।', 'प्रथमशस्त्रक्रियायाः पूर्वं युवा चिकित्सकः दम्भं त्यक्त्वा गुरुं स्वसंशयम् अवदत्, तस्य उपदेशेन च स्थिरहस्तः अभवत्।', 'संशये एकाकी मा बिभेतु, शान्तमनसा सन्मार्गं पृच्छतु।'),
    12: ('यदा कर्म स्वार्थं विना सेवाभावेन क्रियते तदा श्रमात् अपि आनन्दः जायते।', 'अशीतिवर्षीया वृद्धा आम्रवृक्षान् अरोपयत्: "अज्ञातजनैः रोपितानां वृक्षाणां फलानि मया भुक्तानि, अद्य मम कृतज्ञतायाः अवसरः।"', 'अद्य एकं कार्यं परहिताय निःस्वार्थभावेन करोतु।'),
    13: ('सत्यज्ञानं शब्दसञ्चयः न, अपि तु मनसः दर्पणशोधनं येन सर्वत्र सत्यं दृश्यते।', 'धूलियुक्तवातायनस्य शोधनमात्रेण बालकः सूर्यप्रकाशितं पर्वतशिखरं स्पष्टम् अपश्यत्।', 'निर्णयात् पूर्वम् अद्य क्षणमात्रं मनः शान्तं निर्मलं च करोतु।'),
    14: ('सर्वेषु जीवेषु प्रतिभासु च एकम् एव अदृश्यं जीवनसूत्रं प्रोतम् अस्ति।', 'विविधरत्नानां मालायाः मध्ये एकम् एव सूक्ष्मं सूत्रं सर्वाणि रत्नानि धारयति इति शिष्यः अबुध्यत।', 'अद्य प्रत्येकस्मिन् जने तम् एव समानं चैतन्यप्रकाशं पश्यतु।'),
    15: ('परीक्षाकाले मनः तदेव स्मरति यत् प्रतिदिनं शान्तकाले अभ्यस्तम्।', 'सहसा दीपनिर्वाणे अपि वादिका अन्धकारे निर्दोषं सङ्गीतम् अवादयत् यतः सा प्रतिप्रभातं शान्तमभ्यासम् अकरोत्।', 'अद्य निमेषद्वयं शान्तोपवेशनेन मनःस्थैर्यम् अभ्यस्यतु।'),
    16: ('विश्वस्य अनन्तविशालतां दृष्ट्वा अस्माकं क्षुद्रो दम्भः कलहः च विलीयते।', 'रात्रौ कोटितारकायुतं गगनं दृष्ट्वा खगोलविदः कार्यालयकलहः क्षणमात्रेण विनम्रतायां परिणतः।', 'क्षुद्रक्लेशे उपस्थिते जीवनस्य विशालदृष्टिं स्मरतु।'),
    17: ('परिस्थितयः चित्रपटदृश्यवत् गच्छन्ति, अन्तस्थः साक्षी तु सदैव अलिप्तः मुक्तः च तिष्ठति।', 'चित्रपटस्य अग्निजलाभ्यां श्वेतपटः न दग्धः न च आर्द्रः अभवत्; तथैव तव अन्तरात्मा निर्लेपः अस्ति।', 'चिन्ताविचारान् चित्रपटदृश्यवत् साक्षीभावेन पश्यतु।'),
    18: ('सत्यं विनम्रता करुणा च शाश्वतबलं ददति, कठोरदम्भः तु स्वभारेण भज्यते।', 'प्रचण्डवाते कठोरः शुष्कवृक्षः अभज्यत, नम्रः हरितवंशः तु अवनम्य प्रातः पुनः सुस्थिरः अतिष्ठत्।', 'अद्य व्यवहारे दर्पं त्यक्त्वा विनम्रतां सत्यं च वृणुताम्।'),
  };

  static const Map<int, (String, String, String)> _tamilStories = {
    0: (
      'இன்று நீங்கள் போடும் நேர்மையான முயற்சி மட்டுமே உங்கள் கையில் உள்ளது, முடிவோ மற்றவர்களின் பாராட்டோ அல்ல. முடிவைப் பற்றிய கவலையை விடும்போது முழு ஆற்றலும் செயலில் குவிகிறது.',
      'தேசிய வில்வித்தை போட்டியில் ஒரு இளம் வீராங்கனை மதிப்பெண் பலகையைப் பார்க்கும்போதெல்லாம் கை நடுங்கினாள். பயிற்சியாளர் பலகையை அணைத்துவிட்டு, "அம்பு வில்லை விட்டுச் செல்லும் வரைதான் உன் வேலை; காற்று அதை எங்கே கொண்டு செல்கிறது என்பது உன் சுமையல்ல" என்றார். கவலை நீங்கியதும் அவள் தன் வாழ்வின் சிறந்த அம்பை எய்தாள்.',
      'இன்று உங்கள் முன் உள்ள செயலில் 100% கவனம் செலுத்துங்கள்; முடிவைப் பற்றிய கவலையை விடுங்கள்.',
    ),
    1: ('இன்பமும் துன்பமும் பருவநிலை போல வந்து போகும்; எதுவும் நிரந்தரமல்ல.', 'மலைக் கிராமத்து விவசாயி குளிர்காலத்தில் பதறவும் மாட்டார், வசந்த கால அறுவடையில் பெருமைப்படவும் மாட்டார். "குளிருடன் சண்டையிட்டால் வசந்தம் வரும் முன்பே சோர்வடைந்து விடுவோம்; பொறுமையாக நடப்போம், பருவம் மாறும்" என்றார்.', 'இன்றைய சவாலை கடந்து செல்லும் மேகம் போல அமைதியாக எதிர்கொள்ளுங்கள்.'),
    2: ('உங்கள் உண்மையான ஆன்மா எந்த வெளிப்புற மாற்றத்தையும் விட நிலையானது மற்றும் அழியாதது.', 'பழைய சட்டை கிழிந்ததும் அழுத சிறுமியிடம் பாட்டி புதிய போர்வையைப் போர்த்தி, "பழைய சட்டை கிழிந்ததால் நீ மறைந்துவிட்டாயா?" என்று கேட்டார்; சிறுமி சிரித்தாள். அதுபோலவே ஆன்மா எப்போதும் முழுமையாக இருக்கிறது.', 'எந்த தற்காலிக மாற்றத்தையும் விட நீங்கள் பெரியவர் என்பதை நினைவில் கொள்ளுங்கள்.'),
    3: ('பாராட்டில் மயங்காமலும் தோல்வியில் துவளாமலும் இருக்கும் மனச் சமநிலையே உண்மையான வலிமை.', 'புயலில் கரையில் மோதும் அலைகளைப் பார்த்த சிறுவனிடம் முத்துக் குளிப்பவர் கூறினார்: "மேற்பரப்பில் மட்டுமே இரைச்சல்; முப்பது அடி ஆழத்தில் கடல் முற்றிலும் அமைதியாக இருக்கிறது."', 'இன்று பாராட்டோ விமர்சனமோ வரும்போது பதிலளிக்கும் முன் ஒரு ஆழ்ந்த மூச்சு விடுங்கள்.'),
    4: ('ஆசையையும் ஒப்பீட்டையும் மனதில் வளர்ப்பதே கோபமாக மாறுகிறது; முதல் தீப்பொறியிலேயே அணைப்பது அறிவுடைமை.', 'காய்ந்த புல்லில் விழுந்த சிறிய தீப்பொறியை பயணி அலட்சியப்படுத்தியதால் இரண்டு நிமிடங்களில் பெருந்தீயானது, முதல் நொடியில் ஒரு கையளவு நீர் போதுமானதாக இருந்திருக்கும்.', 'இன்று கோபம் எழும் முதல் பத்து நொடிகளில் அமைதியான மூச்சால் அதைத் தணியுங்கள்.'),
    5: ('மனம் நமது சிறந்த நண்பன்; அலைபாயும் மனதை கோபத்தால் அல்ல, பொறுமையான பயிற்சியாலேயே பழக்க முடியும்.', 'காற்றில் அணையும் அகல் விளக்கைச் சுற்றி அம்மா கண்ணாடிக் கூண்டு வைத்தார்: "காற்றை நிறுத்த வேண்டியதில்லை, சுடருக்குப் பாதுகாப்பு கொடுத்தால் போதும்."', 'இன்று மனம் சிதறும்போது உங்களைக் குறை கூறாமல் அன்போடு நிகழ்காலத்திற்குக் கொண்டு வாருங்கள்.'),
    6: ('மற்றவர்களும் இளையவர்களும் நமது அறிவுரைகளால் அல்ல, நமது செயலையே பார்த்துக் கற்றுக்கொள்கிறார்கள்.', 'தந்தை அறிவுரை கூறுவதை நிறுத்திவிட்டு இரவில் அமைதியாகப் புத்தகம் படிக்கத் தொடங்கினார்; மூன்றாம் நாளே அவரது மகள் தானாகப் புத்தகத்துடன் அருகில் அமர்ந்தாள்.', 'பிறரிடம் காண விரும்பும் ஒரு நல்ல பழக்கத்தை இன்று நீங்களே வாழ்ந்து காட்டுங்கள்.'),
    7: ('மற்றவரைப் பார்த்து நகலெடுப்பதை விட உங்கள் இயல்பான பாதையில் நேர்மையாக நடப்பதே அமைதி தரும்.', 'பாடகரின் கைத்தட்டலுக்கு ஆசைப்பட்டு சக்கரத்தை விட்ட குயவர் நிம்மதி இழந்தார்; மீண்டும் களிமண்ணால் பானை வனைந்து வழிப்போக்கனின் தாகம் தீர்த்தபோது உண்மையான மகிழ்ச்சி அடைந்தார்.', 'மற்றவரோடு ஒப்பிடாமல் இன்று உங்கள் சொந்தத் திறமையில் நம்பிக்கை வையுங்கள்.'),
    8: ('ஆடம்பரத்தை விட அன்பும் உண்மையான நன்றியுமே உயர்ந்தவை; அன்போடு செய்யும் சிறிய செயலும் விலைமதிப்பற்றது.', 'விலையுயர்ந்த பரிசுகளுக்கு நடுவே சிறுமி தாத்தாவுக்கு அன்போடு கொண்டுவந்த ஒரு துளசி இலையும் தூய நீரும் பல ஆண்டுகள் கழித்தும் எல்லோர் மனதிலும் நின்றது.', 'இன்று ஒரு சிறிய செயலை முழு அன்போடும் மனமாரவும் செய்யுங்கள்.'),
    9: ('நேர்மையான முயற்சிக்குப் பிறகு பயம் மற்றும் அதிக சிந்தனையின் சுமையை இறக்கி வையுங்கள்.', 'ரயிலில் அமர்ந்த பிறகும் மூட்டையைத் தலையிலேயே சுமந்த பயணியிடம் பரிசோதகர் சிரித்துக்கொண்டே, "ரயில் உன்னையும் சுமையையும் சேர்த்தே சுமக்கிறது, மூட்டையைக் கீழே வை" என்றார்.', 'உங்கள் கடமையை நேர்மையாகச் செய்துவிட்டு மனக் கவலையைக் கீழே வையுங்கள்.'),
    10: ('நமது அன்றாட உணவு, பேச்சு, செயல் ஆகியவை மனதில் அமைதியையோ பரபரப்பையோ உருவாக்குகின்றன.', 'தச்சரின் மேசையில் இருந்த மூன்று விளக்குகளில் தூய எண்ணெய் விளக்கு மட்டுமே தெளிவான ஒளி தந்தது; மனம் குழம்பும்போது எதை வளர்க்கிறோம் என்பதைக் கவனிக்க வேண்டும்.', 'இன்று இனிய சொல்லையும் நிதானமான கவனத்தையும் தேர்ந்தெடுங்கள்.'),
    11: ('பெரிய பொறுப்புக்கு முன் தயக்கம் வருவது இயல்பு; அதை நேர்மையாக ஏற்று வழிகாட்டல் பெறுவதே அறிவின் தொடக்கம்.', 'முதல் அறுவை சிகிச்சைக்கு முன் இளம் மருத்துவர் தன் தயக்கத்தை மூத்த மருத்துவரிடம் நேர்மையாகக் கூறி நிதானமும் வழிகாட்டலும் பெற்றார்.', 'குழப்பமான நேரத்தில் தயங்காமல் தெளிவான வழிகாட்டலை நாடுங்கள்.'),
    12: ('சுயநலமின்றி சேவையாகச் செய்யப்படும் செயல் சோர்வை நீக்கி மகிழ்ச்சியைத் தருகிறது.', 'எண்பது வயது பாட்டி மாங்கன்றுகளை நட்டபோது கூறினார்: "முன்பின் தெரியாதவர்கள் நட்ட மரங்களின் பழங்களை நான் உண்டேன்; இன்று நன்றி சொல்ல என் முறை."', 'இன்று ஒரு செயலைப் பிறருக்கு உதவும் அன்பான பரிசாகச் செய்யுங்கள்.'),
    13: ('உண்மையான ஞானம் என்பது மனதின் கண்ணாடியைத் துடைத்து அனைவரையும் தெளிவாகவும் அன்பாகவும் பார்ப்பதே.', 'ஜன்னல் கண்ணாடியின் தூசியைத் துடைத்தவுடன் வெளியே இருந்த மலை சிகரம் சூரிய ஒளியில் பளிச்சென்று தெரிந்தது.', 'ஒரு சூழலை எடைபோடும் முன் ஒரு நிமிடம் மனதை அமைதிப்படுத்துங்கள்.'),
    14: ('ஒவ்வொரு உயிரிலும் திறமையிலும் கண்ணுக்குத் தெரியாத ஒரே உயிர் நூல் இணைந்துள்ளது.', 'பல வண்ண மணிகளைச் சிதறாமல் தாங்கிப் பிடிப்பது உள்ளே இருக்கும் ஒரே எளிய நூல்தான் என்பதைச் சீடன் உணர்ந்தான்.', 'இன்று சந்திக்கும் ஒவ்வொருவரிடமும் அதே மனித நேயத்தைக் காணுங்கள்.'),
    15: ('நெருக்கடியான தருணத்தில் மனம் அமைதியாக இருக்க அன்றாடச் சிறிய பயிற்சியே துணை நிற்கும்.', 'அரங்கில் திடீரென மின்சாரம் துண்டிக்கப்பட்டபோதும் பியானோ கலைஞர் இருட்டில் தவறாமல் வாசித்தார், தினசரி காலைப் பயிற்சியே அதற்குக் காரணம்.', 'இன்று இரண்டு நிமிடம் அமைதியாக அமர்ந்து மன உறுதியைப் பழகுங்கள்.'),
    16: ('பிரபஞ்சத்தின் விரிவை நினைக்கும்போது நமது சிறிய கோபங்களும் அகந்தையும் கரைந்து போகின்றன.', 'அலுவலக வாக்குவாதத்திற்குப் பிறகு இரவு வானின் கோடிக்கணக்கான நட்சத்திரங்களைப் பார்த்த விஞ்ஞானியின் கோபம் நொடியில் பணிவாக மாறியது.', 'சிறிய பிரச்சனை பெரிதாகத் தோன்றும்போது வாழ்வின் பரந்த பார்வையை நினைவு கூருங்கள்.'),
    17: ('சூழ்நிலைகளும் எண்ணங்களும் திரைப்படக் காட்சிகள் போல மாறும்; அதைப் பார்க்கும் உங்கள் உள் உணர்வு எப்போதும் சுதந்திரமானது.', 'திரையில் நெருப்பும் மழையும் ஓடினாலும் வெண்திரை சுடப்படவுமில்லை நனையவுமில்லை; உங்கள் ஆன்மாவும் அப்படியே.', 'அழுத்தமான எண்ணங்களைத் திரையில் கடந்து செல்லும் காட்சிகளாக அமைதியாகக் கவனியுங்கள்.'),
    18: ('நேர்மையும் பணிவும் நிலையான வலிமை தரும்; பிடிவாதமான ஆணவம் தன் சுமையாலேயே உடையும்.', 'புயலில் காய்ந்த மரம் முறிந்தது; வளைந்து கொடுத்த பச்சை மூங்கில் மறுநாள் காலையில் கம்பீரமாக நிமிர்ந்து நின்றது.', 'இன்று ஒவ்வொரு உரையாடலிலும் ஆணவத்திற்குப் பதில் பணிவையும் உண்மையையும் தேர்ந்தெடுங்கள்.'),
  };

  static const Map<int, (String, String, String)> _teluguStories = {
    0: (
      'ఈరోజు మీరు చేసే నిజాయితీ గల ప్రయత్నం మాత్రమే మీ చేతిలో ఉంది, ఫలితం కాదు. ఫలితంపై ఆందోళన వదిలేసినప్పుడు మీ శక్తి అంతా పనిని అద్భుతంగా చేయడంపై కేంద్రీకృతమవుతుంది.',
      'జాతీయ పోటీలో ఒక యువ విలుకాడు స్కోర్‌బోర్డు వైపు చూసినప్పుడల్లా చేతులు వణికేవి. కోచ్ స్కోర్‌బోర్డు ఆపేసి, "బాణం విల్లు విడిచే వరకే నీ పని; గాలి దాన్ని ఎక్కడికి తీసుకెళ్తుందో నీ భారం కాదు" అన్నాడు. ఆందోళన తగ్గగానే అతడు తన జీవితంలోనే అత్యుత్తమ గురి సాధించాడు.',
      'ఈరోజు మీ ముందున్న పనిలో 100% ఇవ్వండి, ఫలితంపై చింతను వదిలేయండి.',
    ),
    1: ('సుఖదుఃఖాలు ఋతువుల లాగా వస్తాయి, పోతాయి; ఏదీ శాశ్వతం కాదు.', 'కొండ గ్రామ రైతు చలికాలంలో కంగారు పడడు, వసంత పంటకు గర్వపడడు. "చలితో పోరాడితే వసంతం వచ్చేలోపే అలసిపోతాం; ఓపికగా నడుద్దాం, కాలం మారుతుంది" అని మనవడికి చెప్పాడు.', 'నేటి ఒత్తిడిని కదిలిపోయే మేఘంలా ప్రశాంతంగా స్వీకరించండి.'),
    2: ('మీ నిజమైన అంతరాత్మ ఏ బయటి మార్పు కన్నా శాశ్వతమైనది మరియు చెక్కుచెదరనిది.', 'చిన్ననాటి కోటు చిరిగిపోయినందుకు ఏడుస్తున్న పాపకు అమ్మమ్మ కొత్త శాలువా కప్పి, "పాత కోటు చిరిగితే నువ్వు మాయమయ్యావా?" అని అడిగింది; పాప నవ్వింది. ఆత్మ కూడా అలాగే శాశ్వతంగా ఉంటుంది.', 'ఏ తాత్కాలిక మార్పు కన్నా మీరు గొప్పవారని గుర్తుంచుకోండి.'),
    3: ('పొగడ్తలకు పొంగిపోకుండా, కష్టాలకు కుంగిపోకుండా ఉండే మనో సమతుల్యతే నిజమైన బలం.', 'తుఫానులో ఒడ్డున అలలను చూసిన బాలుడితో గజఈతగాడు అన్నాడు: "అలజడి పైభాగంలోనే ఉంటుంది; ముప్పై అడుగుల లోతులో సముద్రం పూర్తిగా నిశ్శబ్దంగా ఉంటుంది."', 'ఈరోజు పొగడ్త లేదా విమర్శ ఎదురైనప్పుడు స్పందించే ముందు ఒక లోతైన శ్వాస తీసుకోండి.'),
    4: ('కోరికను, పోలికను మనసులో పదేపదే తిప్పుకోవడమే కోపంగా మారుతుంది; మొదటి నిప్పురవ్వలోనే ఆర్పడం వివేకం.', 'ఎండుగడ్డిపై పడిన చిన్న నిప్పురవ్వను ప్రయాణికుడు నిర్లక్ష్యం చేయడంతో రెండు నిమిషాల్లో పెద్ద మంటగా మారింది, మొదటి క్షణంలో గుక్కెడు నీరు సరిపోయేది.', 'ఈరోజు చిరాకు కలిగిన మొదటి పది సెకన్లలోనే ప్రశాంత శ్వాసతో దాన్ని ఆపండి.'),
    5: ('మనసే మన గొప్ప మిత్రుడు; చంచలమైన మనసును కోపంతో కాదు, ఓర్పుతో కూడిన సాధనతోనే మచ్చిక చేసుకోవచ్చు.', 'గాలికి ఆరిపోతున్న దీపం చుట్టూ తల్లి గాజు చిమ్నీ ఉంచి, "గాలిని ఆపక్కర్లేదు, జ్యోతికి రక్షణ ఇస్తే చాలు" అంది.', 'ఈరోజు మనసు చెదిరినప్పుడు మిమ్మల్ని నిందించుకోకుండా సున్నితంగా వర్తమానంలోకి తీసుకురండి.'),
    6: ('ఇతరులు, ముఖ్యంగా పిల్లలు మన ఉపన్యాసాల కన్నా మన ఆచరణను చూసే నేర్చుకుంటారు.', 'తండ్రి మాటలు ఆపి రాత్రి నిశ్శబ్దంగా పుస్తకం చదవడం మొదలుపెట్టాడు; మూడో రోజే కూతురు తన పుస్తకంతో ఆయన పక్కన కూర్చుంది.', 'ఇతరులలో చూడాలనుకునే ఒక మంచి అలవాటును ఈరోజు మీరే ఆచరించండి.'),
    7: ('ఇతరులను అనుకరించడం కన్నా మీ సహజమైన మార్గంలో నిజాయితీగా నడవడమే నిజమైన శాంతినిస్తుంది.', 'గాయకుడి చప్పట్లు చూసి కుమ్మరి తన సారెను వదిలి దుఃఖపడ్డాడు; తిరిగి మట్టితో కుండ చేసి దాహంతో ఉన్న బాటసరికి చల్లని నీరు ఇచ్చినప్పుడు నిజమైన తృప్తి పొందాడు.', 'ఇతరులతో పోల్చుకోకుండా ఈరోజు మీ సహజ సామర్థ్యంపై నమ్మకం ఉంచండి.'),
    8: ('ఆడంబరం కన్నా మనసులోని ప్రేమ, కృతజ్ఞత గొప్పవి; ప్రేమతో చేసే చిన్న పని కూడా అమూల్యమైనది.', 'ఖరీదైన బహుమతుల మధ్య చిన్నారి తాతయ్య కోసం ప్రేమతో తెచ్చిన తులసి ఆకు, స్వచ్ఛమైన నీరు ఏళ్ల తరబడి అందరి హృదయాల్లో నిలిచిపోయాయి.', 'ఈరోజు ఒక చిన్న పనిని పూర్తి ప్రేమతో, కృతజ్ఞతతో చేయండి.'),
    9: ('నిజాయితీగా ప్రయత్నించిన తర్వాత భయం, అతి ఆలోచనల భారాన్ని దించేయండి; నమ్మకం మనసును తేలికపరుస్తుంది.', 'రైలులో కూర్చున్న తర్వాత కూడా మూటను తలపైనే మోస్తున్న ప్రయాణికుడితో టికెట్ చెకర్ నవ్వుతూ, "రైలు నిన్నూ నీ సామానునూ మోస్తోంది, మూట కింద పెట్టు" అన్నాడు.', 'ఈరోజు మీ కర్తవ్యాన్ని నిజాయితీగా చేసి అనవసర చింతను కింద పెట్టండి.'),
    10: ('మన రోజువారీ మాట, ఆహారం, పనులు మనసులో ప్రశాంతతను లేదా అశాంతిని పెంచుతాయి.', 'శిల్పి బల్లపై ఉన్న మూడు దీపాలలో స్వచ్ఛమైన నూనె దీపం మాత్రమే నిశ్చల కాంతినిచ్చింది.', 'ఈరోజు మృదువైన మాటను, ఏకాగ్రతతో కూడిన పనిని ఎంచుకోండి.'),
    11: ('పెద్ద బాధ్యతకు ముందు సందేహం కలగడం సహజం; దాన్ని నిజాయితీగా ఒప్పుకొని మార్గదర్శకత్వం తీసుకోవడమే వివేకం.', 'మొదటి శస్త్రచికిత్సకు ముందు యువ వైద్యుడు తన భయాన్ని సీనియర్ వైద్యునితో పంచుకొని ప్రశాంతమైన మార్గదర్శకత్వం పొందాడు.', 'సందేహంలో ఒంటరిగా కంగారు పడకుండా ప్రశాంతంగా సరైన సలహా తీసుకోండి.'),
    12: ('స్వార్థం లేకుండా సేవాభావంతో చేసే పని అలసటకు బదులు ఆనందాన్ని ఇస్తుంది.', 'ఎనభై ఏళ్ల బామ్మ మామిడి మొక్కలు నాటుతూ అంది: "తెలియని వారు నాటిన చెట్ల పండ్లు నేను తిన్నాను; ఈరోజు కృతజ్ఞత చెప్పే నా వంతు."', 'ఈరోజు ఒక పనిని ఇతరుల మేలు కోసం నిస్వార్థంగా చేయండి.'),
    13: ('నిజమైన జ్ఞానం అంటే మనసు అద్దాన్ని శుభ్రం చేసుకొని అందరినీ దయతో, స్పష్టతతో చూడటమే.', 'కిటికీ గాజుపై దుమ్ము తుడవగానే బయట ఉన్న పర్వత శిఖరం ఎండలో మెరుస్తూ స్పష్టంగా కనిపించింది.', 'ఒక పరిస్థితిని అంచనా వేసే ముందు ఒక నిమిషం మనసును ప్రశాంతపరచండి.'),
    14: ('ప్రతి జీవిలో, ప్రతి ప్రతిభలో కంటికి కనిపించని ఒకే జీవన దారం అల్లబడి ఉంది.', 'వివిధ రత్నాల దండను చెదరకుండా పట్టి ఉంచింది లోపల ఉన్న ఒకే సాధారణ దారమేనని శిష్యుడు గ్రహించాడు.', 'ఈరోజు కలిసే ప్రతి వ్యక్తిలో అదే ఉమ్మడి మానవత్వాన్ని చూడండి.'),
    15: ('పరీక్షా సమయంలో మనసు ప్రశాంతంగా ఉండాలంటే రోజువారీ చిన్న సాధనే ఆధారం.', 'కచేరీలో హఠాత్తుగా కరెంటు పోయినా పియానో కళాకారిణి చీకటిలో తప్పు లేకుండా వాయించింది, రోజువారీ ఉదయపు సాధనే దానికి కారణం.', 'ఈరోజు రెండు నిమిషాలు నిశ్శబ్దంగా కూర్చొని మనో స్థిరత్వాన్ని సాధన చేయండి.'),
    16: ('విశ్వ వైశాల్యాన్ని తలచుకోగానే మన చిన్న అహంకారం, కోపాలు కరిగిపోతాయి.', 'ఆఫీసు వాదన తర్వాత రాత్రి ఆకాశంలోని కోట్లాది నక్షత్రాలను చూసిన ఖగోళ శాస్త్రవేత్త కోపం క్షణంలో వినయంగా మారింది.', 'చిన్న విషయం పెద్దదిగా అనిపించినప్పుడు జీవిత విశాల దృక్పథాన్ని గుర్తుచేసుకోండి.'),
    17: ('పరిస్థితులు సినిమా దృశ్యాలలా మారుతుంటాయి, కానీ వాటిని గమనించే మీ అంతరంగ చైతన్యం ఎప్పుడూ స్వేచ్ఛగా ఉంటుంది.', 'తెరపై మంటలు, వర్షం కనిపించినా తెల్లని తెర కాలలేదు, తడవలేదు; మీ ఆత్మ కూడా అంతే.', 'ఒత్తిడి ఆలోచనలను తెరపై కదిలే దృశ్యాలలా ప్రశాంతంగా గమనించండి.'),
    18: ('నిజాయితీ, వినయం శాశ్వత బలాన్నిస్తాయి; కఠినమైన అహంకారం తన భారంతోనే విరిగిపోతుంది.', 'తుఫానులో ఎండిన చెట్టు విరిగిపోయింది, కానీ పచ్చని వెదురు వినయంగా వంగి మరుసటి ఉదయం మళ్లీ నిటారుగా నిలిచింది.', 'ఈరోజు ప్రతి సంభాషణలో గర్వానికి బదులు వినయాన్ని, సత్యాన్ని ఎంచుకోండి.'),
  };

  static const Map<int, (String, String, String)> _kannadaStories = {
    0: (
      'ಇಂದು ನೀವು ಹಾಕುವ ಪ್ರಾಮಾಣಿಕ ಪರಿಶ್ರಮ ಮಾತ್ರ ನಿಮ್ಮ ಕೈಯಲ್ಲಿದೆ, ಫಲಿತಾಂಶವಲ್ಲ. ಫಲದ ಚಿಂತೆ ಬಿಟ್ಟಾಗ ನಿಮ್ಮ ಸಂಪೂರ್ಣ ಶಕ್ತಿ ಕೆಲಸವನ್ನು ಶ್ರೇಷ್ಠವಾಗಿಸುವಲ್ಲಿ ಹರಿಯುತ್ತದೆ.',
      'ರಾಷ್ಟ್ರೀಯ ಸ್ಪರ್ಧೆಯಲ್ಲಿ ಯುವ ಬಿಲ್ಲುಗಾರ್ತಿ ಸ್ಕೋರ್‌ಬೋರ್ಡ್ ನೋಡಿದಾಗಲೆಲ್ಲಾ ಕೈ ನಡುಗುತ್ತಿತ್ತು. ತರಬೇತುದಾರರು ಬೋರ್ಡ್ ಆಫ್ ಮಾಡಿ, "ಬಾಣ ಬಿಲ್ಲನ್ನು ಬಿಡುವವರೆಗಷ್ಟೇ ನಿನ್ನ ಕೆಲಸ; ಗಾಳಿ ಅದನ್ನು ಎಲ್ಲಿಗೆ ಒಯ್ಯುತ್ತದೆ ಎಂಬುದು ನಿನ್ನ ಭಾರವಲ್ಲ" ಎಂದರು. ಚಿಂತೆ ಕಳೆದ ತಕ್ಷಣ ಅವಳು ಜೀವನದ ಅತ್ಯುತ್ತಮ ಗುರಿ ಸಾಧಿಸಿದಳು.',
      'ಇಂದು ನಿಮ್ಮ ಮುಂದಿರುವ ಕೆಲಸಕ್ಕೆ 100% ನೀಡಿ ಮತ್ತು ಫಲಿತಾಂಶದ ಆತಂಕವನ್ನು ಬಿಟ್ಟುಬಿಡಿ.',
    ),
    1: ('ಸುಖ ಮತ್ತು ದುಃಖಗಳು ಋತುಗಳಂತೆ ಬರುತ್ತವೆ ಮತ್ತು ಹೋಗುತ್ತವೆ; ಯಾವುದೂ ಶಾಶ್ವತವಲ್ಲ.', 'ಬೆಟ್ಟದ ರೈತ ಚಳಿಗಾಲದಲ್ಲಿ ಹೆದರುತ್ತಿರಲಿಲ್ಲ, ವಸಂತದ ಬೆಳೆಗೆ ಬೀಗುತ್ತಿರಲಿಲ್ಲ. "ಚಳಿಯೊಡನೆ ಜಗಳವಾಡಿದರೆ ವಸಂತ ಬರುವ ಮುನ್ನವೇ ದಣಿದುಹೋಗುತ್ತೇವೆ; ತಾಳ್ಮೆಯಿಂದ ನಡೆಯೋಣ, ಕಾಲ ಬದಲಾಗುತ್ತದೆ" ಎಂದ.', 'ಇಂದಿನ ಒತ್ತಡವನ್ನು ಚಲಿಸುವ ಮೋಡದಂತೆ ಶಾಂತವಾಗಿ ಸ್ವೀಕರಿಸಿ.'),
    2: ('ನಿಮ್ಮ ನಿಜವಾದ ಅಂತರಂಗವು ಯಾವುದೇ ಬಾಹ್ಯ ಬದಲಾವಣೆಗಿಂತ ಶಾಶ್ವತ ಮತ್ತು ಅಚಲವಾಗಿದೆ.', 'ಬಾಲ್ಯದ ಹಳೆಯ ಕೋಟು ಹರಿದಾಗ ಅಳುತ್ತಿದ್ದ ಮಗುವಿಗೆ ಅಜ್ಜಿ ಹೊಸ ಶಾಲು ಹೊದಿಸಿ, "ಹಳೆಯ ಕೋಟು ಹರಿದಿದ್ದರಿಂದ ನೀನು ಮಾಯವಾದೆಯಾ?" ಎಂದು ಕೇಳಿದಾಗ ಮಗು ನಕ್ಕಿತು. ಆತ್ಮವೂ ಹಾಗೆಯೇ ಶಾಶ್ವತ.', 'ಯಾವುದೇ ತಾತ್ಕಾಲಿಕ ಬದಲಾವಣೆಗಿಂತ ನೀವು ದೊಡ್ಡವರು ಎಂಬುದನ್ನು ನೆನಪಿಡಿ.'),
    3: ('ಹೊಗಳಿಕೆಗೆ ಹಿಗ್ಗದೆ, ಕಷ್ಟಕ್ಕೆ ಕುಗ್ಗದೆ ಇರುವ ಮನಸ್ಸಿನ ಸಮತೋಲನವೇ ನಿಜವಾದ ಶಕ್ತಿ.', 'ಚಂಡಮಾರುತದ ಅಲೆಗಳನ್ನು ನೋಡಿದ ಬಾಲಕನಿಗೆ ಮುಳುಗುತಜ್ಞ ಹೇಳಿದ: "ಗದ್ದಲ ಮೇಲ್ಮೈಯಲ್ಲಿ ಮಾತ್ರ; ಮೂವತ್ತು ಅಡಿ ಆಳದಲ್ಲಿ ಸಮುದ್ರ ಸಂಪೂರ್ಣ ಶಾಂತವಾಗಿದೆ."', 'ಇಂದು ಹೊಗಳಿಕೆ ಅಥವಾ ಟೀಕೆಗೆ ಪ್ರತಿಕ್ರಿಯಿಸುವ ಮುನ್ನ ಒಂದು ಆಳವಾದ ಉಸಿರು ತೆಗೆದುಕೊಳ್ಳಿ.'),
    4: ('ಆಸೆ ಮತ್ತು ಹೋಲಿಕೆಯನ್ನು ಮನಸ್ಸಿನಲ್ಲಿ ಬೆಳೆಸುವುದೇ ಕೋಪಕ್ಕೆ ಕಾರಣ; ಮೊದಲ ಕಿಡಿಯಲ್ಲೇ ಆರಿಸುವುದು ಜಾಣತನ.', 'ಒಣ ಹುಲ್ಲಿನ ಮೇಲೆ ಬಿದ್ದ ಸಣ್ಣ ಕಿಡಿಯನ್ನು ಪ್ರಯಾಣಿಕ ನಿರ್ಲಕ್ಷಿಸಿದ್ದರಿಂದ ಎರಡು ನಿಮಿಷಗಳಲ್ಲಿ ದೊಡ್ಡ ಬೆಂಕಿಯಾಯಿತು, ಮೊದಲ ಕ್ಷಣದಲ್ಲಿ ಒಂದು ಗುಟುಕು ನೀರು ಸಾಕಿತ್ತು.', 'ಇಂದು ಕೋಪದ ಮೊದಲ ಹತ್ತು ಸೆಕೆಂಡುಗಳಲ್ಲೇ ಶಾಂತ ಉಸಿರಿನಿಂದ ಅದನ್ನು ತಡೆಯಿರಿ.'),
    5: ('ಮನಸ್ಸೇ ನಮ್ಮ ಶ್ರೇಷ್ಠ ಮಿತ್ರ; ಚಂಚಲ ಮನಸ್ಸನ್ನು ಕೋಪದಿಂದಲ್ಲ, ತಾಳ್ಮೆಯ ಅಭ್ಯಾಸದಿಂದ ಪಳಗಿಸಬಹುದು.', 'ಗಾಳಿಗೆ ಆರುತ್ತಿದ್ದ ದೀಪದ ಸುತ್ತ ತಾಯಿ ಗಾಜಿನ ಚಿಮಣಿ ಇಟ್ಟು, "ಗಾಳಿಯನ್ನು ತಡೆಯಬೇಕಿಲ್ಲ, ಜ್ಯೋತಿಗೆ ರಕ್ಷಣೆ ನೀಡಿದರೆ ಸಾಕು" ಎಂದಳು.', 'ಇಂದು ಮನಸ್ಸು ಅಲೆದಾಡಿದಾಗ ನಿಮ್ಮನ್ನು ದೂಷಿಸದೆ ಪ್ರೀತಿಯಿಂದ ವರ್ತಮಾನಕ್ಕೆ ತನ್ನಿ.'),
    6: ('ಜನರು ಮತ್ತು ಮಕ್ಕಳು ನಮ್ಮ ಉಪದೇಶದಿಂದಲ್ಲ, ನಮ್ಮ ನಡವಳಿಕೆಯನ್ನು ನೋಡಿ ಕಲಿಯುತ್ತಾರೆ.', 'ತಂದೆ ಉಪದೇಶ ನಿಲ್ಲಿಸಿ ರಾತ್ರಿ ಶಾಂತವಾಗಿ ಪುಸ್ತಕ ಓದಲು ಪ್ರಾರಂಭಿಸಿದರು; ಮೂರನೇ ದಿನವೇ ಮಗಳು ತನ್ನ ಪುಸ್ತಕದೊಂದಿಗೆ ಪಕ್ಕದಲ್ಲಿ ಕುಳಿತಳು.', 'ಇತರರಲ್ಲಿ ನೋಡಬಯಸುವ ಒಂದು ಒಳ್ಳೆಯ ಅಭ್ಯಾಸವನ್ನು ಇಂದು ನೀವೇ ಆಚರಿಸಿ.'),
    7: ('ಇತರರನ್ನು ಅನುಕರಿಸುವುದಕ್ಕಿಂತ ನಿಮ್ಮ ಸಹಜ ದಾರಿಯಲ್ಲಿ ಪ್ರಾಮಾಣಿಕವಾಗಿ ನಡೆಯುವುದೇ ನಿಜವಾದ ನೆಮ್ಮದಿ ನೀಡುತ್ತದೆ.', 'ಗಾಯಕನ ಚಪ್ಪಾಳೆ ನೋಡಿ ಚಕ್ರ ಬಿಟ್ಟ ಕುಂಬಾರ ಅಶಾಂತನಾದ; ಮತ್ತೆ ಮಣ್ಣಿನಿಂದ ಮಡಕೆ ಮಾಡಿ ದಾಹದಲ್ಲಿದ್ದ ದಾರಿಹೋಕನಿಗೆ ತಂಪಾದ ನೀರು ನೀಡಿದಾಗ ನಿಜವಾದ ತೃಪ್ತಿ ಪಡೆದ.', 'ಇತರರೊಂದಿಗೆ ಹೋಲಿಸದೆ ಇಂದು ನಿಮ್ಮ ಸ್ವಂತ ಸಾಮರ್ಥ್ಯವನ್ನು ನಂಬಿರಿ.'),
    8: ('ಆಡಂಬರಕ್ಕಿಂತ ಪ್ರೀತಿ ಮತ್ತು ಕೃತಜ್ಞತೆ ದೊಡ್ಡದು; ಪ್ರೀತಿಯಿಂದ ಮಾಡಿದ ಸಣ್ಣ ಕೆಲಸವೂ ಅಮೂಲ್ಯ.', 'ದುಬಾರಿ ಉಡುಗೊರೆಗಳ ನಡುವೆ ಮೊಮ್ಮಗಳು ತಾತನಿಗೆ ಪ್ರೀತಿಯಿಂದ ತಂದ ತುಳಸಿ ಎಲೆ ಮತ್ತು ಶುದ್ಧ ನೀರು ವರ್ಷಗಳ ಕಾಲ ಎಲ್ಲರ ಮನಸ್ಸಿನಲ್ಲಿ ಉಳಿಯಿತು.', 'ಇಂದು ಒಂದು ಸಣ್ಣ ಕೆಲಸವನ್ನು ಪೂರ್ಣ ಪ್ರೀತಿ ಮತ್ತು ಕೃತಜ್ಞತೆಯಿಂದ ಮಾಡಿ.'),
    9: ('ಪ್ರಾಮಾಣಿಕ ಪ್ರಯತ್ನದ ನಂತರ ಭಯ ಮತ್ತು ಅತಿಯಾದ ಚಿಂತೆಯ ಭಾರವನ್ನು ಇಳಿಸಿಬಿಡಿ.', 'ರೈಲಿನಲ್ಲಿ ಕುಳಿತ ನಂತರವೂ ಗಂಟನ್ನು ತಲೆಯ ಮೇಲೆಯೇ ಹೊತ್ತಿದ್ದ ಪ್ರಯಾಣಿಕನಿಗೆ ಟಿಕೆಟ್ ಪರೀಕ್ಷಕ ನಗುತ್ತಾ, "ರೈಲು ನಿನ್ನನ್ನೂ ನಿನ್ನ ಸಾಮಾನನ್ನೂ ಹೊತ್ತೊಯ್ಯುತ್ತಿದೆ, ಗಂಟನ್ನು ಕೆಳಗಿಡು" ಎಂದ.', 'ಇಂದು ನಿಮ್ಮ ಕರ್ತವ್ಯವನ್ನು ಪ್ರಾಮಾಣಿಕವಾಗಿ ಮಾಡಿ ಅನಗತ್ಯ ಚಿಂತೆಯನ್ನು ಕೆಳಗಿಡಿ.'),
    10: ('ನಮ್ಮ ದೈನಂದಿನ ಮಾತು, ಆಹಾರ ಮತ್ತು ಕೆಲಸಗಳು ಮನಸ್ಸಿನಲ್ಲಿ ಶಾಂತಿ ಅಥವಾ ಚಡಪಡಿಕೆಯನ್ನು ಬೆಳೆಸುತ್ತವೆ.', 'ಕುಶಲಕರ್ಮಿಯ ಮೇಜಿನ ಮೇಲಿದ್ದ ಮೂರು ದೀಪಗಳಲ್ಲಿ ಶುದ್ಧ ಎಣ್ಣೆಯ ದೀಪ ಮಾತ್ರ ಸ್ಪಷ್ಟ ಬೆಳಕು ನೀಡುತ್ತಿತ್ತು.', 'ಇಂದು ಮೃದುವಾದ ಮಾತು ಮತ್ತು ಏಕಾಗ್ರ ಕೆಲಸವನ್ನು ಆರಿಸಿಕೊಳ್ಳಿ.'),
    11: ('ದೊಡ್ಡ ಜವಾಬ್ದಾರಿಯ ಮುನ್ನ ಗೊಂದಲ ಸಹಜ; ಅದನ್ನು ಪ್ರಾಮಾಣಿಕವಾಗಿ ಒಪ್ಪಿ ಮಾರ್ಗದರ್ಶನ ಪಡೆಯುವುದೇ ವಿವೇಕ.', 'ಮೊದಲ ಶಸ್ತ್ರಚಿಕಿತ್ಸೆಯ ಮುನ್ನ ಯುವ ವೈದ್ಯ ತನ್ನ ಭಯವನ್ನು ಹಿರಿಯ ವೈದ್ಯರೊಂದಿಗೆ ಹಂಚಿಕೊಂಡು ಶಾಂತ ಮಾರ್ಗದರ್ಶನ ಪಡೆದ.', 'ಗೊಂದಲದಲ್ಲಿ ಒಬ್ಬರೇ ಗಾಬರಿಯಾಗದೆ ಶಾಂತವಾಗಿ ಸರಿಯಾದ ಸಲಹೆ ಪಡೆಯಿರಿ.'),
    12: ('ಸ್ವಾರ್ಥವಿಲ್ಲದೆ ಸೇವಾಭಾವದಿಂದ ಮಾಡುವ ಕೆಲಸ ಆಯಾಸದ ಬದಲು ಆನಂದ ನೀಡುತ್ತದೆ.', 'ಎಂಬತ್ತು ವರ್ಷದ ಅಜ್ಜಿ ಮಾವಿನ ಸಸಿಗಳನ್ನು ನೆಡುತ್ತಾ ಹೇಳಿದಳು: "ಅಪರಿಚಿತರು ನೆಟ್ಟ ಮರಗಳ ಹಣ್ಣುಗಳನ್ನು ನಾನು ತಿಂದೆ; ಇಂದು ಧನ್ಯವಾದ ಹೇಳುವ ನನ್ನ ಸರದಿ."', 'ಇಂದು ಒಂದು ಕೆಲಸವನ್ನು ಇತರರ ಒಳಿತಿಗಾಗಿ ನಿಸ್ವಾರ್ಥವಾಗಿ ಮಾಡಿ.'),
    13: ('ನಿಜವಾದ ಜ್ಞಾನವೆಂದರೆ ಮನಸ್ಸಿನ ಕನ್ನಡಿಯನ್ನು ಸ್ವಚ್ಛಗೊಳಿಸಿ ಎಲ್ಲರನ್ನೂ ಕರುಣೆಯಿಂದ ನೋಡುವುದು.', 'ಕಿಟಕಿಯ ಗಾಜಿನ ಧೂಳು ಒರೆಸಿದ ತಕ್ಷಣ ಹೊರಗಿನ ಪರ್ವತ ಶಿಖರ ಬಿಸಿಲಿನಲ್ಲಿ ಸ್ಪಷ್ಟವಾಗಿ ಹೊಳೆಯಿತು.', 'ಪರಿಸ್ಥಿತಿಯನ್ನು ನಿರ್ಣಯಿಸುವ ಮುನ್ನ ಒಂದು ನಿಮಿಷ ಮನಸ್ಸನ್ನು ಶಾಂತಗೊಳಿಸಿ.'),
    14: ('ಪ್ರತಿ ಜೀವ ಮತ್ತು ಪ್ರತಿಭೆಯ ಹಿಂದೆ ಕಣ್ಣಿಗೆ ಕಾಣದ ಒಂದೇ ಜೀವನದ ದಾರ ಪೋಣಿಸಲ್ಪಟ್ಟಿದೆ.', 'ವಿವಿಧ ರತ್ನಗಳ ಹಾರವನ್ನು ಚದುರದಂತೆ ಹಿಡಿದಿಟ್ಟಿರುವುದು ಒಳಗಿನ ಒಂದೇ ಸರಳ ದಾರವೆಂದು ಶಿಷ್ಯ ಅರಿತುಕೊಂಡ.', 'ಇಂದು ಭೇಟಿಯಾಗುವ ಪ್ರತಿಯೊಬ್ಬರಲ್ಲೂ ಅದೇ ಸಮಾನ ಮಾನವೀಯತೆಯನ್ನು ಕಾಣಿರಿ.'),
    15: ('ಪರೀಕ್ಷೆಯ ಕ್ಷಣದಲ್ಲಿ ಮನಸ್ಸು ಶಾಂತವಾಗಿರಲು ಪ್ರತಿದಿನದ ಸಣ್ಣ ಅಭ್ಯಾಸವೇ ಆಧಾರ.', 'ಸಭಾಂಗಣದಲ್ಲಿ ದಿಢೀರ್ ವಿದ್ಯುತ್ ಹೋದರೂ ಪಿಯಾನೋ ಕಲಾವಿದೆ ಕತ್ತಲಲ್ಲಿ ತಪ್ಪಿಲ್ಲದೆ ನುಡಿಸಿದಳು, ಪ್ರತಿದಿನದ ಮುಂಜಾನೆಯ ಅಭ್ಯಾಸವೇ ಅದಕ್ಕೆ ಕಾರಣ.', 'ಇಂದು ಎರಡು ನಿಮಿಷ ಶಾಂತವಾಗಿ ಕುಳಿತು ಮನಸ್ಸಿನ ಸ್ಥಿರತೆಯನ್ನು ಅಭ್ಯಾಸ ಮಾಡಿ.'),
    16: ('ವಿಶ್ವದ ವಿಶಾಲತೆಯನ್ನು ನೆನೆದಾಗ ನಮ್ಮ ಸಣ್ಣ ಅಹಂಕಾರ ಮತ್ತು ಕೋಪ ಕರಗಿಹೋಗುತ್ತದೆ.', 'ಕಚೇರಿಯ ವಾದದ ನಂತರ ರಾತ್ರಿ ಆಕಾಶದ ಕೋಟ್ಯಂತರ ನಕ್ಷತ್ರಗಳನ್ನು ನೋಡಿದ ಖಗೋಳಶಾಸ್ತ್ರಜ್ಞನ ಕೋಪ ಕ್ಷಣದಲ್ಲಿ ವಿನಯವಾಗಿ ಬದಲಾಯಿತು.', 'ಸಣ್ಣ ವಿಷಯ ದೊಡ್ಡದಾಗಿ ಕಂಡಾಗ ಜೀವನದ ವಿಶಾಲ ದೃಷ್ಟಿಕೋನವನ್ನು ನೆನಪಿಸಿಕೊಳ್ಳಿ.'),
    17: ('ಪರಿಸ್ಥಿತಿಗಳು ಚಲನಚಿತ್ರದ ದೃಶ್ಯಗಳಂತೆ ಬದಲಾಗುತ್ತವೆ, ಆದರೆ ಅದನ್ನು ಗಮನಿಸುವ ನಿಮ್ಮ ಅಂತರಂಗದ ಸಾಕ್ಷಿ ಸದಾ ಮುಕ್ತವಾಗಿದೆ.', 'ಪರದೆಯ ಮೇಲೆ ಬೆಂಕಿ ಮತ್ತು ಮಳೆ ಕಂಡರೂ ಬಿಳಿ ಪರದೆ ಸುಡಲಿಲ್ಲ, ಒದ್ದೆಯಾಗಲಿಲ್ಲ; ನಿಮ್ಮ ಆತ್ಮವೂ ಹಾಗೆಯೇ.', 'ಒತ್ತಡದ ಆಲೋಚನೆಗಳನ್ನು ಪರದೆಯ ಮೇಲೆ ಹಾದುಹೋಗುವ ದೃಶ್ಯಗಳಂತೆ ಶಾಂತವಾಗಿ ಗಮನಿಸಿ.'),
    18: ('ಪ್ರಾಮಾಣಿಕತೆ ಮತ್ತು ವিনಯ ಶಾಶ್ವತ ಬಲ ನೀಡುತ್ತವೆ; ಕಠಿಣ ಅಹಂಕಾರ ತನ್ನ ಭಾರದಿಂದಲೇ ಮುರಿಯುತ್ತದೆ.', 'ಬಿರುಗಾಳಿಯಲ್ಲಿ ಒಣ ಮರ ಮುರಿದುಬಿದ್ದರೆ, ಹಸಿರು ಬಿದಿರು ವಿನಯದಿಂದ ಬಾಗಿ ಮರುದಿನ ಬೆಳಿಗ್ಗೆ ಮತ್ತೆ ನೇರವಾಗಿ ನಿಂತಿತು.', 'ಇಂದು ಪ್ರತಿ ಸಂಭಾಷಣೆಯಲ್ಲಿ ಗರ್ವದ ಬದಲು ವಿನಯ ಮತ್ತು ಸತ್ಯವನ್ನು ಆರಿಸಿ.'),
  };

  static const Map<int, (String, String, String)> _bengaliStories = {
    0: (
      'আজকের সৎ প্রচেষ্টাই কেবল আপনার হাতে আছে, চূড়ান্ত ফলাফল নয়। ফলের দুশ্চিন্তা ছেড়ে দিলে আপনার সমস্ত শক্তি কাজটিকে নিখুঁত করতে প্রবাহিত হয়।',
      'জাতীয় প্রতিযোগিতায় এক তরুণী তীরন্দাজ বারবার স্কোরবোর্ডের দিকে তাকিয়ে ঘাবড়ে যাচ্ছিল। কোচ বোর্ডটি বন্ধ করে বললেন, "তীর ধনুক ছাড়ার মুহূর্ত পর্যন্তই তোমার কাজ; বাতাস তাকে কোথায় নিয়ে যাবে তা তোমার বোঝা নয়।" ফলের চিন্তা মুক্ত হতেই সে জীবনের সবচেয়ে নিখুঁত নিশানা করল।',
      'আজ চোখের সামনের কাজটিতে ১০০% দিন এবং ফলাফলের দুশ্চিন্তা ছেড়ে দিন।',
    ),
    1: ('সুখ ও দুঃখ ঋতুর মতোই আসে আর যায়; কোনো অবস্থাই চিরস্থায়ী নয়।', 'পাহাড়ের এক প্রবীণ কৃষক শীতের ঝড়ে ঘাবড়াতেন না আর বসন্তের ফসলে গর্বও করতেন না। নাতিকে তিনি বললেন, "শীতের সঙ্গে ঝগড়া করলে বসন্ত আসার আগেই ক্লান্ত হয়ে পড়ব; ধৈর্য ধরে হাঁটো, ঋতু ঠিকই বদলাবে।"', 'আজকের চাপকে ভেসে যাওয়া মেঘের মতো শান্তভাবে গ্রহণ করুন।'),
    2: ('আপনার প্রকৃত অন্তর্সত্তা যেকোনো বাহ্যিক পরিবর্তন বা ক্ষতির চেয়ে অনেক বেশি চিরন্তন ও অটুট।', 'ছোটবেলার প্রিয় কোটটি ছিঁড়ে যাওয়ায় এক ছোট্ট মেয়ে কাঁদছিল। ঠাকুমা তাকে নতুন উষ্ণ শাল জড়িয়ে জিজ্ঞেস করলেন, "পুরোনো কোট ছিঁড়ে যাওয়ায় কি তুমি হারিয়ে গেছ?" মেয়েটি হেসে ফেলল। আত্মাও ঠিক তেমনই অক্ষয়।', 'মনে রাখবেন, যেকোনো সাময়িক পরিবর্তনের চেয়ে আপনি অনেক বড়।'),
    3: ('প্রশংসায় ভেসে না যাওয়া আর বিপদে ভেঙে না পড়ার মানসিক ভারসাম্যই প্রকৃত শক্তি।', 'ঝড়ের সময় তীরে আছড়ে পড়া ঢেউ দেখে এক কিশোর ডুবুরিকে জিজ্ঞেস করল। ডুবুরি বললেন, "গর্জন কেবল ওপরের জলে; ত্রিশ ফুট গভীরে সমুদ্র সম্পূর্ণ শান্ত।" জ্ঞানী মন সেই গভীর প্রশান্তিতেই থাকে।', 'আজ প্রশংসা বা সমালোচনায় প্রতিক্রিয়া জানানোর আগে একটি গভীর শ্বাস নিন।'),
    4: ('তুলনা ও আকাঙ্ক্ষাকে মনে বারবার লালন করলেই তা ক্রোধে পরিণত হয়; প্রথম স্ফুলিঙ্গেই তা থামানো বুদ্ধিমানের কাজ।', 'শুকনো ঘাসে পড়া ছোট্ট একটি আগুনের ফুলকিকে পথিক তুচ্ছ ভেবে ফেলে রাখায় দুই মিনিটেই তা দাবানলে পরিণত হলো, অথচ প্রথম সেকেন্ডে এক ঢোক জলই যথেষ্ট ছিল।', 'আজ বিরক্তির প্রথম দশ সেকেন্ডেই শান্ত শ্বাসের মাধ্যমে তা থামিয়ে দিন।'),
    5: ('মনই আমাদের শ্রেষ্ঠ বন্ধু; চঞ্চল মনকে রাগ করে নয়, ধৈর্য ও অভ্যাসের মাধ্যমেই শান্ত করা যায়।', 'খোলা বারান্দায় প্রদীপ বারবার বাতাসে নিভে যাচ্ছিল দেখে মা প্রদীপের চারপাশে কাঁচের চিমনি বসিয়ে বললেন, "বাতাস থামানোর দরকার নেই, শুধু শিখাটিকে আশ্রয় দাও।"', 'আজ মন বিক্ষিপ্ত হলে নিজেকে দোষ না দিয়ে ভালোবেসে বর্তমানে ফিরিয়ে আনুন।'),
    6: ('মানুষ ও ছোটরা আমাদের উপদেশ শুনে নয়, আমাদের বাস্তব আচরণ দেখেই শেখে।', 'বাবা উপদেশ দেওয়া বন্ধ করে রাতে নীরবে বই পড়া শুরু করলেন; তৃতীয় দিনেই তাঁর কিশোরী মেয়ে নিজের বই নিয়ে বাবার পাশে এসে বসল।', 'অন্যের মধ্যে যে ভালো অভ্যাস দেখতে চান, আজ তা নিজে আচরণ করে দেখান।'),
    7: ('অন্যকে অনুকরণ করার চেয়ে নিজের স্বাভাবিক পথে সততার সঙ্গে চলাই প্রকৃত শান্তি দেয়।', 'গায়কের হাততালি দেখে গ্রামের কুমোর নিজের চাকা ছেড়ে নকল করতে গিয়ে অসুখী হলো; আবার মাটির কাছে ফিরে কলসি গড়ে তৃষ্ণার্ত পথিককে শীতল জল দিয়ে সে প্রকৃত তৃপ্তি পেল।', 'অন্যের সঙ্গে তুলনা না করে আজ নিজের সহজাত ক্ষমতার ওপর ভরসা রাখুন।'),
    8: ('আড়ম্বরের চেয়ে হৃদয়ের আন্তরিকতা অনেক বড়; ভালোবাসা দিয়ে করা ক্ষুদ্র কাজও অমূল্য।', 'দামি উপহারের ভিড়ে ছোট্ট নাতনির ভালোবেসে আনা একটি তুলসী পাতা ও এক গ্লাস স্বচ্ছ জল বহু বছর পরেও সবার হৃদয়ে অমলিন হয়ে রইল।', 'আজ একটি ছোট কাজ পূর্ণ ভালোবাসা ও কৃতজ্ঞতা নিয়ে করুন।'),
    9: ('সৎ প্রচেষ্টার পর ভয় ও অতিরিক্ত দুশ্চিন্তার বোঝা নামিয়ে রাখুন; বিশ্বাস মনকে সঙ্গে সঙ্গে হালকা করে।', 'ট্রেনে বসেও মাথার ওপর ভারী পুঁটলি বয়ে চলা যাত্রীকে টিকিট পরীক্ষক হেসে বললেন, "ভাই, ট্রেন তোমাকে আর তোমার মালপত্র দুটোকেই বইছে, পুঁটলিটা নিচে নামিয়ে রাখো।"', 'আজ নিজের কর্তব্য সততার সঙ্গে পালন করে অহেতুক দুশ্চিন্তা নামিয়ে রাখুন।'),
    10: ('আমাদের প্রতিদিনের কথা, আহার ও কাজই মনে প্রশান্তি অথবা অস্থিরতা তৈরি করে।', 'কারিগরের টেবিলে থাকা তিনটি প্রদীপের মধ্যে কেবল বিশুদ্ধ তেলের প্রদীপটিই স্থির ও উজ্জ্বল আলো দিত।', 'আজ মৃদু কথা ও একাগ্র কাজের সাত্ত্বিক পথ বেছে নিন।'),
    11: ('বড় দায়িত্বের আগে মনে দ্বিধা আসা স্বাভাবিক; তা অকপটে স্বীকার করে পথনির্দেশ নেওয়াই প্রজ্ঞার শুরু।', 'প্রথম বড় অস্ত্রোপচারের আগে তরুণ চিকিৎসক তাঁর ভয় লুকিয়ে না রেখে প্রবীণ চিকিৎসকের শান্ত পরামর্শ নিলেন এবং তাঁর হাত স্থির হলো।', 'দ্বিধার সময় একা ঘাবড়ে না গিয়ে শান্তভাবে সঠিক পরামর্শ নিন।'),
    12: ('স্বার্থ ভুলে সেবার মনোভাবে কাজ করলে ক্লান্তির বদলে আনন্দ পাওয়া যায়।', 'আশি বছরের বৃদ্ধা রাস্তার ধারে আমের চারা রোপণ করতে করতে বললেন, "অচেনা মানুষের লাগানো গাছের ফল সারা জীবন খেয়েছি; আজ ধন্যবাদ জানানোর পালা আমার।"', 'আজ একটি কাজ অন্যের মঙ্গলের জন্য নিঃস্বার্থভাবে করুন।'),
    13: ('প্রকৃত জ্ঞান বড় বড় শব্দ মুখস্থ করা নয়, মনের আয়না পরিষ্কার করে সবাইকে মমতা দিয়ে দেখা।', 'জানালার কাঁচের ধুলো মুছে দিতেই বাইরের পাহাড়চূড়া রোদে ঝলমল করে স্পষ্ট হয়ে উঠল।', 'কোনো পরিস্থিতি বিচার করার আগে আজ এক মিনিট মনকে শান্ত করুন।'),
    14: ('প্রতিটি প্রাণ ও প্রতিভার আড়ালে একই অদৃশ্য জীবন-সুতো গাঁথা রয়েছে।', 'নানা রঙের রত্নের মালাকে ছড়িয়ে পড়া থেকে ধরে রেখেছে ভেতরের একটিই সাধারণ সুতো, শিষ্য তা বুঝতে পারল।', 'আজ যাঁর সঙ্গেই দেখা হোক, তাঁর মধ্যে সেই অভিন্ন মানবিক আলো দেখুন।'),
    15: ('কঠিন পরীক্ষার মুহূর্তে মনকে শান্ত রাখে প্রতিদিনের নীরব ছোট অভ্যাস।', 'মঞ্চে হঠাৎ আলো নিভে গেলেও পিয়ানোবাদক অন্ধকারে একটিও সুর না ভুলে বাজিয়ে গেলেন, প্রতি সকালের শান্ত অনুশীলনই ছিল তার শক্তি।', 'আজ দুই মিনিট নীরবে বসে মানসিক স্থিরতার অনুশীলন করুন।'),
    16: ('মহাবিশ্বের বিশালতার কথা মনে করলে আমাদের ক্ষুদ্র অহংকার ও রাগ সহজেই গলে যায়।', 'অফিসের তর্কের পর রাতের আকাশে কোটি কোটি তারা দেখে জ্যোতির্বিজ্ঞানীর ক্ষোভ মুহূর্তেই বিনয়ে পরিণত হলো।', 'ছোট বিষয় বড় মনে হলে জীবনের বৃহত্তর প্রেক্ষাপটটি মনে করুন।'),
    17: ('পরিস্থিতি সিনেমার দৃশ্যের মতো বদলায়, কিন্তু ভেতর থেকে তা দেখা আপনার চেতনা সর্বদা মুক্ত।', 'পর্দায় আগুন ও বৃষ্টি চললেও সাদা পর্দাটি পোড়েনি বা ভেজেনি; আপনার অন্তরাত্মাও ঠিক তেমনই অমলিন।', 'চাপের চিন্তাগুলোকে পর্দায় ভেসে যাওয়া দৃশ্যের মতো শান্তভাবে লক্ষ্য করুন।'),
    18: ('সততা ও বিনয় চিরস্থায়ী শক্তি দেয়, আর কঠোর অহংকার নিজের ভারেই ভেঙে পড়ে।', 'ঝড়ে শুকনো শক্ত গাছ ভেঙে পড়ল, কিন্তু সবুজ বাঁশ বিনয়ে নুয়ে পরদিন সকালে আবার সোজা হয়ে দাঁড়াল।', 'আজ প্রতিটি কথায় অহংকারের বদলে বিনয় ও সত্য বেছে নিন।'),
  };
}
