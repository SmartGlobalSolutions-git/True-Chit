import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../profile/about_screen.dart';
import '../../profile/help_support_screen.dart';
import '../../services/add_chit_api.dart';
import '../../services/app_session_service.dart';
import '../../services/common_form_api.dart';
import '../../widgets/bottomnav_joinchit.dart';
import '../../widgets/chit_owner_logo.dart';
import 'chit_group_details_screen.dart';
import 'new_chits_screen.dart';
import 'notifications_screen.dart';
import 'recently_viewed_screen.dart';
import 'saved_chits_manager.dart';
import 'package:true_chit/widgets/smooth_page_route.dart';
import 'package:true_chit/widgets/tr_text.dart';

class JoinChitHomeScreen extends StatefulWidget {
  final bool isNewUser;

  const JoinChitHomeScreen({
    super.key,
    this.isNewUser = false,
  });

  @override
  State<JoinChitHomeScreen> createState() => _JoinChitHomeScreenState();
}

class _JoinChitHomeScreenState extends State<JoinChitHomeScreen> {
  late bool _isNewUser;
  final int _bannerIndex = 0;
  bool _isLoadingPlans = true;
  List<Map<String, dynamic>> _recommendedPlans = [];
  String _userName = '';

  @override
  void initState() {
    super.initState();
    _isNewUser = widget.isNewUser;
    AppSessionService.setJoinChitHomeReached(true);
    _loadUserName();
    _loadRecommendedPlans();
    SavedChitsManager.loadWishlist(showLoader: false);
  }

  Future<void> _loadUserName() async {
    final mobile = (await AppSessionService.getMobile()).trim();
    final res = await CommonFormApi.selectCurrentUser();
    if (!mounted) return;
    final record = res['record'];
    var resolvedName = '';
    if (record is Map<String, dynamic>) {
      final raw = '${record['name'] ?? ''}'.trim();
      if (raw.isNotEmpty && raw.toLowerCase() != 'null') {
        resolvedName = raw;
      }
    }
    if (resolvedName.isEmpty && mobile.isNotEmpty) {
      resolvedName = mobile;
    }
    if (mounted) {
      setState(() {
        _userName = resolvedName;
      });
    }
  }

  Future<void> _loadRecommendedPlans() async {
    final result = await AddChitApi.fetchChitPlans();
    if (!mounted) return;
    setState(() {
      _isLoadingPlans = false;
      if (result.success) {
        _recommendedPlans =
            result.schemes.map((s) => s.toChitPlanMap()).toList();
      }
    });
  }

