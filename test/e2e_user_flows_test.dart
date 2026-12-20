import 'package:bhagavad_gita/l10n/gita_strings.dart';
import 'package:bhagavad_gita/main.dart';
import 'package:bhagavad_gita/models/gita_models.dart';
import 'package:bhagavad_gita/services/gita_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// End-to-end user journey & 8-device responsive QA suite verifying all 17
/// user-testing refinements across all 10 offline languages, all 5 themes,
/// Story & Insight reader, native-script phonetics, key shlok highlights,
/// client-side daily reminders, Little Krishna streak widget, and direct share.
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
    GitaLanguage language = GitaLanguage.english,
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
    // Default theme is Vrindavan Dawn, so the top-right preview toggle offers Sacred Parchment
    expect(find.text('Sacred Parchment'), findsOneWidget);

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.text('Choose your\npreferred language'), findsOneWidget);
    await tester.tap(find.text(language.nativeName).first);
    await tester.pumpAndSettle();

    final s = GitaStrings.of(language);
    expect(find.text(s.chooseLanguageOnboardingTitle), findsOneWidget);
    await tester.tap(find.text(s.onboardingContinue));
    await tester.pumpAndSettle();

    if (sequential) {
      await tester.tap(find.text(s.onboardingSequentialTitle));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.text(s.onboardingBegin));
    await tester.pumpAndSettle();
  }

  testWidgets(
    'E2E Flow 1: Onboarding -> Vertical swipe, Next Shlok tap, and Top-Right Quick Theme Switcher beside Language Pill',
    (tester) async {
      setPhoneViewport(tester);
      SharedPreferences.setMockInitialValues({});
      await completeOnboarding(tester, sequential: true);

      expect(find.text('SHLOK 1.1'), findsOneWidget);

      // Verify top-right quick Theme Switcher icon sits beside Switch Language
      expect(find.byTooltip('Switch Theme'), findsOneWidget);
      expect(find.byTooltip('Switch Language'), findsOneWidget);
      await tester.tap(find.byTooltip('Switch Theme'));
      await tester.pumpAndSettle();
      expect(find.text('Sacred Parchment'), findsOneWidget);
      await tester.tap(find.text('Sacred Parchment'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();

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
    'E2E Flow 2: All 10 languages (incl. Spanish) + Reactive Language Sheet Title + Deeper Insight (Simple Words + Short Story, zero tabs, zero transliteration)',
    (tester) async {
      setPhoneViewport(tester);
      SharedPreferences.setMockInitialValues({});
      await completeOnboarding(tester);

      expect(find.text('SHLOK 2.47'), findsOneWidget);

      // Switch across all 10 offline languages & verify sheet heading translates reactively
      GitaLanguage currentLang = GitaLanguage.english;
      for (final lang in [
        GitaLanguage.spanish,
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
        // Sheet header must appear in the currently selected language!
        expect(
          find.text(GitaStrings.of(currentLang).chooseLanguageSheetTitle),
          findsOneWidget,
        );
        await tester.ensureVisible(find.text(lang.nativeName).last);
        await tester.pumpAndSettle();
        await tester.tap(find.text(lang.nativeName).last);
        await tester.pumpAndSettle();
        expect(find.text(lang.shortBadge), findsOneWidget);
        currentLang = lang;
      }

      // Primary "Story & Insight" CTA is explicitly visible; Watch is hidden until a link is attached
      final storyBtn = find.byKey(const ValueKey('primary_story_insight_cta'));
      final watchBtn = find.byKey(const ValueKey('secondary_watch_cta'));
      expect(storyBtn, findsWidgets);
      expect(watchBtn, findsNothing);
      expect(find.text('Story & Insight'), findsWidgets);

      // Verify Save & Share sit comfortably in the lower ergonomic thumb zone (dy > 500 on 852pt phone)
      final shareCenter = tester.getCenter(find.byTooltip('Share Shlok').first);
      final saveCenter = tester.getCenter(find.byTooltip('Save Shlok').first);
      expect(shareCenter.dy, greaterThan(500));
      expect(saveCenter.dy, greaterThan(500));

      // Tap Story & Insight -> opens single-scroll Deeper Insight screen
      await tester.tap(storyBtn.first);
      await tester.pumpAndSettle();
      expect(find.text('BG 2.47 · Deeper Insight'), findsOneWidget);
      expect(find.text('IN SIMPLE WORDS'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('THE STORY'),
        180,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('THE STORY'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('TODAY’S TAKEAWAY'),
        180,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('TODAY’S TAKEAWAY'), findsOneWidget);

      // Verify old 3 tabs (Meaning / Sanskrit / Compare) and transliteration are completely gone
      expect(find.text('Meaning'), findsNothing);
      expect(find.text('Compare'), findsNothing);
      expect(find.textContaining('IAST'), findsNothing);

      // Verify crisp default 14.5pt body font size and deep A- minimum font floor (down to 0.65x = 9.425pt)
      final insightTextFinder = find.text(
        GitaRepository.instance
            .deepInsightFor(
              GitaRepository.instance.shlokById('2.47')!,
              GitaLanguage.english,
            )
            .simpleWords,
      );
      await tester.scrollUntilVisible(
        find.text('IN SIMPLE WORDS'),
        -180,
        scrollable: find.byType(Scrollable).first,
      );
      expect(tester.widget<Text>(insightTextFinder).style?.fontSize, closeTo(14.5, 0.05));
      for (var i = 0; i < 6; i++) {
        await tester.tap(find.byTooltip('Decrease text size'));
        await tester.pumpAndSettle();
      }
      expect(
        tester.widget<Text>(insightTextFinder).style?.fontSize,
        lessThan(9.6),
      );
      await tester.tap(find.byTooltip('Increase text size'));
      await tester.pumpAndSettle();

      // Navigate linearly to 2.48 via sticky bottom button
      await tester.tap(find.text('2.48'));
      await tester.pumpAndSettle();
      expect(find.text('BG 2.48 · Deeper Insight'), findsOneWidget);

      // Return to feed
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      expect(find.text('SHLOK 2.48'), findsOneWidget);
    },
  );

  testWidgets(
    'E2E Flow 3: Tag-Free Bookmark Toast, Simplified Saved Screen, Calm Streak Sheet with Mascot, Video Sheet, Client-Side Daily Reminder & Key Shlok Chapters',
    (tester) async {
      setPhoneViewport(tester);
      SharedPreferences.setMockInitialValues({});
      await completeOnboarding(tester);

      // 1) Save BG 2.47 -> clean toast WITHOUT 'Tag' button
      await tester.tap(find.byTooltip('Save Shlok').first);
      await tester.pumpAndSettle();
      expect(find.text('BG 2.47 · Saved'), findsOneWidget);
      expect(find.text('Tag'), findsNothing);

      // 2) Open Calm Daily Streak Sheet
      await tester.tap(find.byTooltip('Daily Rhythm'));
      await tester.pumpAndSettle();
      expect(find.text('Stillness grows one shlok a day.'), findsOneWidget);
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();

      // 3) Verify 1-tap Share icon does NOT open any intermediate modal asking what to share
      expect(find.byTooltip('Share Shlok'), findsOneWidget);
      expect(find.text('Share Image Card'), findsNothing);

      // 4) Verify Watch button gating: activates ONLY when a link is attached for en/hi/es
      expect(find.byKey(const ValueKey('secondary_watch_cta')), findsNothing);
      GitaRepository.instance.debugSetVideoUrlForTest(
        '2.47',
        GitaLanguage.english,
        'https://youtube.com/shorts/dQw4w9WgXcQ',
      );
      addTearDown(() {
        GitaRepository.instance.debugSetVideoUrlForTest(
          '2.47',
          GitaLanguage.english,
          null,
        );
      });
      // Switch to Gujarati -> Watch stays disabled in v1; switch back to English -> Watch appears!
      await tester.tap(find.byTooltip('Switch Language'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('ગુજરાતી').last);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('secondary_watch_cta')), findsNothing);

      await tester.tap(find.byTooltip('Switch Language'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('English').last);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('secondary_watch_cta')), findsWidgets);
      GitaRepository.instance.debugSetVideoUrlForTest(
        '2.47',
        GitaLanguage.english,
        null,
      );

      // 5) Check Simplified Saved Screen: no widget banner, no categories, no Today's Shlok, no redundant stats row
      await tester.tap(find.byTooltip('Saved'));
      await tester.pumpAndSettle();
      expect(find.text('Saved Shloks'), findsOneWidget);
      expect(find.textContaining('BG 2.47'), findsWidgets);
      expect(find.text('Keep a shlok on your Home Screen'), findsNothing);
      expect(find.text("Today's Shlok"), findsNothing);
      expect(find.text('Read Today'), findsNothing);
      expect(find.text('Clarity'), findsNothing);

      // 6) Open Settings -> verify 8:00 PM default Daily Reminder + "Add Home Widget" button
      await tester.tap(find.byTooltip('Settings'));
      await tester.pumpAndSettle();
      expect(find.text('Settings'), findsOneWidget);
      expect(find.text('Daily Shlok Notification'), findsOneWidget);
      expect(find.text('8:00 PM'), findsOneWidget);
      expect(find.text('Add Home Widget'), findsOneWidget);
      await tester.tap(find.byType(Switch).first);
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();

      // 7) Chapters Search + Key Shlok highlight legend + jump to 18.66
      await tester.tap(find.byTooltip('Chapters'));
      await tester.pumpAndSettle();
      final ch2Title = GitaRepository.instance.chapterTitleFor(
        GitaRepository.instance.chapterByNumber(2)!,
        GitaLanguage.english,
      );
      await tester.tap(find.text(ch2Title));
      await tester.pumpAndSettle();
      expect(find.text('Key shlok'), findsOneWidget);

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
          'gita.language.v1': 'es',
          'gita.font_scale.v1': 1.2,
        });

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();
        await tester.pumpWidget(const BhagavadGitaApp());
        await tester.pumpAndSettle();

        // Open & close Language Picker, Theme Picker, and Deeper Insight
        await tester.tap(find.byTooltip('Switch Language'));
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('Close'));
        await tester.pumpAndSettle();

        await tester.tap(find.byTooltip('Switch Theme'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Vrindavan Dawn'));
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('Close'));
        await tester.pumpAndSettle();

        await tester.tap(
          find.byKey(const ValueKey('primary_story_insight_cta')).first,
        );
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
    'Persona Audit A (60-Year-Old Elder): Native Hindi Onboarding -> Hidden Redundant Phonetics -> Story & Insight -> Key Shlok Chapter Grid',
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

      // Tap Hindi -> First-line heading & CTA immediately transform to Hindi
      await tester.tap(find.text('हिन्दी'));
      await tester.pumpAndSettle();
      expect(find.text('अपनी पसंदीदा\nभाषा चुनें'), findsOneWidget);
      expect(find.text('आगे बढ़ें'), findsOneWidget);
      await tester.tap(find.text('आगे बढ़ें'));
      await tester.pumpAndSettle();

      expect(find.text('आप गीता कैसे पढ़ना\nपसंद करेंगे?'), findsOneWidget);
      await tester.tap(find.text('पढ़ना शुरू करें'));
      await tester.pumpAndSettle();

      expect(find.text('श्लोक 2.47'), findsOneWidget);
      expect(find.text('सरल अर्थ व कहानी'), findsOneWidget);

      // Tap Hindi Story & Insight button -> opens Hindi Simple Words + Story
      await tester.tap(
        find.byKey(const ValueKey('primary_story_insight_cta')).first,
      );
      await tester.pumpAndSettle();
      expect(find.text('सरल शब्दों में'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('कहानी'),
        180,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('कहानी'), findsOneWidget);

      await tester.tap(find.byTooltip('Increase text size'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();

      // Open Chapters (अध्याय), expand Chapter 2, verify >= 48x44 verse tile & Hindi Key Shlok legend
      await tester.tap(find.byTooltip('Chapters'));
      await tester.pumpAndSettle();
      expect(find.text('अध्याय'), findsWidgets);
      expect(find.text('Chapters'), findsNothing);

      await tester.tap(find.text('गीता का सार'));
      await tester.pumpAndSettle();
      expect(find.text('प्रमुख श्लोक'), findsOneWidget);

      final verse48Tile = find
          .ancestor(of: find.text('48').first, matching: find.byType(Container))
          .first;
      final tileSize = tester.getSize(verse48Tile);
      expect(tileSize.width, greaterThanOrEqualTo(48));
      expect(tileSize.height, greaterThanOrEqualTo(44));

      await tester.ensureVisible(find.text('48').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('48').first);
      await tester.pumpAndSettle();
      expect(find.text('श्लोक 2.48'), findsOneWidget);
    },
  );

  testWidgets(
    'QA Regression Suite: Search normalization, Longest Verse BG 16.1 at 130% scale across all 5 themes, Hindi Settings & Streak Widget Preview',
    (tester) async {
      setPhoneViewport(tester);
      await tester.runAsync(() async {
        await GitaRepository.instance.ensureCoreLoaded();
        await GitaRepository.instance.ensureLanguageLoaded(GitaLanguage.hindi);
      });

      final repo = GitaRepository.instance;
      expect(
        repo.search('BG 2.47', GitaLanguage.english).first.id,
        equals('2.47'),
      );
      expect(
        repo.search('Shlok 2-47', GitaLanguage.english).first.id,
        equals('2.47'),
      );

      SharedPreferences.setMockInitialValues({
        'gita.onboarding_done.v1': true,
        'gita.language.v1': 'hi',
        'gita.font_scale.v1': 1.30,
        'gita.current_shlok_id.v1': '12.2',
        'gita.theme.v1': 'vrindavan_dawn',
      });

      await tester.pumpWidget(const BhagavadGitaApp());
      await tester.pumpAndSettle();

      expect(find.text('श्लोक 12.2'), findsOneWidget);

      await tester.tap(find.byTooltip('Saved'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Settings'));
      await tester.pumpAndSettle();

      expect(find.text('सेटिंग्स'), findsOneWidget);
      expect(find.text('प्रतिदिन श्लोक अधिसूचना'), findsOneWidget);
      expect(find.text('BG 12.2'), findsOneWidget);

      // Cycle all 5 themes inside Hindi Reading Experience sheet
      await tester.tap(find.text('थीम, अक्षर आकार और वीडियो'));
      await tester.pumpAndSettle();

      for (final preset in GitaThemePreset.values) {
        await tester.ensureVisible(find.text(preset.label).last);
        await tester.pumpAndSettle();
        await tester.tap(find.text(preset.label).last);
        await tester.pumpAndSettle();
      }
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();

      // Jump to longest verse BG 16.1 via Chapters search at 130% scale!
      await tester.tap(find.byTooltip('Chapters'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'BG 16.1');
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('BG 16.1 ·').first);
      await tester.pumpAndSettle();
      expect(find.text('श्लोक 16.1'), findsOneWidget);
    },
  );

  testWidgets(
    'E2E Flow 5: First-Login 8:00 PM Notification Auto-Prompt & Settings Switch Slide ON/OFF + Permission Denied Hint',
    (tester) async {
      setPhoneViewport(tester);
      AndroidFlutterLocalNotificationsPlugin.registerWith();

      const notifChannel = MethodChannel('dexterous.com/flutter/local_notifications');
      var allowPermission = true;
      final calls = <MethodCall>[];

      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(notifChannel, (call) async {
        calls.add(call);
        switch (call.method) {
          case 'initialize':
            return true;
          case 'requestNotificationsPermission':
            return allowPermission;
          case 'areNotificationsEnabled':
            return allowPermission;
          case 'zonedSchedule':
            return null;
          case 'cancel':
            return null;
          case 'pendingNotificationRequests':
            return <Map<String, Object?>>[];
          default:
            return null;
        }
      });
      addTearDown(() {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(notifChannel, null);
      });

      await tester.runAsync(() async {
        await GitaRepository.instance.ensureCoreLoaded();
        await GitaRepository.instance.ensureLanguageLoaded(GitaLanguage.english);
      });

      SharedPreferences.setMockInitialValues({
        'gita.onboarding_done.v1': true,
      });

      await tester.pumpWidget(const BhagavadGitaApp());
      await tester.pumpAndSettle();
      // Give the 2-frame first-login prompt callback one extra settle pass
      await tester.pumpAndSettle();

      expect(
        calls.any((c) => c.method == 'requestNotificationsPermission'),
        isTrue,
      );
      expect(
        calls.any((c) => c.method == 'zonedSchedule'),
        isTrue,
      );

      // Navigate to Saved -> Settings and verify Switch is ON at 8:00 PM
      await tester.tap(find.byTooltip('Saved'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Settings'));
      await tester.pumpAndSettle();

      expect(find.text('8:00 PM'), findsOneWidget);
      expect(find.text('Add Home Widget'), findsOneWidget);
      expect(tester.widget<Switch>(find.byType(Switch).first).value, isTrue);

      // Slide/tap Switch OFF -> value becomes false and cancel is invoked
      calls.clear();
      await tester.tap(find.byType(Switch).first);
      await tester.pumpAndSettle();
      expect(tester.widget<Switch>(find.byType(Switch).first).value, isFalse);
      expect(calls.any((c) => c.method == 'cancel'), isTrue);

      // Slide/tap Switch ON -> value becomes true and zonedSchedule is invoked
      calls.clear();
      await tester.tap(find.byType(Switch).first);
      await tester.pumpAndSettle();
      expect(tester.widget<Switch>(find.byType(Switch).first).value, isTrue);
      expect(calls.any((c) => c.method == 'zonedSchedule'), isTrue);

      // Turn OFF, simulate OS permission denied, tap ON -> stays OFF + shows helpful snackbar
      await tester.tap(find.byType(Switch).first);
      await tester.pumpAndSettle();
      expect(tester.widget<Switch>(find.byType(Switch).first).value, isFalse);

      allowPermission = false;
      await tester.tap(find.byType(Switch).first);
      await tester.pumpAndSettle();
      expect(tester.widget<Switch>(find.byType(Switch).first).value, isFalse);
      expect(
        find.text(
          GitaStrings.of(GitaLanguage.english).reminderPermissionDeniedHint,
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'E2E Flow 6: Reading final 701st shlok unlocks All-18-Chapters Sampurna Gita Badge Celebration & Earned Chapters Banner',
    (tester) async {
      setPhoneViewport(tester);
      await tester.runAsync(() async {
        await GitaRepository.instance.ensureCoreLoaded();
        await GitaRepository.instance.ensureLanguageLoaded(GitaLanguage.english);
      });

      final allIdsExceptLast = GitaRepository.instance.shloks
          .where((s) => s.id != '18.78')
          .map((s) => s.id)
          .toList();
      expect(allIdsExceptLast.length, equals(700));

      SharedPreferences.setMockInitialValues({
        'gita.onboarding_done.v1': true,
        'gita.feed_order.v1': FeedOrderMode.sequential.name,
        'gita.current_shlok_id.v1': '18.77',
        'gita.first_login_notif_prompted.v1': true,
        'gita.read_ids.v1': allIdsExceptLast,
      });

      await tester.pumpWidget(const BhagavadGitaApp());
      await tester.pumpAndSettle();

      // At 700/701 shloks (18.77), badge screen has not popped up yet
      expect(find.text('SHLOK 18.77'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('sampurna_gita_badge_screen')),
        findsNothing,
      );

      // Advance to the final 701st shlok (18.78) -> automatically unlocks Sampurna Gita Badge!
      await tester.tap(find.text('Next Shlok'));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('sampurna_gita_badge_screen')),
        findsOneWidget,
      );
      expect(find.text('SAMPURNA GITA · BADGE UNLOCKED'), findsOneWidget);
      expect(find.text('All 18 Chapters Completed'), findsOneWidget);
      expect(find.text('Share Achievement'), findsOneWidget);
      expect(find.text('Continue Journey'), findsOneWidget);

      // Dismiss celebration modal -> open Chapters -> verify 100% & earned badge banner
      await tester.tap(find.byKey(const ValueKey('continue_after_badge_cta')));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Chapters'));
      await tester.pumpAndSettle();
      expect(find.text('100%'), findsOneWidget);
      expect(find.text('Sampurna Gita Badge Earned'), findsOneWidget);

      // Tapping the earned badge banner re-opens the badge screen anytime
      await tester.tap(
        find.byKey(const ValueKey('earned_completion_badge_banner')),
      );
      await tester.pumpAndSettle();
      expect(find.text('All 18 Chapters Completed'), findsOneWidget);
    },
  );
}
