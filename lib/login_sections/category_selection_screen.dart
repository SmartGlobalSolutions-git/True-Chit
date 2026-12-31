import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../company_registration/register_steps/step1.dart';
import '../constants/app_colors.dart';
import '../join_chit/joinchit_screens/join_chit_home_screen.dart';
import '../services/app_session_service.dart';
import '../services/login_api.dart';
import 'login_screen.dart';
import 'package:true_chit/widgets/smooth_page_route.dart';
import '../widgets/tr_text.dart';

class CategorySelectionScreen extends StatefulWidget {
  const CategorySelectionScreen({super.key});

  @override
  State<CategorySelectionScreen> createState() =>
      _CategorySelectionScreenState();
}

class _CategorySelectionScreenState extends State<CategorySelectionScreen> {
  // led_cat from API: 2 = Join a Chit, 1 = Company Register (List Your Chit Company)
  int? _selectedLedCat;
  bool _isSubmitting = false;

  void _onSelect(int ledCat) {
    if (_isSubmitting) return;
    setState(() {
      _selectedLedCat = ledCat;
    });
  }

  Future<void> _onContinue() async {
    final selected = _selectedLedCat;
    if (selected == null || _isSubmitting) return;

    setState(() {
      _isSubmitting = true;
    });

    final result = await LoginApi.selectCategory(ledCat: selected);
    if (!mounted) return;

    setState(() {
      _isSubmitting = false;
    });

    final hasError = result['error'] == true || result['error'] == 'true';
    if (hasError) {
      final errorMsg = (result['error_msg'] ??
              result['message'] ??
              'Unable to update category. Please try again.')
          .toString();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: TrText(
            errorMsg,
            style: GoogleFonts.inter(fontSize: 13.sp),
          ),
          backgroundColor: const Color(0xFFDC2626),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final resolvedLedCat = int.tryParse('${result['led_cat']}') ?? selected;
    await AppSessionService.setLedCat(resolvedLedCat);
    if (!mounted) return;

    if (resolvedLedCat == AppSessionService.ledCatCompanyRegister) {
      Navigator.pushAndRemoveUntil(
        context,
        SmoothPageRoute(builder: (context) => const Step1Screen()),
        (route) => false,
      );
    } else {
      Navigator.pushAndRemoveUntil(
        context,
        SmoothPageRoute(
          settings: const RouteSettings(name: '/join_chit_home'),
          builder: (context) => const JoinChitHomeScreen(),
        ),
        (route) => false,
      );
    }
  }

  void _navigateToLogin() {
    Navigator.pushAndRemoveUntil(
      context,
      SmoothPageRoute(builder: (context) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _navigateToLogin();
        }
      },
      child: Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: SizedBox(
          height: screenHeight < 812.h ? 812.h : screenHeight,
          child: Column(
            children: [
              // 1. Header Section with Gradient & Wave
              SizedBox(
                height: 340.h,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    // Gradient background with background.png overlay
                    Container(
                      width: double.infinity,
                      height: 340.h,
                      decoration: const BoxDecoration(
                        gradient: AppColors.appGradient,
                      ),
                      child: Opacity(
                        opacity: 0.35,
                        child: Image.asset(
                          'assets/login_images/background.png',
                          fit: BoxFit.cover,
                          alignment: Alignment.topCenter,
                        ),
                      ),
                    ),

                    // Header content: Back arrow + TrueChit logo pill + Title + Subtitle
                    SafeArea(
                      bottom: false,
                      child: Stack(
                        children: [
                          Positioned(
                            top: 8.h,
                            left: 8.w,
                            child: IconButton(
                              onPressed: _navigateToLogin,
                              icon: Icon(
                                Icons.arrow_back_ios_new_rounded,
                                size: 20.sp,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          Align(
                            alignment: Alignment.topCenter,
                            child: Padding(
                              padding: EdgeInsets.symmetric(horizontal: 24.w),
                              child: Column(
                                children: [
                                  SizedBox(height: 30.h),
                                  // TrueChit Logo Pill
                                  Image.asset(
                                    'assets/login_images/logo_with_name.png',
                                    height: 45.h,
                                    width: 140.w,
                                  ),
                                  SizedBox(height: 30.h),
                                  // Title
                                  TrText(
                                    'How Would You Like\nto Join?',
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.inter(
                                      fontSize: 28.sp,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                      height: 1.4,
                                    ),
                                  ),
                                  SizedBox(height: 20.h),
                                  // Subtitle
                                  TrText(
                                    'Choose how you want to explore TrueChit.',
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.inter(
                                      fontSize: 16.sp,
                                      fontWeight: FontWeight.w400,
                                      color: const Color(0xE6FFFFFF),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Wave transition at bottom of header into white section
                    Positioned(
                      bottom: -1,
                      left: 0,
                      right: 0,
                      child: ClipPath(
                        clipper: CategoryWaveClipper(),
                        child: Container(height: 48.h, color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),

              // 2. Category Selection Cards & Continue Button
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: Column(
                    children: [
                      SizedBox(height: 30.h),

                      // Card 1: Join a Chit (led_cat = 2)
                      _buildCategoryCard(
                        ledCat: AppSessionService.ledCatJoinChit,
                        iconAsset: 'assets/login_images/category_joinchit.png',
                        title: 'Join a Chit',
                        subtitle: 'Explore and join a trusted chit group',
                      ),

                      SizedBox(height: 18.h),

                      // Card 2: List Your Chit Company (led_cat = 1)
                      _buildCategoryCard(
                        ledCat: AppSessionService.ledCatCompanyRegister,
                        iconAsset:
                            'assets/login_images/category_companylist.png',
                        title: 'List Your\nChit Company',
                        subtitle:
                            'Register and list your chit\ncompany on TrueChit',
                      ),

                      const Spacer(),

                      // Continue Button
                      SizedBox(
                        width: double.infinity,
                        height: 48.h,
                        child: ElevatedButton(
                          onPressed: (_selectedLedCat != null && !_isSubmitting)
                              ? _onContinue
                              : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryBlue,
                            foregroundColor: Colors.white,
                            disabledBackgroundColor: const Color(0xFFE0E7ED),
                            disabledForegroundColor: const Color(0xFF687C98),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(26.r),
                            ),
                          ),
                          child: _isSubmitting
                              ? SizedBox(
                                  width: 22.w,
                                  height: 22.w,
                                  child: const CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2.5,
                                  ),
                                )
                              : TrText(
                                  'Continue',
                                  style: GoogleFonts.inter(
                                    fontSize: 15.sp,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                        ),
                      ),

                      SizedBox(height: 30.h),
                    ],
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

  Widget _buildCategoryCard({
    required int ledCat,
    required String iconAsset,
    required String title,
    required String subtitle,
  }) {
    final bool isSelected = _selectedLedCat == ledCat;

    return GestureDetector(
      onTap: () => _onSelect(ledCat),
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        decoration: BoxDecoration(
          color: isSelected ? null : Colors.white,
          gradient: isSelected
              ? const LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    Color(0xFF072456),
                    Color(0xFF05436E),
                    Color(0xFF017781),
                  ],
                  stops: [0.0, 0.5, 1.0],
                )
              : null,
          borderRadius: BorderRadius.circular(22.r),
          border: isSelected
              ? null
              : Border.all(color: AppColors.primaryBlue, width: 1),
          boxShadow: [
            BoxShadow(
              color: const Color(0x0D000000),
              offset: const Offset(0, 1),
              blurRadius: 2,
              spreadRadius: 0,
            ),
          ],
        ),
        child: Row(
          children: [
            // Left Container Circle
            Container(
              width: 66.w,
              height: 66.w,
              decoration: BoxDecoration(
                color: isSelected ? Colors.white : const Color(0xFFE1F0FE),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Image.asset(
                  iconAsset,
                  width: 38.w,
                  height: 38.w,
                  fit: BoxFit.contain,
                ),
              ),
            ),

            // Vertical divider line matching the UI design
            Container(
              height: 48.h,
              width: 1.w,
              margin: EdgeInsets.symmetric(horizontal: 12.w),
              color: isSelected
                  ? Colors.white.withValues(alpha: 0.85)
                  : const Color(0x509DDFCE),
            ),

            // Middle: Title and Subtitle
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  TrText(
                    title,
                    style: GoogleFonts.inter(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w700,
                      color: isSelected
                          ? Colors.white
                          : const Color(0xFF102B61),
                      height: 1.25,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  TrText(
                    subtitle,
                    style: GoogleFonts.inter(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w400,
                      color: isSelected
                          ? Colors.white.withValues(alpha: 0.9)
                          : AppColors.textMuted,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(width: 6.w),

            // Right Circle Arrow Button
            Container(
              width: 30.w,
              height: 30.w,
              decoration: BoxDecoration(
                color: isSelected ? Colors.white : const Color(0xFFE1F0FE),
                shape: BoxShape.circle,
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ]
                    : null,
              ),
              child: Icon(
                Icons.arrow_forward,
                size: 16.sp,
                color: const Color(0xFF072456),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Wave clipper for header transition matching the Figma screen
class CategoryWaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    Path path = Path();
    path.moveTo(0, size.height * 0.4);
    path.quadraticBezierTo(
      size.width * 0.25,
      0,
      size.width * 0.5,
      size.height * 0.35,
    );
    path.quadraticBezierTo(
      size.width * 0.75,
      size.height * 0.7,
      size.width,
      size.height * 0.4,
    );
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}