  void _onBottomNavTap(int index) {
    BottomNavJoinChit.handleNavTap(context, index, 0);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: _buildHomeBody(),
      bottomNavigationBar: BottomNavJoinChit(
        currentIndex: 0,
        onTap: _onBottomNavTap,
      ),
    );
  }

  Widget _buildHomeBody() {
    return SingleChildScrollView(
      physics: const ClampingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Top Header (Navy Background)
          _buildHeader(),

          // 2. Body Content
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 16.h),
                // Carousel Banner
                _buildGoalBanner(),
                SizedBox(height: 16.h),
                // "Why Choose TrueChit" Card
                _buildWhyChooseTrueChitCard(),
                SizedBox(height: 16.h),
                // Green/Teal 4 Metrics Card
                _buildMetricsBanner(),
                SizedBox(height: 20.h),
                // "Recommended for You" Horizontal Section
                _buildRecommendedSection(),
                SizedBox(height: 20.h),
                // Conditional Section:
                // If New User: "How to use TrueChit?"
                // If Existing User: "Recently Viewed"
                if (_isNewUser) ...[
                  _buildHowToUseSection(),
                  SizedBox(height: 20.h),
                ],
                // else ...[
                //   _buildRecentlyViewedSection(),
                //   SizedBox(height: 20.h),
                // ],
                // Quick Links Section
                _buildQuickLinksSection(),
                SizedBox(height: 28.h),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // 1. Top Header
  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      color: const Color(0xFF15468D),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 20.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Bar: Logo, Location, Notification, User Avatar
              Row(
                children: [
                  // Logo Pill
                  Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20.r),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Image.asset(
                          'assets/login_images/splash_logo.png',
                          width: 16.w,
                          height: 16.w,
                          errorBuilder: (context, error, stackTrace) => Icon(
                            Icons.change_circle_rounded,
                            size: 16.sp,
                            color: const Color(0xFF009688),
                          ),
                        ),
                        SizedBox(width: 4.w),
                        TrText(
                          'TRUECHIT',
                          style: GoogleFonts.inter(
                            fontSize: 11.5.sp,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.4,
                            color: const Color(0xFF0A2E63),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const Spacer(),

                  // Notification Bell button
                  InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        SmoothPageRoute(
                          builder: (context) => const NotificationsScreen(),
                        ),
                      );
                    },
                    borderRadius: BorderRadius.circular(20.r),
                    child: Container(
                      width: 32.w,
                      height: 32.w,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      padding: EdgeInsets.all(5.r),
                      child: Image.asset(
                        'assets/joinchit/notification_button.png',
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),

                  SizedBox(width: 10.w),

                  // Profile User Name Pill
                  InkWell(
                    onTap: () {
                      BottomNavJoinChit.handleNavTap(context, 3, 0);
                    },
                    borderRadius: BorderRadius.circular(20.r),
                    child: Container(
                      height: 32.h,
                      constraints: BoxConstraints(maxWidth: 140.w),
                      padding: EdgeInsets.symmetric(
                        horizontal: _userName.isNotEmpty ? 10.w : 8.w,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(20.r),
                        border: Border.all(color: Colors.white, width: 1.2),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.person_outline_rounded,
                            size: 16.sp,
                            color: Colors.white,
                          ),
                          if (_userName.isNotEmpty) ...[
                            SizedBox(width: 5.w),
                            Flexible(
                              child: TrText(
                                _userName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.inter(
                                  fontSize: 11.5.sp,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              SizedBox(height: 18.h),

              // Mode toggle (for testing/previewing both new and existing user states)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TrText(
                          _isNewUser
                              ? "Let's Find Your Chit Plan!"
                              : (_userName.isNotEmpty
                                  ? 'Welcome Back, $_userName!'
                                  : 'Welcome Back!'),
                          style: GoogleFonts.inter(
                            fontSize: 22.sp,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(height: 4.h),
                        TrText(
                          _isNewUser
                              ? 'Explore trusted Companies and available\nschemes near you.'
                              : 'Discover the latest chit schemes from companies\nnear you.',
                          style: GoogleFonts.inter(
                            fontSize: 12.5.sp,
                            color: const Color(0xCCFFFFFF),
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              SizedBox(height: 16.h),

              // Search Bar
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24.r),
                ),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: context.tr(
                      _isNewUser ? 'Search company...' : 'Search "company..."',
                    ),
                    hintStyle: GoogleFonts.inter(
                      fontSize: 13.5.sp,
                      color: const Color(0xFF94A3B8),
                    ),
                    prefixIcon: Icon(
                      Icons.search,
                      size: 20.sp,
                      color: const Color(0xFF94A3B8),
                    ),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 12.h,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // 2. Goal Banner Carousel
  Widget _buildGoalBanner() {
    return Column(
      children: [
        GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              SmoothPageRoute(
                settings: const RouteSettings(name: '/new_chits'),
                builder: (context) => const NewChitsScreen(),
              ),
            );
          },
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16.r),
            child: Image.asset(
              'assets/joinchit/home_banner1.png',
              width: double.infinity,
              fit: BoxFit.fitWidth,
            ),
          ),
        ),

        SizedBox(height: 8.h),

        // Carousel Indicators
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            3,
            (i) => Container(
              margin: EdgeInsets.symmetric(horizontal: 3.w),
              width: i == _bannerIndex ? 24.w : 6.w,
              height: 5.h,
              decoration: BoxDecoration(
                color: i == _bannerIndex
                    ? const Color(0xFF15468D)
                    : const Color(0xFFCBD5E1),
                borderRadius: BorderRadius.circular(3.r),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // 3. Why Choose TrueChit Card
  Widget _buildWhyChooseTrueChitCard() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16.r),
      child: Image.asset(
        'assets/joinchit/home_banner2.png',
        width: double.infinity,
        fit: BoxFit.fitWidth,
      ),
    );
  }

  // 4. Metrics Banner
  Widget _buildMetricsBanner() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14.r),
      child: Image.asset(
        'assets/joinchit/home_banner3.png',
        width: double.infinity,
        fit: BoxFit.fitWidth,
      ),
    );
  }

  // 5. Recommended for You Section
  Widget _buildRecommendedSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: TrText(
                'Recommended for You',
                style: GoogleFonts.inter(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF0F172A),
                ),
              ),
            ),
            SizedBox(width: 8.w),
            InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  SmoothPageRoute(
                    settings: const RouteSettings(name: '/new_chits'),
                    builder: (context) => const NewChitsScreen(),
                  ),
                );
              },
              child: TrText(
                'View all >',
                style: GoogleFonts.inter(
                  fontSize: 12.5.sp,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF0284C7),
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 12.h),

        // Horizontal Recommended Card List
        if (_isLoadingPlans && _recommendedPlans.isEmpty)
          SizedBox(
            height: 150.h,
            child: const Center(
              child: CircularProgressIndicator(color: Color(0xFF15468D)),
            ),
          )
        else if (_recommendedPlans.isEmpty)
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 20.h),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14.r),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: TrText(
              'No chit plans available right now.',
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 13.sp,
                color: const Color(0xFF64748B),
              ),
            ),
          )
        else
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: List.generate(_recommendedPlans.length, (index) {
                final chit = _recommendedPlans[index];
                return Padding(
                  padding: EdgeInsets.only(
                    right: index == _recommendedPlans.length - 1 ? 0 : 12.w,
                  ),
                  child: _buildRecommendedCard(chit),
                );
              }),
            ),
          ),
      ],
    );
  }

  Widget _buildFormattedAmount(
    String amount, {
    double mainSize = 17,
    double suffixSize = 13,
  }) {
    final trimmed = amount.trim();
    if (trimmed.endsWith('Chit')) {
      final numberPart = trimmed.substring(0, trimmed.length - 4).trimRight();
      return RichText(
        text: TextSpan(
          children: [
            TextSpan(
              text: '$numberPart ',
              style: GoogleFonts.inter(
                fontSize: mainSize.sp,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF102B50),
                height: 21.25 / mainSize,
              ),
            ),
            TextSpan(
              text: context.tr('Chit'),
              style: GoogleFonts.inter(
                fontSize: suffixSize.sp,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF102B50),
              ),
            ),
          ],
        ),
      );
    }
    return TrText(
      amount,
      style: GoogleFonts.inter(
        fontSize: mainSize.sp,
        fontWeight: FontWeight.w700,
        color: const Color(0xFF102B50),
        height: 21.25 / mainSize,
      ),
    );
  }

  Widget _buildRecommendedCard(Map<String, dynamic> chit) {
    final id = '${chit['id'] ?? ''}';
    final name = '${chit['companyName'] ?? '-'}';
    final location = '${chit['location'] ?? '-'}';
    final amount = '${chit['amount'] ?? '-'}';
    final tickets = '${chit['tickets'] ?? '0 tickets left'}';
    final logoUrl = '${chit['ownerLogo'] ?? ''}';
    final chitType = '${chit['chitType'] ?? 'Monthly'}';

    return Container(
      width: 318.w,
      margin: EdgeInsets.symmetric(vertical: 4.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFFEEEEEE), width: 1),
        boxShadow: const [
          BoxShadow(
            offset: Offset(0, 2),
            blurRadius: 12,
            spreadRadius: 0,
            color: Color(0x0F000000),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16.r),
        child: Stack(
          children: [
            // Top-left curved blue corner accent
            Positioned(
              top: 0,
              left: 0,
              child: Container(
                width: 46.w,
                height: 54.h,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFF1E64C8), Color(0xFF174A96)],
                  ),
                  borderRadius: BorderRadius.only(
                    bottomRight: Radius.circular(28.r),
                  ),
                ),
              ),
            ),

            Padding(
              padding: EdgeInsets.all(12.r),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Upper Row: Logo + Info + Popular pill
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Round container (Logo)
                      ChitOwnerLogo(logoUrl: logoUrl, size: 52),

                      SizedBox(width: 8.w),

                      // Company name + Location
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Image.asset(
                                  'assets/joinchit/building.png',
                                  width: 13.w,
                                  height: 13.w,
                                  fit: BoxFit.contain,
                                ),
                                SizedBox(width: 4.w),
                                Expanded(
                                  child: TrText(
                                    name,
                                    style: GoogleFonts.inter(
                                      fontSize: 10.8.sp,
                                      fontWeight: FontWeight.w700,
                                      color: const Color(0xFF102B50),
                                      height: 1.4,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                SizedBox(width: 3.w),
                                Image.asset(
                                  'assets/joinchit/verified.png',
                                  width: 13.w,
                                  height: 13.w,
                                  fit: BoxFit.contain,
                                ),
                              ],
                            ),
                            SizedBox(height: 2.h),
                            Row(
                              children: [
                                Icon(
                                  Icons.location_on,
                                  size: 12.5.sp,
                                  color: const Color(0xFF174B98),
                                ),
                                SizedBox(width: 3.w),
                                Expanded(
                                  child: TrText(
                                    location,
                                    style: GoogleFonts.inter(
                                      fontSize: 10.sp,
                                      fontWeight: FontWeight.w500,
                                      color: const Color(0xFF102B50),
                                      height: 13.5 / 10,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 6.h),
                            _buildFormattedAmount(amount),
                          ],
                        ),
                      ),

                      SizedBox(width: 6.w),

                      // Popular Tag
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 8.w,
                          vertical: 3.h,
                        ),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF5186D1), Color(0xFF47BCBA)],
                          ),
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Image.asset(
                              'assets/joinchit/premium.png',
                              width: 12.w,
                              height: 12.w,
                              fit: BoxFit.contain,
                            ),
                            SizedBox(width: 4.w),
                            TrText(
                              chitType,
                              style: GoogleFonts.inter(
                                fontSize: 10.sp,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 10.h),

                  const Divider(height: 1, color: Color(0xFFF0F0F0)),

                  SizedBox(height: 8.h),

                  // Bottom Bar: tickets + bookmark + View Details
                  Row(
                    children: [
                      TrText(
                        tickets,
                        style: GoogleFonts.inter(
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFFF04438),
                        ),
                      ),
                      const Spacer(),
                      ValueListenableBuilder<List<Map<String, dynamic>>>(
                        valueListenable: SavedChitsManager.savedListNotifier,
                        builder: (context, savedList, _) {
                          final isSaved = SavedChitsManager.isSaved(id);
                          return IconButton(
                            onPressed: () async {
                              final messenger = ScaffoldMessenger.of(context);
                              final res =
                                  await SavedChitsManager.toggleSave(chit);
                              if (!mounted) return;
                              messenger.hideCurrentSnackBar();
                              messenger.showSnackBar(
                                SnackBar(
                                  content: TrText(
                                    res.message,
                                    style: GoogleFonts.inter(fontSize: 13.sp),
                                  ),
                                  duration: const Duration(seconds: 1),
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                            },
                            icon: Icon(
                              isSaved
                                  ? Icons.bookmark_rounded
                                  : Icons.bookmark_border_rounded,
                              size: 22.sp,
                              color: isSaved
                                  ? const Color(0xFF15468D)
                                  : const Color(0xFF9E9E9E),
                            ),
                            splashRadius: 20.r,
                            padding: EdgeInsets.symmetric(horizontal: 6.w),
                            constraints: const BoxConstraints(),
                          );
                        },
                      ),
                      SizedBox(width: 6.w),
                      Container(
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                            colors: [Color(0xFF1E64C8), Color(0xFF16468D)],
                          ),
                          borderRadius: BorderRadius.circular(22.r),
                          boxShadow: const [
                            BoxShadow(
                              offset: Offset(0, 1),
                              blurRadius: 2,
                              spreadRadius: 0,
                              color: Color(0x0D000000),
                            ),
                          ],
                        ),
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              SmoothPageRoute(
                                builder: (context) => ChitGroupDetailsScreen(
                                  chitData: chit,
                                ),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            foregroundColor: Colors.white,
                            padding: EdgeInsets.symmetric(
                              horizontal: 14.w,
                              vertical: 8.h,
                            ),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(22.r),
                            ),
                            elevation: 0,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              TrText(
                                'View Details',
                                style: GoogleFonts.inter(
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              SizedBox(width: 5.w),
                              Icon(Icons.arrow_forward_rounded, size: 14.sp),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 6A. How to use TrueChit Section (New User)
  Widget _buildHowToUseSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TrText(
          'How to use TrueChit?',
          style: GoogleFonts.inter(
            fontSize: 16.sp,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF0F172A),
          ),
        ),
        SizedBox(height: 12.h),
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(16.r),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Column(
            children: [
              _buildStepItem(
                step: '01',
                icon: Icons.search,
                title: 'Search Plans',
                description: 'Find chit plans that match your needs.',
                isFirst: true,
              ),
              _buildStepItem(
                step: '02',
                icon: Icons.domain_rounded,
                title: 'Explore Companies',
                description: 'Discover trusted chit companies near you.',
              ),
              _buildStepItem(
                step: '03',
                icon: Icons.mail_outline_rounded,
                title: 'Send Enquiry',
                description: 'Submit your enquiry to the selected company.',
              ),
              _buildStepItem(
                step: '04',
                icon: Icons.groups_rounded,
                title: 'Connect with Company',
                description:
                    'Get contacted by the company for further details.',
                isLast: true,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStepItem({
    required String step,
    required IconData icon,
    required String title,
    required String description,
    bool isFirst = false,
    bool isLast = false,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Numbered Circle + Vertical Line
        Column(
          children: [
            Container(
              width: 38.w,
              height: 38.w,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF10B981), Color(0xFF059669)],
                ),
                shape: BoxShape.circle,
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Icon(icon, size: 18.sp, color: Colors.white),
                  Positioned(
                    top: 2.h,
                    right: 2.w,
                    child: Container(
                      padding: EdgeInsets.all(2.r),
                      decoration: const BoxDecoration(
                        color: Color(0xFF15468D),
                        shape: BoxShape.circle,
                      ),
                      child: TrText(
                        step,
                        style: GoogleFonts.inter(
                          fontSize: 6.5.sp,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (!isLast)
              Container(
                width: 2.w,
                height: 34.h,
                color: const Color(0xFFE2E8F0),
              ),
          ],
        ),
        SizedBox(width: 14.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TrText(
                title,
                style: GoogleFonts.inter(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF0F172A),
                ),
              ),
              SizedBox(height: 2.h),
              TrText(
                description,
                style: GoogleFonts.inter(
                  fontSize: 12.sp,
                  color: const Color(0xFF64748B),
                ),
              ),
              if (!isLast) SizedBox(height: 18.h),
            ],
          ),
        ),
      ],
    );
  }

  // 6B. Recently Viewed Section (Existing User)
  // ignore: unused_element
  Widget _buildRecentlyViewedSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: TrText(
                'Recently Viewed',
                style: GoogleFonts.inter(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF0F172A),
                ),
              ),
            ),
            SizedBox(width: 8.w),
            InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  SmoothPageRoute(
                    builder: (context) => const RecentlyViewedScreen(),
                  ),
                );
              },
              child: TrText(
                'View all >',
                style: GoogleFonts.inter(
                  fontSize: 12.5.sp,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF0284C7),
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 12.h),

        // List of 2 Recently Viewed Cards
        _buildRecentCard(
          name: 'Sri Lakshmi Chits Pvt. Ltd',
          location: 'Coimbatore, Tamil Nadu',
          amount: '1,00,000 Chit',
        ),
        SizedBox(height: 10.h),
        _buildRecentCard(
          name: 'Sri Lakshmi Chits Pvt. Ltd',
          location: 'Coimbatore, Tamil Nadu',
          amount: '2,00,000 Chit',
        ),
      ],
    );
  }

  Widget _buildRecentCard({
    required String name,
    required String location,
    required String amount,
  }) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          SmoothPageRoute(
            builder: (context) => const RecentlyViewedScreen(),
          ),
        );
      },
      borderRadius: BorderRadius.circular(16.r),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(14.r),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: const Color(0xFFEEEEEE), width: 1),
          boxShadow: const [
            BoxShadow(
              offset: Offset(0, 2),
              blurRadius: 12,
              spreadRadius: 0,
              color: Color(0x0F000000),
            ),
          ],
        ),
        child: Row(
          children: [
            // Round Company Logo
            Container(
              width: 54.w,
              height: 54.w,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(
                  color: const Color(0xFFE2E8F0),
                  width: 1.5,
                ),
              ),
              padding: EdgeInsets.all(6.r),
              child: Image.asset(
                'assets/joinchit/sri_lashmi.png',
                fit: BoxFit.contain,
              ),
            ),
            SizedBox(width: 14.w),

            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: TrText(
                          name,
                          style: GoogleFonts.inter(
                            fontSize: 13.5.sp,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF102B50),
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      SizedBox(width: 5.w),
                      Image.asset(
                        'assets/joinchit/verified.png',
                        width: 15.w,
                        height: 15.w,
                        fit: BoxFit.contain,
                      ),
                    ],
                  ),
                  SizedBox(height: 3.h),
                  Row(
                    children: [
                      Icon(
                        Icons.location_on,
                        size: 13.sp,
                        color: const Color(0xFF174B98),
                      ),
                      SizedBox(width: 3.w),
                      TrText(
                        location,
                        style: GoogleFonts.inter(
                          fontSize: 11.5.sp,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF102B50),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 4.h),
                  _buildFormattedAmount(amount, mainSize: 15.5, suffixSize: 12.5),
                ],
              ),
            ),

            Icon(
              Icons.chevron_right_rounded,
              size: 22.sp,
              color: const Color(0xFF102B50),
            ),
          ],
        ),
      ),
    );
  }

  // 7. Quick Links Section
  Widget _buildQuickLinksSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TrText(
          'Quick Links',
          style: GoogleFonts.inter(
            fontSize: 16.sp,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF102B50),
          ),
        ),
        SizedBox(height: 12.h),
        _buildQuickLinkItem(
          leading: Icon(
            Icons.info_outline_rounded,
            size: 21.sp,
            color: const Color(0xFF1953A5),
          ),
          title: 'About TrueChit',
          onTap: () {
            Navigator.push(
              context,
              SmoothPageRoute(
                builder: (context) => const AboutScreen(),
              ),
            );
          },
        ),
        SizedBox(height: 12.h),
        _buildQuickLinkItem(
          leading: Image.asset(
            'assets/joinchit/phone.png',
            width: 20.w,
            height: 20.w,
            color: const Color(0xFF1953A5),
            fit: BoxFit.contain,
          ),
          title: 'Contact Us',
          onTap: () {
            Navigator.push(
              context,
              SmoothPageRoute(
                builder: (context) => const HelpSupportScreen(),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildQuickLinkItem({
    required Widget leading,
    required String title,
    required VoidCallback onTap,
  }) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFFEEEEEE), width: 1),
        boxShadow: const [
          BoxShadow(
            offset: Offset(0, 2),
            blurRadius: 12,
            spreadRadius: 0,
            color: Color(0x0F000000),
          ),
        ],
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16.r),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 15.h),
          child: Row(
            children: [
              leading,
              SizedBox(width: 14.w),
              Expanded(
                child: TrText(
                  title,
                  style: GoogleFonts.inter(
                    fontSize: 13.5.sp,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF102B50),
                  ),
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                size: 22.sp,
                color: const Color(0xFF102B50),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
