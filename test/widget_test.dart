import 'package:bhagavad_gita/main.dart';
import 'package:bhagavad_gita/models/gita_models.dart';
import 'package:bhagavad_gita/services/gita_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Offline repository loads all 18 chapters, 701 shloks, and all 9 languages', () async {
    final repo = GitaRepository.instance;
    await repo.ensureCoreLoaded();

    expect(repo.chapters.length, 18);
    expect(repo.shloks.length, 701);

    final bg247 = repo.shlokById('2.47');
    expect(bg247, isNotNull);
    expect(bg247!.sanskrit, contains('कर्मण्येवाधिकारस्ते'));

    for (final lang in GitaLanguage.values) {
      await repo.ensureLanguageLoaded(lang);
      final text = repo.translationFor(bg247, lang);
      expect(
        text.trim().isNotEmpty,
        isTrue,
        reason: 'Missing 2.47 translation for ${lang.englishName}',
      );
    }
  });

  testWidgets('Onboarding completes into vertical shlok feed and switches languages', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(const BhagavadGitaApp());
    await tester.pumpAndSettle();

    // Onboarding Step 1
    expect(find.text('Bhagavad Gita,\none shlok at a time.'), findsOneWidget);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    // Onboarding Step 2: pick Gujarati
    expect(find.text('ગુજરાતી'), findsOneWidget);
    await tester.tap(find.text('ગુજરાતી'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    // Onboarding Step 3: Begin Reading
    await tester.tap(find.text('Begin Reading'));
    await tester.pumpAndSettle();

    // Vertical feed renders with chosen Gujarati badge
    expect(find.text('ગુજ'), findsOneWidget);
    expect(find.textContaining('SHLOK '), findsOneWidget);
  });
}
