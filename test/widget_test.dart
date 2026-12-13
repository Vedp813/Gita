import 'package:bhagavad_gita/main.dart';
import 'package:bhagavad_gita/models/gita_models.dart';
import 'package:bhagavad_gita/services/gita_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

bool _isMostlyEnglish(String text) {
  if (text.isEmpty) return true;
  final ascii = text.runes.where((r) => r < 128).length;
  return ascii > text.length * 0.65;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'Offline repository loads all 18 chapters, 701 shloks, localized summaries, and zero English leakage across all regional languages',
    () async {
      final repo = GitaRepository.instance;
      await repo.ensureCoreLoaded();

      expect(repo.chapters.length, 18);
      expect(repo.shloks.length, 701);

      final bg247 = repo.shlokById('2.47')!;
      expect(bg247.sanskrit, contains('कर्मण्येवाधिकारस्ते'));
      expect(repo.videoFor(bg247), isNotNull);

      final ch2 = repo.chapterByNumber(2)!;
      for (final lang in GitaLanguage.values) {
        await repo.ensureLanguageLoaded(lang);
        final text = repo.translationFor(bg247, lang);
        final summary = repo.chapterSummaryFor(ch2, lang);
        expect(text.trim().isNotEmpty, isTrue, reason: 'Missing 2.47 for $lang');
        expect(summary.trim().isNotEmpty, isTrue, reason: 'Missing Ch2 summary for $lang');

        if (lang != GitaLanguage.english) {
          expect(
            _isMostlyEnglish(text),
            isFalse,
            reason: 'English leaked into $lang verse 2.47: $text',
          );
          expect(
            _isMostlyEnglish(summary),
            isFalse,
            reason: 'English leaked into $lang chapter 2 summary: $summary',
          );
        }
      }
    },
  );

  testWidgets(
    'Onboarding completes into minimalist vertical shlok feed in Gujarati',
    (tester) async {
      SharedPreferences.setMockInitialValues({});

      await tester.pumpWidget(const BhagavadGitaApp());
      await tester.pumpAndSettle();

      expect(find.text('Bhagavad Gita,\none shlok at a time.'), findsOneWidget);
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      expect(find.text('ગુજરાતી'), findsOneWidget);
      await tester.tap(find.text('ગુજરાતી'));
      await tester.pumpAndSettle();
      // Onboarding button immediately localizes to Gujarati!
      await tester.tap(find.text('આગળ વધો'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('વાંચવાનું શરૂ કરો'));
      await tester.pumpAndSettle();

      expect(find.text('ગુજ'), findsOneWidget);
      expect(find.textContaining('શ્લોક '), findsOneWidget);
    },
  );
}
