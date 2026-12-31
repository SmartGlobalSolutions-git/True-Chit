import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'login_sections/splash_screen.dart';
import 'services/app_session_service.dart';
import 'services/app_translation_service.dart';
import 'services/push_notification_service.dart';
import 'widgets/smooth_page_route.dart';
import 'widgets/tr_text.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppSessionService.initializeBasicDefaults();
  await AppTranslationService.instance.initialize();
  await PushNotificationService.initialize();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return ListenableBuilder(
          listenable: AppTranslationService.instance,
          builder: (context, _) {
            return MaterialApp(
              title: 'TrueChit',
              debugShowCheckedModeBanner: false,
              locale: AppTranslationService.instance.locale,
              builder: (context, appChild) {
                return TranslationScope(
                  notifier: AppTranslationService.instance,
                  child: appChild ?? const SizedBox.shrink(),
                );
              },
              theme: ThemeData(
                useMaterial3: true,
                scaffoldBackgroundColor: Colors.white,
                pageTransitionsTheme: PageTransitionsTheme(
                  builders: {
                    for (final platform in TargetPlatform.values)
                      platform: const SmoothPageTransitionsBuilder(),
                  },
                ),
                textTheme: GoogleFonts.interTextTheme(
                  Theme.of(context).textTheme,
                ),
                colorScheme: ColorScheme.fromSeed(
                  seedColor: const Color(0xFF133E80),
                  primary: const Color(0xFF133E80),
                  secondary: const Color(0xFF039690),
                ),
              ),
              home: const SplashScreen(),
            );
          },
        );
      },
    );
  }
}
