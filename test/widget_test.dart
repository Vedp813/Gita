import 'package:bhagavad_gita/l10n/gita_strings.dart';
import 'package:bhagavad_gita/main.dart';
import 'package:bhagavad_gita/models/gita_models.dart';
import 'package:bhagavad_gita/services/direct_share_service.dart';
import 'package:bhagavad_gita/services/gita_controller.dart';
import 'package:bhagavad_gita/services/gita_repository.dart';
import 'package:bhagavad_gita/services/shlok_video_engine.dart';
import 'package:bhagavad_gita/utils/sanskrit_phonetics.dart';
import 'package:bhagavad_gita/widgets/shlok_video_sheet.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

bool _isMostlyAscii(String text) {
  if (text.isEmpty) return true;
  final ascii = text.runes.where((r) => r < 128).length;
  return ascii > text.length * 0.65;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'All 10 languages (with Spanish at #3) load 18 chapters, 701 shloks, native phonetics, stories, and key shloks with zero English leakage',
    () async {
      expect(GitaLanguage.values.length, 10);
      expect(GitaLanguage.values[2], GitaLanguage.spanish);

      final repo = GitaRepository.instance;
      await repo.ensureCoreLoaded();

      expect(repo.chapters.length, 18);
      expect(repo.shloks.length, 701);
      expect(repo.isImportantShlok('2.47'), isTrue);
      expect(repo.isImportantShlok('18.66'), isTrue);
      expect(repo.isImportantShlok('1.2'), isFalse);

      final bg247 = repo.shlokById('2.47')!;
      expect(bg247.sanskrit, contains('कर्मण्येवाधिकारस्ते'));
      // Shloks without attached links yet (e.g. 2.47 and 2.25) keep Watch hidden/disabled
      expect(repo.hasVideoFor(bg247, GitaLanguage.english), isFalse);
      expect(
        repo.hasVideoFor(repo.shlokById('2.25')!, GitaLanguage.english),
        isFalse,
      );

      // Verify all 70 embedded shloks (1.1..1.46 + 2.1..2.24) have distinct YouTube Shorts
      // across English, Hindi, and Spanish (210 unique videos), while other 7 languages stay disabled in v1
      final expectedVideoVerseIds = <String>[
        for (var v = 1; v <= 46; v++) '1.$v',
        for (var v = 1; v <= 24; v++) '2.$v',
      ];
      final seenVideoIds = <String>{};
      for (final sid in expectedVideoVerseIds) {
        final shlok = repo.shlokById(sid)!;
        for (final activeLang in [
          GitaLanguage.english,
          GitaLanguage.hindi,
          GitaLanguage.spanish,
        ]) {
          expect(
            repo.hasVideoFor(shlok, activeLang),
            isTrue,
            reason: 'Missing video for $sid in $activeLang',
          );
          final vid = extractYouTubeVideoId(
            repo.videoUrlFor(shlok, activeLang)!,
          );
          expect(vid, isNotNull);
          expect(vid!.length, equals(11));
          seenVideoIds.add(vid);
        }
        for (final disabledV1Lang in [
          GitaLanguage.gujarati,
          GitaLanguage.marathi,
          GitaLanguage.sanskrit,
          GitaLanguage.tamil,
          GitaLanguage.telugu,
          GitaLanguage.kannada,
          GitaLanguage.bengali,
        ]) {
          expect(repo.hasVideoFor(shlok, disabledV1Lang), isFalse);
        }
      }
      expect(seenVideoIds.length, equals(210));

      // Verify YouTube Short & watch URL ID extraction + v1 en/hi/es gating
      expect(
        extractYouTubeVideoId('https://youtube.com/shorts/dQw4w9WgXcQ?si=abc'),
        equals('dQw4w9WgXcQ'),
      );
      expect(
        extractYouTubeVideoId('https://youtu.be/dQw4w9WgXcQ'),
        equals('dQw4w9WgXcQ'),
      );
      expect(
        extractYouTubeId('https://www.youtube.com/embed/CZpizHR8xYo?rel=0'),
        equals('CZpizHR8xYo'),
      );
      expect(ShlokVideoEngine.instance.isSupported, isFalse);
      repo.debugSetVideoUrlForTest(
        '2.47',
        GitaLanguage.gujarati,
        'https://youtube.com/shorts/dQw4w9WgXcQ',
      );
      // Gujarati must still have Watch disabled in v1 even if a URL were present
      expect(repo.hasVideoFor(bg247, GitaLanguage.gujarati), isFalse);
      repo.debugSetVideoUrlForTest('2.47', GitaLanguage.gujarati, null);

      await repo.ensureLanguageLoaded(GitaLanguage.english);
      final en247 = repo.translationFor(bg247, GitaLanguage.english);

      final ch2 = repo.chapterByNumber(2)!;
      final enSummary2 = repo.chapterSummaryFor(ch2, GitaLanguage.english);

      for (final lang in GitaLanguage.values) {
        await repo.ensureLanguageLoaded(lang);
        final text = repo.translationFor(bg247, lang);
        final summary = repo.chapterSummaryFor(ch2, lang);
        expect(
          text.trim().isNotEmpty,
          isTrue,
          reason: 'Missing 2.47 for $lang',
        );
        expect(
          summary.trim().isNotEmpty,
          isTrue,
          reason: 'Missing Ch2 summary for $lang',
        );

        if (lang == GitaLanguage.spanish) {
          expect(text, isNot(equals(en247)));
          expect(summary, isNot(equals(enSummary2)));
          // Verify all 701 Spanish verses are genuinely translated
          for (final s in repo.shloks) {
            final esVerse = repo.translationFor(s, GitaLanguage.spanish);
            expect(esVerse.trim().isNotEmpty, isTrue);
            expect(
              esVerse,
              isNot(equals(repo.translationFor(s, GitaLanguage.english))),
              reason: 'Untranslated Spanish verse ${s.id}',
            );
          }
        } else if (lang != GitaLanguage.english) {
          expect(
            _isMostlyAscii(text),
            isFalse,
            reason: 'English leaked into $lang verse 2.47: $text',
          );
          expect(
            _isMostlyAscii(summary),
            isFalse,
            reason: 'English leaked into $lang chapter 2 summary: $summary',
          );
        }

        // Verify native-script Sanskrit pronunciation rules
        final phonetic = SanskritPhonetics.forLanguage(
          sanskritDevanagari: bg247.sanskrit,
          iast: bg247.transliteration,
          language: lang,
        );
        if (lang == GitaLanguage.hindi ||
            lang == GitaLanguage.marathi ||
            lang == GitaLanguage.sanskrit) {
          expect(
            phonetic,
            isEmpty,
            reason: 'Devanagari language $lang should hide redundant phonetics',
          );
        } else if (lang == GitaLanguage.english ||
            lang == GitaLanguage.spanish) {
          expect(phonetic.isNotEmpty, isTrue);
        } else {
          expect(phonetic.isNotEmpty, isTrue);
          expect(
            _isMostlyAscii(phonetic),
            isFalse,
            reason: 'Latin letters leaked into $lang pronunciation: $phonetic',
          );
        }

        // Verify Deeper Insight (Simple Words + Story) has zero transliteration and zero em-dashes
        final insight = repo.deepInsightFor(bg247, lang);
        expect(insight.simpleWords.trim().isNotEmpty, isTrue);
        expect(insight.shortStory.trim().isNotEmpty, isTrue);
        expect(insight.lifeTakeaway.trim().isNotEmpty, isTrue);
        expect(insight.simpleWords.contains('—'), isFalse);
        expect(insight.shortStory.contains('—'), isFalse);
        expect(insight.lifeTakeaway.contains('—'), isFalse);
        expect(
          GitaStrings.of(lang).noSavedShloksHint.contains('—'),
          isFalse,
        );
        expect(
          GitaStrings.of(lang).chooseLanguageSubtitle.contains('—'),
          isFalse,
        );
        if (lang != GitaLanguage.english && lang != GitaLanguage.spanish) {
          expect(
            _isMostlyAscii(insight.shortStory),
            isFalse,
            reason: 'English leaked into $lang story',
          );
        }

        // Verify chapter-wide story & insight uniqueness across all 18 chapters (701 shloks)
        for (final ch in repo.chapters) {
          final chShloks = repo.shloksForChapter(ch.chapter);
          final storiesInChapter = <String>{};
          final insightsInChapter = <String>{};
          for (final s in chShloks) {
            final di = repo.deepInsightFor(s, lang);
            expect(di.shortStory.contains('—'), isFalse);
            expect(di.shortStory.contains('–'), isFalse);
            expect(di.simpleWords.contains('—'), isFalse);
            expect(di.simpleWords.contains('–'), isFalse);
            expect(di.lifeTakeaway.contains('—'), isFalse);
            expect(di.lifeTakeaway.contains('–'), isFalse);
            storiesInChapter.add(di.shortStory);
            insightsInChapter.add(di.simpleWords);
          }
          expect(
            storiesInChapter.length,
            equals(chShloks.length),
            reason: 'Duplicate story found in Chapter ${ch.chapter} for $lang',
          );
          expect(
            insightsInChapter.length,
            equals(chShloks.length),
            reason: 'Duplicate insight found in Chapter ${ch.chapter} for $lang',
          );
        }
      }

      // Verify non-redundant Direct Share caption (shares Deeper Insight + Takeaway + gita link, NOT duplicate Sanskrit)
      SharedPreferences.setMockInitialValues({'gita.onboarding_done.v1': true});
      final ctrl = GitaController(repository: repo);
      await ctrl.init();
      final caption = DirectShareService.buildShareCaption(ctrl, bg247);
      expect(caption, contains('Deeper Insight · BG 2.47'));
      expect(caption, contains('Read the full story on Gita:'));
      expect(caption, contains(DirectShareService.playStoreUrl));
      expect(caption.contains(bg247.sanskrit), isFalse);
      expect(caption.contains('—'), isFalse);
    },
  );

  testWidgets(
    'Onboarding Step 2 reactively translates first-line heading into Spanish & Gujarati and enters feed',
    (tester) async {
      SharedPreferences.setMockInitialValues({});

      await tester.pumpWidget(const BhagavadGitaApp());
      await tester.pumpAndSettle();

      expect(find.text('Bhagavad Gita,\none shlok at a time.'), findsOneWidget);
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      // Initially English first line
      expect(
        find.text(GitaStrings.of(GitaLanguage.english).chooseLanguageOnboardingTitle),
        findsOneWidget,
      );

      // Tap Spanish (3rd language) -> first line immediately updates to Spanish!
      expect(find.text('Español'), findsOneWidget);
      await tester.tap(find.text('Español'));
      await tester.pumpAndSettle();
      expect(
        find.text(GitaStrings.of(GitaLanguage.spanish).chooseLanguageOnboardingTitle),
        findsOneWidget,
      );

      // Tap Gujarati -> first line & Continue button immediately update to Gujarati!
      await tester.tap(find.text('ગુજરાતી'));
      await tester.pumpAndSettle();
      expect(
        find.text(GitaStrings.of(GitaLanguage.gujarati).chooseLanguageOnboardingTitle),
        findsOneWidget,
      );

      await tester.tap(find.text('આગળ વધો'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('વાંચવાનું શરૂ કરો'));
      await tester.pumpAndSettle();

      expect(find.text('ગુજ'), findsOneWidget);
      expect(find.textContaining('શ્લોક '), findsOneWidget);
    },
  );
}
