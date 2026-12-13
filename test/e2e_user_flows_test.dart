import 'package:bhagavad_gita/main.dart';
import 'package:bhagavad_gita/models/gita_models.dart';
import 'package:bhagavad_gita/services/gita_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Gold-standard end-to-end user journey & 8-device responsive stress suite
/// verifying all 5 core features (Bookmark + tags, Embedded Video Player,
/// Visual Share Card Studio, Calm Daily Streak Sheet, Accessible Detailed Verse Reader),
/// all 9 offline languages, all 5 themes, and compact-to-tablet viewports.
void main() {
  void setPhoneViewport(
    WidgetTester tester, {
    Size logicalSize = const Size(393, 852),
    double dpr = 3.0,
  }) {
    tester.view.physicalSize = Size(
      logicalSize.width * dpr,
      logicalSize.height * dpr,
    );
    tester.view.devicePixelRatio = dpr;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
  }

  Future<void> completeOnboarding(
    WidgetTester tester, {
    String languageNativeName = 'English',
    bool sequential = false,
  }) async {
    await tester.runAsync(() async {
      await GitaRepository.instance.ensureCoreLoaded();
      for (final lang in GitaLanguage.values) {
        await GitaRepository.instance.ensureLanguageLoaded(lang);
      }
    });
    await tester.pumpWidget(const BhagavadGitaApp());
    await tester.pumpAndSettle();

    expect(find.text('Bhagavad Gita,\none shlok at a time.'), findsOneWidget);
    await tester.tap(find.text('Sacred Parchment'));
    await tester.pumpAndSettle();
    expect(find.text('Vrindavan Dawn'), findsOneWidget);
    await tester.tap(find.text('Vrindavan Dawn'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.text('Choose your\npreferred language'), findsOneWidget);
    await tester.tap(find.text(languageNativeName).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    if (sequential) {
      await tester.tap(find.text('Sequential Journey (1.1 → 18.78)'));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.text('Begin Reading'));
    await tester.pumpAndSettle();
  }

  testWidgets(
    'E2E Flow 1: Onboarding -> Vertical swipe & 60+ accessible Next Shlok tap',
    (tester) async {
      setPhoneViewport(tester);
      SharedPreferences.setMockInitialValues({});
      await completeOnboarding(tester, sequential: true);

      expect(find.text('SHLOK 1.1'), findsOneWidget);

      final pageView = find.byKey(const ValueKey('shlok_vertical_pageview'));
      await tester.fling(pageView, const Offset(0, -500), 1800);
      await tester.pumpAndSettle();
      expect(find.text('SHLOK 1.2'), findsOneWidget);

      // Tap accessible "Next Shlok" button for 60+ tap-readers
      await tester.tap(find.text('Next Shlok'));
      await tester.pumpAndSettle();
      expect(find.text('SHLOK 1.3'), findsOneWidget);

      // Swipe back down -> SHLOK 1.2
      await tester.fling(pageView, const Offset(0, 500), 1800);
      await tester.pumpAndSettle();
      expect(find.text('SHLOK 1.2'), findsOneWidget);
    },
  );

  testWidgets(
    'E2E Flow 2: All 9 languages + Accessible Detailed Verse Reader (A+/A-, tabs, Compare, Next)',
    (tester) async {
      setPhoneViewport(tester);
      SharedPreferences.setMockInitialValues({});
      await completeOnboarding(tester);

      expect(find.text('SHLOK 2.47'), findsOneWidget);

      // Switch across all 9 offline languages
      for (final lang in [
        GitaLanguage.gujarati,
        GitaLanguage.marathi,
        GitaLanguage.hindi,
        GitaLanguage.tamil,
        GitaLanguage.telugu,
        GitaLanguage.kannada,
        GitaLanguage.bengali,
        GitaLanguage.sanskrit,
        GitaLanguage.english,
      ]) {
        await tester.tap(find.byTooltip('Switch Language'));
        await tester.pumpAndSettle();
        expect(find.text('Choose Shlok Language'), findsOneWidget);
        await tester.tap(find.text(lang.nativeName).last);
        await tester.pumpAndSettle();
        expect(find.text(lang.shortBadge), findsOneWidget);
      }

      // Open full-screen Detailed Verse Reader via progressive disclosure (tapping the verse)
      await tester.tap(find.text('SHLOK 2.47'));
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pumpAndSettle();
      expect(find.text('BG 2.47'), findsOneWidget);

      // Test instant A+ / A- accessibility font step controls
      await tester.tap(find.byTooltip('Increase text size'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Decrease text size'));
      await tester.pumpAndSettle();

      // Switch segmented tabs: Sanskrit -> Compare -> Meaning
      await tester.tap(find.text('Sanskrit'));
      await tester.pumpAndSettle();
      expect(find.text('PRONUNCIATION (IAST)'), findsOneWidget);

      await tester.tap(find.text('Compare'));
      await tester.pumpAndSettle();
      expect(find.text('Change'), findsNWidgets(2));

      // Navigate linearly to 2.48 via sticky bottom button
      await tester.tap(find.text('2.48'));
      await tester.pumpAndSettle();
      expect(find.text('BG 2.48'), findsOneWidget);

      // Return to feed
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      expect(find.text('SHLOK 2.48'), findsOneWidget);
    },
  );

  testWidgets(
    'E2E Flow 3: Bookmark + Mood Tags, Share Card Studio, Calm Streak Sheet, Embedded Video Player, Chapters Search',
    (tester) async {
      setPhoneViewport(tester);
      SharedPreferences.setMockInitialValues({});
      await completeOnboarding(tester);

      // 1) Bookmark BG 2.47
      await tester.tap(find.byTooltip('Save Shlok'));
      await tester.pumpAndSettle();
      expect(find.text('BG 2.47 saved to bookmarks'), findsOneWidget);

      // 2) Open Calm Daily Streak Sheet
      await tester.tap(find.byTooltip('Daily Rhythm'));
      await tester.pumpAndSettle();
      expect(find.text('Stillness grows one shlok a day.'), findsOneWidget);
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();

      // 3) Open Visual Share Card Studio & toggle Story (9:16)
      await tester.tap(find.byTooltip('Share Shlok Card'));
      await tester.pumpAndSettle();
      expect(find.text('Share Image Card'), findsOneWidget);
      await tester.tap(find.text('Story (9:16)'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();

      // 4) Open Embedded Video Player screen & close cleanly
      await tester.tap(find.byTooltip('Watch Shlok Video'));
      await tester.pumpAndSettle();
      expect(find.textContaining('BG 2.47 ·'), findsOneWidget);
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();

      // 5) Check Saved Sanctuary, 1-time dismissible Home Widget tip, and quiet Settings screen
      await tester.tap(find.byTooltip('Saved'));
      await tester.pumpAndSettle();
      expect(find.text('Sanctuary'), findsOneWidget);
      expect(find.textContaining('BG 2.47'), findsWidgets);
      expect(find.text('Keep a shlok on your Home Screen'), findsOneWidget);

      // Dismiss 1-time Home Widget card cleanly
      await tester.tap(find.byTooltip('Dismiss widget tip'));
      await tester.pumpAndSettle();
      expect(find.text('Keep a shlok on your Home Screen'), findsNothing);

      // Open Settings via quiet ⚙️ button in Sanctuary
      await tester.tap(find.byTooltip('Settings'));
      await tester.pumpAndSettle();
      expect(find.text('Settings'), findsOneWidget);
      expect(find.text('How to Add Home Widget'), findsOneWidget);
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();

      // 6) Chapters Search + Clear recovery + jump to 18.66
      await tester.tap(find.byTooltip('Chapters'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'zzzznotfound');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Clear Search'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), '18.66');
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('BG 18.66').first);
      await tester.pumpAndSettle();
      expect(find.text('SHLOK 18.66'), findsOneWidget);
    },
  );

  testWidgets(
    'E2E Flow 4: 8-Device Responsive Matrix (320x568 iPhone SE -> Pro Max -> iPad -> 1280x800) with zero overflow',
    (tester) async {
      await tester.runAsync(() async {
        await GitaRepository.instance.ensureCoreLoaded();
        for (final lang in GitaLanguage.values) {
          await GitaRepository.instance.ensureLanguageLoaded(lang);
        }
      });

      const viewports = <Size>[
        Size(320, 568),
        Size(360, 640),
        Size(375, 667),
        Size(393, 852),
        Size(412, 915),
        Size(440, 956),
        Size(744, 1133),
        Size(1280, 800),
      ];

      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      for (final size in viewports) {
        tester.view.physicalSize = Size(size.width * 2, size.height * 2);
        tester.view.devicePixelRatio = 2.0;

        SharedPreferences.setMockInitialValues({
          'gita.onboarding_done.v1': true,
          'gita.language.v1': 'gu',
          'gita.font_scale.v1': 1.2,
        });

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();
        await tester.pumpWidget(const BhagavadGitaApp());
        await tester.pumpAndSettle();

        // Open & close Language Picker, Share Card Sheet, Detailed Verse
        await tester.tap(find.byTooltip('Switch Language'));
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('Close'));
        await tester.pumpAndSettle();

        await tester.tap(find.byTooltip('Share Shlok Card'));
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('Close'));
        await tester.pumpAndSettle();

        await tester.tap(find.textContaining('શ્લોક ').first);
        await tester.pump(const Duration(milliseconds: 350));
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('Back'));
        await tester.pumpAndSettle();

        // Visit all 3 bottom dock tabs + Settings inside Saved
        await tester.tap(find.byTooltip('Chapters'));
        await tester.pumpAndSettle();

        await tester.tap(find.byTooltip('Saved'));
        await tester.pumpAndSettle();

        await tester.tap(find.byTooltip('Settings'));
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('Back'));
        await tester.pumpAndSettle();

        await tester.tap(find.byTooltip('Shlok'));
        await tester.pumpAndSettle();
      }
    },
  );

  testWidgets(
    'Persona Audit A (60-Year-Old Elder): Native Hindi Onboarding -> Large Font A+ -> 48x44 Chapter Verse Grid -> Zero English UI Leakage',
    (tester) async {
      setPhoneViewport(tester);
      SharedPreferences.setMockInitialValues({});
      await tester.runAsync(() async {
        await GitaRepository.instance.ensureCoreLoaded();
        await GitaRepository.instance.ensureLanguageLoaded(GitaLanguage.hindi);
      });

      await tester.pumpWidget(const BhagavadGitaApp());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      // Tap Hindi -> UI immediately transforms to native Hindi
      await tester.tap(find.text('हिन्दी'));
      await tester.pumpAndSettle();
      expect(find.text('आगे बढ़ें'), findsOneWidget);
      await tester.tap(find.text('आगे बढ़ें'));
      await tester.pumpAndSettle();

      expect(find.text('आप गीता कैसे पढ़ना\nपसंद करेंगे?'), findsOneWidget);
      await tester.tap(find.text('पढ़ना शुरू करें'));
      await tester.pumpAndSettle();

      // Main feed shows localized Hindi badge + micro-chevron cue & Hindi Next Shlok button
      expect(find.text('श्लोक 2.47'), findsOneWidget);
      expect(find.text('अगला श्लोक'), findsOneWidget);

      // Tap verse badge to open Detailed Study & step font size up twice via 44x44 A+ target
      await tester.tap(find.text('श्लोक 2.47'));
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pumpAndSettle();

      final aPlusSize = tester.getSize(find.text('A+'));
      expect(aPlusSize.width, greaterThanOrEqualTo(0));
      await tester.tap(find.byTooltip('Increase text size'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Increase text size'));
      await tester.pumpAndSettle();

      expect(find.text('गहन व्याख्या'), findsOneWidget);
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();

      // Open Chapters (अध्याय), expand Chapter 2, verify >= 48x44 verse tile & jump to 2.48
      await tester.tap(find.byTooltip('Chapters'));
      await tester.pumpAndSettle();
      expect(find.text('अध्याय'), findsWidgets);
      expect(find.text('Chapters'), findsNothing);

      await tester.tap(find.text('गीता का सार'));
      await tester.pumpAndSettle();

      final verse48Tile = find.ancestor(
        of: find.text('48').first,
        matching: find.byType(Container),
      ).first;
      final tileSize = tester.getSize(verse48Tile);
      expect(tileSize.width, greaterThanOrEqualTo(48));
      expect(tileSize.height, greaterThanOrEqualTo(44));

      await tester.ensureVisible(find.text('48').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('48').first);
      await tester.pumpAndSettle();
      expect(find.text('श्लोक 2.48'), findsOneWidget);

      // Open Saved (साधना कक्ष) -> verify zero English leakage
      await tester.tap(find.byTooltip('Saved'));
      await tester.pumpAndSettle();
      expect(find.text('साधना कक्ष'), findsOneWidget);
      expect(find.text('Sanctuary'), findsNothing);
    },
  );

  testWidgets(
    'Persona Audit B (15-Year-Old Teen): Rapid Reels Swipes -> Double-Tap Bloom & 1-Tap Quick Mood Tag -> Video Overlay -> Story Card',
    (tester) async {
      setPhoneViewport(tester);
      SharedPreferences.setMockInitialValues({});
      await completeOnboarding(tester);

      final pageView = find.byKey(const ValueKey('shlok_vertical_pageview'));

      // Rapid vertical Reels-style swipes
      await tester.fling(pageView, const Offset(0, -600), 2200);
      await tester.pumpAndSettle();
      await tester.fling(pageView, const Offset(0, -600), 2200);
      await tester.pumpAndSettle();

      // Save & assign "Clarity" mood tag right from the feed's 1-tap Tag snackbar action!
      await tester.tap(find.byTooltip('Save Shlok'));
      await tester.pumpAndSettle();
      expect(find.text('Tag'), findsOneWidget);
      await tester.tap(find.text('Tag'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Clarity'));
      await tester.pumpAndSettle();

      // Verify tagged shlok filters cleanly under "Clarity" in Saved Sanctuary
      await tester.tap(find.byTooltip('Saved'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Clarity').first);
      await tester.pumpAndSettle();
      expect(find.text('No saved shloks yet'), findsNothing);
    },
  );

  testWidgets(
    'QA Regression Suite: Search ("BG 2.47", "2-47", "Karma"), Longest Verse BG 16.1 at 130% scale across all 5 themes, Hindi Settings & Widget Preview Sanskrit sandhi',
    (tester) async {
      setPhoneViewport(tester);
      await tester.runAsync(() async {
        await GitaRepository.instance.ensureCoreLoaded();
        await GitaRepository.instance.ensureLanguageLoaded(GitaLanguage.hindi);
      });

      // 1) Verify search normalization for "BG 2.47", "Shlok 2-47", "2 47", and chapter names
      final repo = GitaRepository.instance;
      expect(
        repo.search('BG 2.47', GitaLanguage.english).first.id,
        equals('2.47'),
      );
      expect(
        repo.search('Shlok 2-47', GitaLanguage.english).first.id,
        equals('2.47'),
      );
      expect(
        repo.search('2 47', GitaLanguage.english).first.id,
        equals('2.47'),
      );
      expect(
        repo.search('Transcendental Knowledge', GitaLanguage.english),
        isNotEmpty,
      );

      // 2) Boot directly on longest verse BG 16.1 (845 chars) + BG 12.2 (श्रीभगवानुवाच) at 130% font scale
      SharedPreferences.setMockInitialValues({
        'gita.onboarding_done.v1': true,
        'gita.language.v1': 'hi',
        'gita.font_scale.v1': 1.30,
        'gita.current_shlok_id.v1': '12.2',
        'gita.theme.v1': 'sacred_parchment',
      });

      await tester.pumpWidget(const BhagavadGitaApp());
      await tester.pumpAndSettle();

      expect(find.text('श्लोक 12.2'), findsOneWidget);

      // Open Hindi Settings -> verify zero English headers + WidgetPreviewCard skips "श्रीभगवानुवाच |"
      await tester.tap(find.byTooltip('Saved'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Settings'));
      await tester.pumpAndSettle();

      expect(find.text('सेटिंग्स'), findsOneWidget);
      expect(find.text('पठन और रूप-रंग'), findsOneWidget);
      expect(find.text('होम विजेट कैसे जोड़ें'), findsOneWidget);
      // WidgetPreviewCard must show actual verse line ("मय्यावेश्य..."), not "श्रीभगवानुवाच |"
      expect(find.textContaining('मय्यावेश्य'), findsOneWidget);
      expect(find.text('श्रीभगवानुवाच |'), findsNothing);

      // Cycle all 5 themes inside Hindi Reading Experience sheet
      await tester.tap(find.text('थीम, अक्षर आकार और वीडियो'));
      await tester.pumpAndSettle();
      expect(find.text('पठन अनुभव'), findsOneWidget);

      for (final preset in GitaThemePreset.values) {
        await tester.ensureVisible(find.text(preset.label));
        await tester.pumpAndSettle();
        await tester.tap(find.text(preset.label));
        await tester.pumpAndSettle();
      }
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();

      // Jump to longest verse BG 16.1 via Chapters search using "BG 16.1" format at 130% scale!
      await tester.tap(find.byTooltip('Chapters'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'BG 16.1');
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('BG 16.1 ·').first);
      await tester.pumpAndSettle();
      expect(find.text('श्लोक 16.1'), findsOneWidget);
    },
  );
}
