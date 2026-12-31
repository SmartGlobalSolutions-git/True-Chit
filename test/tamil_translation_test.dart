import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:true_chit/profile/settings_screen.dart';
import 'package:true_chit/services/app_session_service.dart';
import 'package:true_chit/services/app_translation_service.dart';
import 'package:true_chit/widgets/tr_text.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const mockTaTranslations = <String, String>{
    'Settings': 'அமைப்புகள்',
    'Language': 'மொழி',
    'Select Language': 'மொழியைத் தேர்ந்தெடுக்கவும்',
    'Notifications': 'அறிவிப்புகள்',
    'Location': 'இருப்பிடம்',
    'Coimbatore': 'கோயம்புத்தூர்',
    'Current location: Coimbatore': 'தற்போதைய இருப்பிடம்: கோயம்புத்தூர்',
    'Clear Cache': 'தற்காலிக சேமிப்பை அழி',
    'Cache cleared successfully!': 'தற்காலிக சேமிப்பு வெற்றிகரமாக அழிக்கப்பட்டது!',
    'App Version': 'செயலி பதிப்பு',
    'Delete Account': 'கணக்கை நீக்கு',
    'Logout': 'வெளியேறு',
    'Language changed to Tamil': 'மொழி தமிழுக்கு மாற்றப்பட்டது',
    'Home': 'முகப்பு',
  };

  setUp(() {
    AppSessionService.resetForTesting();
    AppTranslationService.instance.resetForTesting();
    SharedPreferences.setMockInitialValues({});
  });

  test('AppTranslationService downloads/checks models, translates to Tamil, caches, and persists', () async {
    final downloadedChecks = <String>[];
    final downloadedModels = <String>[];
    final translatedInputs = <String>[];

    AppTranslationService.instance.configureForTesting(
      isModelDownloadedFn: (bcpCode) async {
        downloadedChecks.add(bcpCode);
        return bcpCode == 'en'; // Simulate Tamil model not yet downloaded
      },
      downloadModelFn: (bcpCode) async {
        downloadedModels.add(bcpCode);
        return true;
      },
      translateFn: (text) async {
        translatedInputs.add(text);
        return mockTaTranslations[text] ?? 'TA:$text';
      },
    );

    await AppTranslationService.instance.initialize();
    expect(AppTranslationService.instance.isTamil, isFalse);

    final ok = await AppTranslationService.instance.setLanguage(
      AppTranslationService.langTamil,
      preloadTexts: const ['Settings', 'Language'],
    );

    expect(ok, isTrue);
    expect(AppTranslationService.instance.isTamil, isTrue);
    expect(downloadedChecks, containsAll(<String>['en', 'ta']));
    expect(downloadedModels, contains('ta'));
    expect(translatedInputs, containsAll(<String>['Settings', 'Language']));
    expect(AppTranslationService.instance.tr('Settings'), 'அமைப்புகள்');
    expect(AppTranslationService.instance.tr('Language'), 'மொழி');

    // Should skip pure numeric/currency/URL/Tamil strings
    expect(AppTranslationService.instance.tr('12345'), '12345');
    expect(AppTranslationService.instance.tr('₹5,00,000'), '₹5,00,000');
    expect(
      AppTranslationService.instance.tr('https://truechit.in'),
      'https://truechit.in',
    );
    expect(AppTranslationService.instance.tr('தமிழ்'), 'தமிழ்');

    final prefs = await AppSessionService.prefs;
    expect(
      prefs.getString(AppTranslationService.keyAppLanguage),
      AppTranslationService.langTamil,
    );

    // Switching back to English restores English immediately
    await AppTranslationService.instance.setLanguage(
      AppTranslationService.langEnglish,
    );
    expect(AppTranslationService.instance.isTamil, isFalse);
    expect(AppTranslationService.instance.tr('Settings'), 'Settings');
  });

  testWidgets('Changing language to Tamil in SettingsScreen translates UI via ML Kit', (
    WidgetTester tester,
  ) async {
    AppTranslationService.instance.configureForTesting(
      isModelDownloadedFn: (_) async => true,
      downloadModelFn: (_) async => true,
      translateFn: (text) async => mockTaTranslations[text] ?? 'TA:$text',
    );
    await AppTranslationService.instance.initialize();

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (context, child) {
          return ListenableBuilder(
            listenable: AppTranslationService.instance,
            builder: (context, _) {
              return MaterialApp(
                locale: AppTranslationService.instance.locale,
                builder: (context, appChild) => TranslationScope(
                  notifier: AppTranslationService.instance,
                  child: appChild ?? const SizedBox.shrink(),
                ),
                home: const SettingsScreen(),
              );
            },
          );
        },
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Language'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);

    // Tap Language item
    await tester.tap(find.text('Language'));
    await tester.pumpAndSettle();

    expect(find.text('Select Language'), findsOneWidget);
    expect(find.text('Tamil (தமிழ்)'), findsOneWidget);

    // Select Tamil
    await tester.tap(find.text('Tamil (தமிழ்)'));
    await tester.pumpAndSettle();

    // SettingsScreen should now display Tamil translations
    expect(AppTranslationService.instance.isTamil, isTrue);
    expect(find.text('அமைப்புகள்'), findsOneWidget);
    expect(find.text('மொழி'), findsOneWidget);
    expect(find.text('தமிழ்'), findsOneWidget);
    expect(find.text('அறிவிப்புகள்'), findsOneWidget);
    expect(find.text('வெளியேறு'), findsOneWidget);

    // Switch back to English
    await tester.tap(find.text('மொழி'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();

    expect(AppTranslationService.instance.isTamil, isFalse);
    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Language'), findsOneWidget);
  });
}
