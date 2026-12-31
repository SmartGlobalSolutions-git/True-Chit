import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:true_chit/company_registration/register_steps/dashboard.dart';
import 'package:true_chit/company_registration/register_steps/step1.dart';
import 'package:true_chit/constants/app_colors.dart';
import 'package:true_chit/join_chit/joinchit_screens/join_chit_home_screen.dart';
import 'package:true_chit/services/app_session_service.dart';
import 'package:true_chit/services/version_api.dart';
import 'package:true_chit/widgets/smooth_page_route.dart';
import 'category_selection_screen.dart';
import 'onboard_screen.dart';
import '../widgets/tr_text.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _logoReveal;
  late Animation<double> _logoFade;
  late Animation<Offset> _nameSlide;
  late Animation<double> _nameFade;
  late final Future<Map<String, dynamic>> _versionCheckFuture;
  Timer? _navTimer;
  bool _isHandlingPostSplash = false;
  bool _hasNavigated = false;
  bool _isUpdateDialogOpen = false;

  @override
  void initState() {
    super.initState();

    // Start version check alongside splash animation
    _versionCheckFuture = VersionApi.checkVersion();

    // Initialize real-time location (lt/ln), device_id, token, url, cid into SharedPreferences
    WidgetsBinding.instance.addPostFrameCallback((_) {
      AppSessionService.initializeAppContext();
    });

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3400),
    );

    // 1. Logo reveals anticlockwise starting from top center (0% - 50%)
    _logoReveal = Tween<double>(begin: 0.05, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.50, curve: Curves.easeInOutCubic),
      ),
    );

    _logoFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.12, curve: Curves.easeIn),
      ),
    );

    // 2. Name slides in from left to right and settles centered below logo (50% - 88%)
    _nameSlide = Tween<Offset>(
      begin: const Offset(-1.5, 0.0),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.50, 0.88, curve: Curves.easeOutCubic),
      ),
    );

    _nameFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.50, 0.72, curve: Curves.easeIn),
      ),
    );

    _controller.forward();

    // Auto check version and navigate to Onboard Screen after animation completes
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _navTimer = Timer(
          const Duration(milliseconds: 600),
          _handlePostSplashFlow,
        );
      }
    });
  }

  Future<void> _handlePostSplashFlow() async {
    _navTimer?.cancel();
    if (!mounted ||
        _isHandlingPostSplash ||
        _hasNavigated ||
        _isUpdateDialogOpen) {
      return;
    }

    _isHandlingPostSplash = true;
    try {
      final versionResult = await _versionCheckFuture;

      if (!mounted || _hasNavigated || _isUpdateDialogOpen) return;

      if (VersionApi.isUpdateRequired(versionResult)) {
        _showUpdateRequiredDialog(versionResult);
        return;
      }

      await _navigateNextScreen();
    } finally {
      _isHandlingPostSplash = false;
    }
  }

  Future<void> _navigateNextScreen() async {
    _navTimer?.cancel();
    if (!mounted || _hasNavigated) return;

    final loggedIn = await AppSessionService.isLoggedIn();
    final ledCat = await AppSessionService.getLedCat();
    final companyDashboardReached =
        await AppSessionService.isCompanyDashboardReached();

    if (!mounted || _hasNavigated) return;
    _hasNavigated = true;

    if (loggedIn) {
      if (ledCat == AppSessionService.ledCatJoinChit) {
        Navigator.pushReplacement(
          context,
          SmoothFadePageRoute(
            settings: const RouteSettings(name: '/join_chit_home'),
            builder: (context) => const JoinChitHomeScreen(),
            duration: const Duration(milliseconds: 400),
          ),
        );
        return;
      }

      if (ledCat == AppSessionService.ledCatCompanyRegister) {
        if (companyDashboardReached) {
          Navigator.pushReplacement(
            context,
            SmoothFadePageRoute(
              settings: const RouteSettings(name: '/company_dashboard'),
              builder: (context) => const CompanyDashboardScreen(),
              duration: const Duration(milliseconds: 400),
            ),
          );
        } else {
          Navigator.pushReplacement(
            context,
            SmoothFadePageRoute(
              builder: (context) => const Step1Screen(),
              duration: const Duration(milliseconds: 400),
            ),
          );
        }
        return;
      }

      Navigator.pushReplacement(
        context,
        SmoothFadePageRoute(
          builder: (context) => const CategorySelectionScreen(),
          duration: const Duration(milliseconds: 400),
        ),
      );
      return;
    }

    Navigator.pushReplacement(
      context,
      SmoothFadePageRoute(
        builder: (context) => const OnboardScreen(),
        duration: const Duration(milliseconds: 400),
      ),
    );
  }

  Future<void> _showUpdateRequiredDialog(
    Map<String, dynamic> versionData,
  ) async {
    _isUpdateDialogOpen = true;
    final rawMessage = versionData['message']?.toString().trim() ?? '';
    final message = rawMessage.isNotEmpty
        ? rawMessage
        : 'A new version of True Chit is available. Please update to continue.';
    final currentVersion =
        versionData['current_version']?.toString().trim() ?? '';
    final latestVersion =
        versionData['latest_version']?.toString().trim() ?? '';
    final downloadUrl = versionData['download_url']?.toString().trim() ?? '';

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        String? launchError;
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return PopScope(
              canPop: false,
              child: Dialog(
                backgroundColor: Colors.white,
                surfaceTintColor: Colors.transparent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20.r),
                ),
                insetPadding: EdgeInsets.symmetric(horizontal: 24.w),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(22.w, 26.h, 22.w, 22.h),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 60.w,
                        height: 60.w,
                        decoration: const BoxDecoration(
                          color: AppColors.categoryCircleBg,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.system_update_rounded,
                          size: 30.sp,
                          color: AppColors.primaryBlue,
                        ),
                      ),
                      SizedBox(height: 16.h),
                      TrText(
                        'Update Required',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.inter(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textDark,
                        ),
                      ),
                      SizedBox(height: 8.h),
                      TrText(
                        message,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.inter(
                          fontSize: 13.5.sp,
                          fontWeight: FontWeight.w400,
                          color: AppColors.textMuted,
                          height: 1.45,
                        ),
                      ),
                      if (currentVersion.isNotEmpty ||
                          latestVersion.isNotEmpty) ...[
                        SizedBox(height: 16.h),
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.symmetric(
                            horizontal: 14.w,
                            vertical: 10.h,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(12.r),
                            border: Border.all(color: AppColors.borderLight),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              if (currentVersion.isNotEmpty)
                                TrText(
                                  'Current: v$currentVersion',
                                  style: GoogleFonts.inter(
                                    fontSize: 12.sp,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                              if (latestVersion.isNotEmpty)
                                TrText(
                                  'Latest: v$latestVersion',
                                  style: GoogleFonts.inter(
                                    fontSize: 12.sp,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.primaryBlue,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                      SizedBox(height: 22.h),
                      Container(
                        width: double.infinity,
                        height: 46.h,
                        decoration: BoxDecoration(
                          gradient: AppColors.appGradient,
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: ElevatedButton(
                          onPressed: () async {
                            final opened =
                                await VersionApi.openDownloadUrl(downloadUrl);
                            if (!opened) {
                              if (downloadUrl.isNotEmpty) {
                                await Clipboard.setData(
                                  ClipboardData(text: downloadUrl),
                                );
                              }
                              if (!dialogContext.mounted) return;
                              setDialogState(() {
                                launchError = downloadUrl.isNotEmpty
                                    ? 'Unable to open store. Update link copied to clipboard.'
                                    : 'Update URL is unavailable right now.';
                              });
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                          ),
                          child: TrText(
                            'Update Now',
                            style: GoogleFonts.inter(
                              fontSize: 14.5.sp,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      if (launchError != null) ...[
                        SizedBox(height: 10.h),
                        TrText(
                          launchError!,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.inter(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFFDC2626),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );

    _isUpdateDialogOpen = false;
  }

  @override
  void dispose() {
    _navTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: InkWell(
        onTap: _handlePostSplashFlow, // Allow tap to skip animation if needed
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
        child: SizedBox.expand(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Circular logo: starts from top center and reveals anticlockwise
                FadeTransition(
                  opacity: _logoFade,
                  child: AnimatedBuilder(
                    animation: _logoReveal,
                    builder: (context, child) {
                      return ClipPath(
                        clipper: _AnticlockwiseRevealClipper(
                          progress: _logoReveal.value,
                        ),
                        child: child,
                      );
                    },
                    child: Image.asset(
                      'assets/login_images/splash_logo.png',
                      width: 88.w,
                      height: 88.w,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),

                SizedBox(height: 14.h),

                // Splash name slides from left to right and centers below logo
                SlideTransition(
                  position: _nameSlide,
                  child: FadeTransition(
                    opacity: _nameFade,
                    child: Image.asset(
                      'assets/login_images/splash_name.png',
                      width: 152.w,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AnticlockwiseRevealClipper extends CustomClipper<Path> {
  final double progress;

  _AnticlockwiseRevealClipper({required this.progress});

  @override
  Path getClip(Size size) {
    final path = Path();
    if (progress <= 0.0) {
      return path;
    }
    if (progress >= 0.999) {
      path.addRect(Offset.zero & size);
      return path;
    }

    final center = Offset(size.width / 2, size.height / 2);
    final radius =
        math.sqrt(size.width * size.width + size.height * size.height) / 2 + 4;
    final rect = Rect.fromCircle(center: center, radius: radius);

    // Start at top center (-pi / 2) and sweep anticlockwise (negative angle)
    const startAngle = -math.pi / 2;
    final sweepAngle = -2 * math.pi * progress;

    path.moveTo(center.dx, center.dy);
    path.arcTo(rect, startAngle, sweepAngle, false);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant _AnticlockwiseRevealClipper oldClipper) {
    return oldClipper.progress != progress;
  }
}
