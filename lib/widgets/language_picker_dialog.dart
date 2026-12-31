import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/app_translation_service.dart';
import 'tr_text.dart';

/// Displays the English / Tamil language selection dialog and triggers
/// ML Kit on-device model download + app-wide Tamil translation.
Future<void> showAppLanguageDialog(
  BuildContext context, {
  List<String> preloadTexts = const <String>[],
}) async {
  final service = AppTranslationService.instance;
  final currentCode = service.languageCode;

  final selectedCode = await showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.r),
      ),
      title: TrText(
        'Select Language',
        style: GoogleFonts.inter(
          fontSize: 17.sp,
          fontWeight: FontWeight.w700,
          color: const Color(0xFF172B4D),
        ),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10.r),
            ),
            title: Text(
              'English',
              style: GoogleFonts.inter(
                fontSize: 14.5.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
            trailing: currentCode == AppTranslationService.langEnglish
                ? const Icon(Icons.check_rounded, color: Color(0xFF15468D))
                : null,
            onTap: () => Navigator.pop(ctx, AppTranslationService.langEnglish),
          ),
          ListTile(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10.r),
            ),
            title: Text(
              'Tamil (தமிழ்)',
              style: GoogleFonts.inter(
                fontSize: 14.5.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
            trailing: currentCode == AppTranslationService.langTamil
                ? const Icon(Icons.check_rounded, color: Color(0xFF15468D))
                : null,
            onTap: () => Navigator.pop(ctx, AppTranslationService.langTamil),
          ),
        ],
      ),
    ),
  );

  if (selectedCode == null || selectedCode == currentCode || !context.mounted) {
    return;
  }

  final messenger = ScaffoldMessenger.maybeOf(context);

  if (selectedCode == AppTranslationService.langEnglish) {
    await service.setLanguage(AppTranslationService.langEnglish);
    if (!context.mounted) return;
    messenger?.hideCurrentSnackBar();
    messenger?.showSnackBar(
      SnackBar(
        content: Text(
          'Language changed to English',
          style: GoogleFonts.inter(fontSize: 13.sp),
        ),
        backgroundColor: const Color(0xFF16A34A),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
    return;
  }

  // Switching to Tamil: show progress dialog while ML Kit downloads/translates.
  BuildContext? loadingDialogContext;
  bool isSwitchingDone = false;

  if (!service.isModelReady || preloadTexts.isNotEmpty) {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (loadingCtx) {
        loadingDialogContext = loadingCtx;
        if (isSwitchingDone) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (loadingCtx.mounted) {
              Navigator.of(loadingCtx).pop();
            }
          });
        }
        return PopScope(
          canPop: false,
          child: AlertDialog(
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16.r),
            ),
            content: Padding(
              padding: EdgeInsets.symmetric(vertical: 8.h),
              child: Row(
                children: [
                  SizedBox(
                    width: 24.w,
                    height: 24.w,
                    child: const CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: Color(0xFF15468D),
                    ),
                  ),
                  SizedBox(width: 16.w),
                  Expanded(
                    child: Text(
                      'Translating app to Tamil...',
                      style: GoogleFonts.inter(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF172B4D),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  bool success = false;
  try {
    success = await service.setLanguage(
      AppTranslationService.langTamil,
      preloadTexts: preloadTexts,
    );
  } finally {
    isSwitchingDone = true;
    final dialogCtx = loadingDialogContext;
    if (dialogCtx != null && dialogCtx.mounted) {
      Navigator.of(dialogCtx).pop();
    }
  }

  if (!context.mounted) return;

  messenger?.hideCurrentSnackBar();
  if (success) {
    final msg = await service.translateNow('Language changed to Tamil');
    messenger?.showSnackBar(
      SnackBar(
        content: Text(
          msg,
          style: GoogleFonts.inter(fontSize: 13.sp),
        ),
        backgroundColor: const Color(0xFF16A34A),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  } else {
    messenger?.showSnackBar(
      SnackBar(
        content: Text(
          service.lastError ??
              'Unable to switch to Tamil. Please check your internet connection.',
          style: GoogleFonts.inter(fontSize: 13.sp),
        ),
        backgroundColor: const Color(0xFFDC2626),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
      ),
    );
  }
}
