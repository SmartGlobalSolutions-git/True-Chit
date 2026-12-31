import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';
import 'package:true_chit/widgets/smooth_page_route.dart';
import 'login_screen.dart';
import '../widgets/tr_text.dart';

class OnboardScreen extends StatefulWidget {
  const OnboardScreen({super.key});

  @override
  State<OnboardScreen> createState() => _OnboardScreenState();
}

class _OnboardScreenState extends State<OnboardScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  void _onPageChanged(int index) {
    setState(() {
      _currentPage = index;
    });
  }

  void _nextPage() {
    if (_currentPage < 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    } else {
      _goToLogin();
    }
  }

  void _goToLogin() {
    Navigator.pushReplacement(
      context,
      SmoothFadePageRoute(
        builder: (context) => const LoginScreen(),
        duration: const Duration(milliseconds: 350),
      ),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // 1. Blue gradient background with wave curve at the bottom (~48% height)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: screenHeight * 0.48,
            child: ClipPath(
              clipper: OnboardWaveClipper(),
              child: Container(
                decoration: const BoxDecoration(
                  gradient: AppColors.appGradient,
                ),
                child: Opacity(
                  opacity: 0.3,
                  child: Image.asset(
                    'assets/login_images/background.png',
                    fit: BoxFit.cover,
                    alignment: Alignment.topCenter,
                  ),
                ),
              ),
            ),
          ),

          // 2. PageView containing the illustration (overlapping the background boundary in half)
          // and bottom content (title, subtitle, buttons)
          PageView(
            controller: _pageController,
            onPageChanged: _onPageChanged,
            children: [
              _buildOnboardPage(
                pageIndex: 0,
                imagePath: 'assets/login_images/onboard1.png',
                imageHeight: 360.h,
                titleSpan1: 'Join Chits\n',
                titleSpan2: 'with Trusted People',
                subtitle:
                    'Explore trusted chit groups and find plans that match your financial needs.',
                buttonWidget: SizedBox(
                  width: double.infinity,
                  height: 50.h,
                  child: ElevatedButton(
                    onPressed: _nextPage,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryBlue,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25.r),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        TrText(
                          'Next',
                          style: GoogleFonts.inter(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(width: 8.w),
                        Icon(
                          Icons.arrow_forward,
                          size: 16.sp,
                          color: Colors.white,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              _buildOnboardPage(
                pageIndex: 1,
                imagePath: 'assets/login_images/onboard2.png',
                imageHeight: 360.h,
                titleSpan1: 'List your Chit Schemes\n',
                titleSpan2: 'on True Chit',
                subtitle:
                    'Showcase your chit plans, reach more customers, and grow your business with ease.',
                buttonWidget: SwipeToGetStartedButton(
                  onSwipeComplete: _goToLogin,
                ),
              ),
            ],
          ),

          // 3. Top Header: Segmented Progress Bar and "Skip" button below it
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(height: 30.h),
                // Top Progress indicator bar
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: Row(
                    children: [
                      // Segment 1 (always active teal)
                      Expanded(
                        child: Container(
                          height: 4.h,
                          decoration: BoxDecoration(
                            color: Color(0xFF26BAB7),
                            borderRadius: BorderRadius.circular(2.r),
                          ),
                        ),
                      ),
                      SizedBox(width: 8.w),
                      // Segment 2 (active teal on page 2, light translucent on page 1)
                      Expanded(
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          height: 4.h,
                          decoration: BoxDecoration(
                            color: _currentPage >= 1
                                ? Color(0xFF26BAB7)
                                : const Color(0xFFD4D4D4),
                            borderRadius: BorderRadius.circular(2.r),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 15.h),

                // "Skip" button placed BELOW the tap bar on the right side
                Padding(
                  padding: EdgeInsets.only(right: 24.w),
                  child: AnimatedOpacity(
                    opacity: _currentPage == 0 ? 1.0 : 0.0,
                    duration: const Duration(milliseconds: 200),
                    child: IgnorePointer(
                      ignoring: _currentPage != 0,
                      child: GestureDetector(
                        onTap: _goToLogin,
                        behavior: HitTestBehavior.opaque,
                        child: TrText(
                          'Skip',
                          style: GoogleFonts.inter(
                            color: Colors.white,
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOnboardPage({
    required int pageIndex,
    required String imagePath,
    required String titleSpan1,
    required String titleSpan2,
    required String subtitle,
    required Widget buttonWidget,
    double? imageHeight,
  }) {
    return SafeArea(
      child: Column(
        children: [
          // Upper space for top bar & skip button
          SizedBox(height: 80.h),

          // Illustration artwork with exact same fixed height on both pages
          SizedBox(
            height: imageHeight ?? 360.h,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 10.w),
              child: Image.asset(imagePath, fit: BoxFit.contain),
            ),
          ),

          SizedBox(height: 30.h),

          // Title with exact same fixed height on both pages
          SizedBox(
            height: 60.h,
            child: Center(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                child: RichText(
                  textAlign: TextAlign.center,
                  text: TextSpan(
                    style: GoogleFonts.inter(
                      fontSize: context.scaledFontSize(22.sp),
                      fontWeight: FontWeight.w700,
                      height: 1.4,
                    ),
                    children: [
                      TextSpan(
                        text: context.tr(titleSpan1),
                        style: const TextStyle(color: AppColors.primaryBlue),
                      ),
                      TextSpan(
                        text: context.tr(titleSpan2),
                        style: const TextStyle(color: AppColors.teal),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          SizedBox(height: 15.h),

          // Subtitle with exact same fixed height on both pages
          SizedBox(
            height: 48.h,
            child: Center(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                child: TrText(
                  subtitle,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.inter(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w400,
                    color: AppColors.textMuted,
                    height: 1.45,
                  ),
                ),
              ),
            ),
          ),

          SizedBox(height: 60.h),

          // Action Button (Next or Swipe To Get Started) with exact same fixed height
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 24.w),
            child: SizedBox(height: 50.h, child: buttonWidget),
          ),
          SizedBox(height: 16.h),
        ],
      ),
    );
  }
}

// ========================================================
// Custom Wave Clipper for Onboarding Screen Background
// Curves gently across the middle of the illustration artwork
// ========================================================
class OnboardWaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    Path path = Path();
    path.lineTo(0, size.height * 0.94);

    // Smooth wave from left to right matching the Figma screen
    path.quadraticBezierTo(
      size.width * 0.28,
      size.height * 1.02,
      size.width * 0.58,
      size.height * 0.92,
    );
    path.quadraticBezierTo(
      size.width * 0.82,
      size.height * 0.84,
      size.width,
      size.height * 0.91,
    );

    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}

// ========================================================
// Swipe to Get Started Button (Slide arrow from left to right)
// ========================================================
class SwipeToGetStartedButton extends StatefulWidget {
  final VoidCallback onSwipeComplete;

  const SwipeToGetStartedButton({super.key, required this.onSwipeComplete});

  @override
  State<SwipeToGetStartedButton> createState() =>
      _SwipeToGetStartedButtonState();
}

class _SwipeToGetStartedButtonState extends State<SwipeToGetStartedButton>
    with SingleTickerProviderStateMixin {
  double _dragOffset = 0.0;
  bool _isCompleted = false;
  late AnimationController _animationController;
  late Animation<double> _resetAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );
    _animationController.addListener(() {
      setState(() {
        _dragOffset = _resetAnimation.value;
      });
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _onDragUpdate(DragUpdateDetails details, double maxDrag) {
    if (_isCompleted) return;
    setState(() {
      _dragOffset = (_dragOffset + details.delta.dx).clamp(0.0, maxDrag);
    });
  }

  void _onDragEnd(DragEndDetails details, double maxDrag) {
    if (_isCompleted) return;

    // Trigger complete if dragged over 70% or swiped with velocity
    if (_dragOffset >= maxDrag * 0.65 ||
        (details.primaryVelocity != null && details.primaryVelocity! > 250)) {
      _animateToCompletion(maxDrag);
    } else {
      _animateToStart();
    }
  }

  void _animateToCompletion(double maxDrag) {
    setState(() {
      _isCompleted = true;
    });
    _resetAnimation = Tween<double>(begin: _dragOffset, end: maxDrag).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );
    _animationController.forward(from: 0.0).then((_) {
      widget.onSwipeComplete();
    });
  }

  void _animateToStart() {
    _resetAnimation = Tween<double>(begin: _dragOffset, end: 0.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutBack),
    );
    _animationController.forward(from: 0.0);
  }

  @override
  Widget build(BuildContext context) {
    const double buttonHeight = 50.0;
    const double knobMargin = 4.0;
    const double knobSize = buttonHeight - (knobMargin * 2); // 42.0

    return LayoutBuilder(
      builder: (context, constraints) {
        final double maxDrag =
            constraints.maxWidth - knobSize.h - (knobMargin.w * 2);

        return GestureDetector(
          // Allow tap on the button to also trigger smooth slide and completion
          onTap: () {
            if (!_isCompleted) {
              _animateToCompletion(maxDrag);
            }
          },
          child: Container(
            height: buttonHeight.h,
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColors.primaryBlue,
              borderRadius: BorderRadius.circular(25.r),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Centered "Get Started" text (fades as knob slides over it)
                Opacity(
                  opacity: (1.0 - (_dragOffset / (maxDrag > 0 ? maxDrag : 1.0)))
                      .clamp(0.0, 1.0),
                  child: TrText(
                    'Get Started',
                    style: GoogleFonts.inter(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),

                // Double chevron icon on right
                Positioned(
                  right: 16.w,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.keyboard_double_arrow_right,
                        color: const Color(0xFF93C5FD),
                        size: 22.sp,
                      ),
                    ],
                  ),
                ),

                // Draggable / Swipable White Circle Knob
                Positioned(
                  left: knobMargin.w + _dragOffset,
                  child: GestureDetector(
                    onHorizontalDragUpdate: (details) =>
                        _onDragUpdate(details, maxDrag),
                    onHorizontalDragEnd: (details) =>
                        _onDragEnd(details, maxDrag),
                    child: Container(
                      width: knobSize.h,
                      height: knobSize.h,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Color(0x33000000),
                            blurRadius: 6,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.arrow_forward,
                        color: AppColors.primaryBlue,
                        size: 20.sp,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
