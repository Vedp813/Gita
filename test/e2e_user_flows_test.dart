import 'package:bhagavad_gita/main.dart';
import 'package:bhagavad_gita/models/gita_models.dart';
import 'package:bhagavad_gita/services/gita_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Gold-standard end-to-end user journey & layout stress test suite
/// exercising every screen, modal sheet, vertical swipe gesture, all 9 offline
/// languages, all 5 atmospheric themes, small-viewport 130%-font stress checks,
/// and cold-restart state persistence.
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

    // Step 1: Welcome + live theme preview toggle
    expect(find.text('Bhagavad Gita,\none shlok at a time.'), findsOneWidget);
    await tester.tap(find.text('Sacred Parchment'));
    await tester.pumpAndSettle();
    expect(find.text('Midnight Dark'), findsOneWidget);
    await tester.tap(find.text('Midnight Dark'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    // Step 2: Language selection
    expect(find.text('Choose your\npreferred language'), findsOneWidget);
    await tester.tap(find.text(languageNativeName).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    // Step 3: Reading rhythm
    if (sequential) {
      await tester.tap(find.text('Sequential Journey (1.1 → 18.78)'));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.text('Begin Reading'));
    await tester.pumpAndSettle();
  }

  testWidgets(
    'E2E Flow 1: Onboarding -> TikTok-style vertical swipe across multiple shloks',
    (tester) async {
      setPhoneViewport(tester);
      SharedPreferences.setMockInitialValues({});
      await completeOnboarding(tester, sequential: true);

      // Starts at Shlok 1.1 in Sequential Journey
      expect(find.text('SHLOK 1.1'), findsOneWidget);

      final pageView = find.byKey(const ValueKey('shlok_vertical_pageview'));
      expect(pageView, findsOneWidget);

      // Swipe up -> Shlok 1.2
      await tester.fling(pageView, const Offset(0, -500), 1800);
      await tester.pumpAndSettle();
      expect(find.text('SHLOK 1.2'), findsOneWidget);

      // Swipe up -> Shlok 1.3
      await tester.fling(pageView, const Offset(0, -500), 1800);
      await tester.pumpAndSettle();
      expect(find.text('SHLOK 1.3'), findsOneWidget);

      // Swipe back down -> Shlok 1.2
      await tester.fling(pageView, const Offset(0, 500), 1800);
      await tester.pumpAndSettle();
      expect(find.text('SHLOK 1.2'), findsOneWidget);
    },
  );

  testWidgets(
    'E2E Flow 2: Instant switching across all 9 offline languages + Insight comparison sheet',
    (tester) async {
      setPhoneViewport(tester);
      SharedPreferences.setMockInitialValues({});
      await completeOnboarding(tester); // Discovery starts at iconic BG 2.47

      expect(find.text('SHLOK 2.47'), findsOneWidget);
      expect(find.text('EN'), findsOneWidget);

      // Switch through Gujarati, Marathi, Hindi, Tamil, Telugu, Kannada, Bengali, Sanskrit, English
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
        // Tap top-right language switcher pill
        await tester.tap(find.byIcon(Icons.translate_rounded).first);
        await tester.pumpAndSettle();
        expect(find.text('Choose Shlok Language'), findsOneWidget);

        await tester.tap(find.text(lang.nativeName).last);
        await tester.pumpAndSettle();
        expect(find.text(lang.shortBadge), findsOneWidget);
      }

      // Open Insight & Compare Languages sheet
      await tester.tap(find.text('Insight & Compare Languages'));
      await tester.pumpAndSettle();
      expect(find.textContaining('BG 2.47'), findsWidgets);

      final insightScrollable = find.descendant(
        of: find.byKey(const ValueKey('insight_sheet_list')),
        matching: find.byType(Scrollable),
      );
      await tester.scrollUntilVisible(
        find.text('Change'),
        120,
        scrollable: insightScrollable,
      );

      // Change comparison language inside Insight sheet to Marathi
      await tester.tap(find.text('Change'));
      await tester.pumpAndSettle();
      expect(find.text('Compare With Language'), findsOneWidget);
      await tester.tap(find.text('मराठी').last);
      await tester.pumpAndSettle();
      expect(find.text('COMPARE IN मराठी'), findsOneWidget);

      // Scroll down inside the Insight sheet to verify commentary section
      await tester.scrollUntilVisible(
        find.text('DEEPER INSIGHT'),
        150,
        scrollable: insightScrollable,
      );
      expect(find.text('DEEPER INSIGHT'), findsOneWidget);

      // Dismiss Insight sheet
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
    },
  );

  testWidgets(
    'E2E Flow 3: Save bookmark, Pin to Widget, Chapters jump & offline search recovery',
    (tester) async {
      setPhoneViewport(tester);
      SharedPreferences.setMockInitialValues({});
      await completeOnboarding(tester);

      // Save BG 2.47 from right rail
      await tester.tap(find.byTooltip('Save Shlok'));
      await tester.pumpAndSettle();

      // Pin BG 2.47 to Home Screen Widget from right rail
      await tester.tap(find.byTooltip('Pin to Home Widget'));
      await tester.pumpAndSettle();
      expect(
        find.text('BG 2.47 pinned to your Home Screen widget'),
        findsOneWidget,
      );

      // Navigate to Saved tab
      await tester.tap(find.byTooltip('Saved'));
      await tester.pumpAndSettle();
      expect(find.text('Sanctuary'), findsOneWidget);
      expect(find.text("TODAY'S SHLOK"), findsOneWidget);
      expect(find.textContaining('BG 2.47'), findsWidgets);

      // Navigate to Chapters tab
      await tester.tap(find.byTooltip('Chapters'));
      await tester.pumpAndSettle();
      expect(find.text('Chapters'), findsWidgets);

      // Search for non-existent query -> verify empty state + Clear Search recovery
      await tester.enterText(find.byType(TextField), 'zzzznotfound');
      await tester.pumpAndSettle();
      expect(
        find.text('No matching shloks found for "zzzznotfound"'),
        findsOneWidget,
      );
      await tester.tap(find.text('Clear Search'));
      await tester.pumpAndSettle();

      // Search for "18.66" and jump directly to Shlok 18.66 in Feed
      await tester.enterText(find.byType(TextField), '18.66');
      await tester.pumpAndSettle();
      expect(find.textContaining('BG 18.66'), findsOneWidget);
      await tester.tap(find.textContaining('BG 18.66').first);
      await tester.pumpAndSettle();

      // Should land back on Feed at SHLOK 18.66!
      expect(find.text('SHLOK 18.66'), findsOneWidget);
    },
  );

  testWidgets(
    'E2E Flow 4: All 5 themes, 130% font scale on compact 320x568 viewport (zero overflow), and cold-restart persistence',
    (tester) async {
      // Compact iPhone SE viewport to ruthlessly catch any RenderFlex overflow!
      setPhoneViewport(tester, logicalSize: const Size(320, 568), dpr: 2.0);
      SharedPreferences.setMockInitialValues({});
      await completeOnboarding(
        tester,
        languageNativeName: 'ગુજરાતી',
        sequential: false,
      );

      // Open Style sheet and cycle all 5 themes + max font scale
      await tester.tap(find.byTooltip('Reading Style & Themes'));
      await tester.pumpAndSettle();
      expect(find.text('Reading Experience'), findsOneWidget);

      for (final preset in GitaThemePreset.values) {
        final themeList = find.descendant(
          of: find.byKey(const ValueKey('theme_preset_list')),
          matching: find.byType(Scrollable),
        );
        await tester.scrollUntilVisible(
          find.text(preset.label),
          80,
          scrollable: themeList,
        );
        await tester.tap(find.text(preset.label));
        await tester.pumpAndSettle();
      }

      // Drag font size slider to 130% max
      final slider = find.byType(Slider);
      await tester.drag(slider, const Offset(120, 0));
      await tester.pumpAndSettle();

      // Close sheet
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();

      // Visit every tab at 320x568 with 130% font scale -> zero overflow exceptions!
      for (final tab in ['Chapters', 'Saved', 'Widget', 'Shlok']) {
        await tester.tap(find.byTooltip(tab));
        await tester.pumpAndSettle();
      }

      // Cold restart: recreate BhagavadGitaApp from persisted SharedPreferences
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      await tester.pumpWidget(const BhagavadGitaApp());
      await tester.pumpAndSettle();

      // Should bypass onboarding and restore Gujarati + Pure Obsidian theme
      expect(find.text('Bhagavad Gita,\none shlok at a time.'), findsNothing);
      expect(find.text('ગુજ'), findsOneWidget);
    },
  );

  testWidgets(
    'E2E Flow 5: 8-Device Responsive Matrix (Compact 320x568 -> Pro Max -> iPad -> 1280x800 Landscape/Web)',
    (tester) async {
      await tester.runAsync(() async {
        await GitaRepository.instance.ensureCoreLoaded();
        for (final lang in GitaLanguage.values) {
          await GitaRepository.instance.ensureLanguageLoaded(lang);
        }
      });

      const viewports = <Size>[
        Size(320, 568), // iPhone SE 1st Gen
        Size(360, 640), // Compact Android
        Size(375, 667), // iPhone SE 3rd Gen
        Size(393, 852), // iPhone 17
        Size(412, 915), // Pixel 8
        Size(440, 956), // iPhone 17 Pro Max
        Size(744, 1133), // iPad Mini Portrait
        Size(1280, 800), // iPad Pro Landscape / Desktop Web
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
          'gita.language.v1': 'en',
          'gita.font_scale.v1': 1.2,
        });

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();
        await tester.pumpWidget(const BhagavadGitaApp());
        await tester.pumpAndSettle();

        // Open & close Language Picker Sheet at this viewport
        await tester.tap(find.byIcon(Icons.translate_rounded).first);
        await tester.pumpAndSettle();
        expect(find.text('Choose Shlok Language'), findsOneWidget);
        await tester.tap(find.byTooltip('Close'));
        await tester.pumpAndSettle();

        // Open & close Style Sheet at this viewport
        await tester.tap(find.byTooltip('Reading Style & Themes'));
        await tester.pumpAndSettle();
        expect(find.text('Reading Experience'), findsOneWidget);
        await tester.tap(find.byTooltip('Close'));
        await tester.pumpAndSettle();

        // Open & close Insight Sheet at this viewport
        await tester.tap(find.text('Insight & Compare Languages'));
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('Close'));
        await tester.pumpAndSettle();

        // Visit all 4 tabs at this viewport
        for (final tab in ['Chapters', 'Saved', 'Widget', 'Shlok']) {
          await tester.tap(find.byTooltip(tab));
          await tester.pumpAndSettle();
        }
      }
    },
  );
}
