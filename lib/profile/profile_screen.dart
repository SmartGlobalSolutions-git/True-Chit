import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../company_registration/enquiry/my_leads_screen.dart';
import '../company_registration/register_steps/dashboard.dart';
import '../company_registration/register_steps/registration_model.dart';
import '../join_chit/joinchit_screens/join_chit_home_screen.dart';
import '../join_chit/joinchit_screens/notifications_screen.dart';
import '../join_chit/profile/coins_wallet_screen.dart';
import '../join_chit/profile/join_chit_profile_screen.dart';
import '../join_chit/profile/my_subscriptions_screen.dart';
import '../join_chit/profile/refer_earn_screen.dart';
import '../services/app_session_service.dart';
import '../services/common_form_api.dart';
import '../widgets/bottomnav_joinchit.dart';
import '../widgets/bottomnav_register.dart';
import '../widgets/language_picker_dialog.dart';
import '../widgets/tr_text.dart';
import 'about_screen.dart';
import 'company_profile_edit_screen.dart';
import 'help_support_screen.dart';
import 'logout_bottom_sheet.dart';
import 'privacy_policy_screen.dart';
import 'terms_conditions_screen.dart';
import 'package:true_chit/widgets/smooth_page_route.dart';

class ProfileScreen extends StatefulWidget {
  final String userName;
  final String phoneNumber;
  final bool isJoinChit;

  const ProfileScreen({
    super.key,
    this.userName = '',
    this.phoneNumber = '',
    this.isJoinChit = false,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  CompanyRegistrationData? _companyData;
  String _sessionMobile = '';
  String _sessionCompName = '';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (!widget.isJoinChit) {
      _loadCompanyProfile();
    }
  }

  Future<void> _loadCompanyProfile() async {
    setState(() => _isLoading = true);
    final mobile = (await AppSessionService.getMobile()).trim();
    final prefs = await AppSessionService.prefs;
    final compName =
        (prefs.getString(AppSessionService.keyCompName) ?? '').trim();
    final res = await CommonFormApi.selectCurrentUser();

    if (!mounted) return;

    final record = res['record'];
    setState(() {
      _sessionMobile = mobile;
      _sessionCompName = compName;
      if (record is Map<String, dynamic>) {
        _companyData = CompanyRegistrationData.fromApiMap(record);
        if (_companyData!.mobileNumber.isEmpty) {
          _companyData!.mobileNumber = mobile;
        }
      }
      _isLoading = false;
    });
  }

  Future<void> _openCompanyProfileEditor() async {
    final updated = await Navigator.push<bool>(
      context,
      SmoothPageRoute(
        builder: (context) => CompanyProfileEditScreen(
          initialData: _companyData,
        ),
      ),
    );
    if (updated == true && mounted) {
      _loadCompanyProfile();
    }
  }

  void _onBottomNavTap(BuildContext context, int index) {
    if (widget.isJoinChit) {
      BottomNavJoinChit.handleNavTap(context, index, 3);
      return;
    }

    BottomNavRegister.handleNavTap(context, index, 3);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isJoinChit) {
      return JoinChitProfileScreen(
        userName: widget.userName,
        phoneNumber: widget.phoneNumber,
      );
    }

    final displayName = (_companyData?.companyName.trim().isNotEmpty ?? false)
        ? _companyData!.companyName.trim()
        : (_sessionCompName.isNotEmpty
            ? _sessionCompName
            : (widget.userName.trim().isNotEmpty ? widget.userName : 'Company'));
    final displayPhone = (_companyData?.mobileNumber.trim().isNotEmpty ?? false)
        ? _companyData!.mobileNumber.trim()
        : (_sessionMobile.isNotEmpty ? _sessionMobile : widget.phoneNumber);
    final completionProgress = _companyData?.completionProgress ?? 0.0;
    final completionPercent = _companyData?.completionPercent ?? 0;
    final logoUrl = _companyData?.logoUrl;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        titleSpacing: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          onPressed: () {
            if (Navigator.canPop(context)) {
              Navigator.pop(context);
            } else if (widget.isJoinChit) {
              Navigator.pushReplacement(
                context,
                SmoothPageRoute(
                  builder: (context) => const JoinChitHomeScreen(),
                ),
              );
            } else {
              Navigator.pushReplacement(
                context,
                SmoothPageRoute(
                  builder: (context) => const CompanyDashboardScreen(),
                ),
              );
            }
          },
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 20.sp,
            color: const Color(0xFF172B4D),
          ),
        ),
        title: TrText(
          'Company Profile',
          style: GoogleFonts.inter(
            fontSize: 18.sp,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF172B4D),
          ),
        ),
        centerTitle: false,
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: Color(0xFFD0D3D7)),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            if (_isLoading)
              const LinearProgressIndicator(
                minHeight: 2,
                color: Color(0xFF079E9B),
                backgroundColor: Color(0xFFE2E8F0),
              ),

            SizedBox(height: 10.h),

            Expanded(
              child: RefreshIndicator(
                onRefresh: _loadCompanyProfile,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: ClampingScrollPhysics(),
                  ),
                  padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Profile Header Card
                      Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16.r),
                          boxShadow: const [
                            BoxShadow(
                              offset: Offset(0, 2),
                              blurRadius: 12,
                              spreadRadius: 0,
                              color: Color(0x0F000000),
                            ),
                          ],
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Stack(
                          children: [
                            // Blue accent decorative corner
                            Positioned(
                              top: 0,
                              left: 0,
                              child: Container(
                                width: 38.w,
                                height: 58.h,
                                decoration: BoxDecoration(
                                  color: const Color(0xFF1E61C1),
                                  borderRadius: BorderRadius.only(
                                    topLeft: Radius.circular(16.r),
                                    bottomRight: Radius.circular(20.r),
                                  ),
                                ),
                              ),
                            ),
                            InkWell(
                              onTap: _openCompanyProfileEditor,
                              borderRadius: BorderRadius.circular(16.r),
                              child: Padding(
                                padding: EdgeInsets.all(14.r),
                                child: Row(
                                  children: [
                                    // Avatar with teal border ring and logo/initial
                                    Container(
                                      width: 54.w,
                                      height: 54.w,
                                      decoration: const BoxDecoration(
                                        color: Color(0xFF00BADF),
                                        shape: BoxShape.circle,
                                      ),
                                      padding: EdgeInsets.all(2.5.w),
                                      child: ClipOval(
                                        child: Container(
                                          color: const Color(0xFFE5EEF9),
                                          alignment: Alignment.center,
                                          child: logoUrl != null
                                              ? Image.network(
                                                  logoUrl,
                                                  width: double.infinity,
                                                  height: double.infinity,
                                                  fit: BoxFit.cover,
                                                  errorBuilder: (_, __, ___) =>
                                                      Text(
                                                    displayName.isNotEmpty
                                                        ? displayName[0]
                                                            .toUpperCase()
                                                        : 'C',
                                                    style: GoogleFonts.inter(
                                                      fontSize: 22.sp,
                                                      fontWeight:
                                                          FontWeight.w800,
                                                      color: const Color(
                                                        0xFF0F2648,
                                                      ),
                                                    ),
                                                  ),
                                                )
                                              : Text(
                                                  displayName.isNotEmpty
                                                      ? displayName[0]
                                                          .toUpperCase()
                                                      : 'C',
                                                  style: GoogleFonts.inter(
                                                    fontSize: 22.sp,
                                                    fontWeight: FontWeight.w800,
                                                    color: const Color(
                                                      0xFF0F2648,
                                                    ),
                                                  ),
                                                ),
                                        ),
                                      ),
                                    ),
                                    SizedBox(width: 14.w),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            displayName,
                                            style: GoogleFonts.inter(
                                              fontSize: 18.sp,
                                              fontWeight: FontWeight.w700,
                                              color: const Color(0xFF0F172A),
                                            ),
                                          ),
                                          SizedBox(height: 2.h),
                                          Text(
                                            displayPhone.isNotEmpty
                                                ? displayPhone
                                                : context.tr('No mobile number'),
                                            style: GoogleFonts.inter(
                                              fontSize: 13.sp,
                                              color: const Color(0xFF64748B),
                                            ),
                                          ),
                                          SizedBox(height: 4.h),
                                          Row(
                                            children: [
                                              TrText(
                                                'Update your profile',
                                                style: GoogleFonts.inter(
                                                  fontSize: 12.sp,
                                                  fontWeight: FontWeight.w600,
                                                  color:
                                                      const Color(0xFF1E61C1),
                                                ),
                                              ),
                                              SizedBox(width: 4.w),
                                              Icon(
                                                Icons.edit_outlined,
                                                size: 13.sp,
                                                color: const Color(0xFF1E61C1),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                    Icon(
                                      Icons.chevron_right_rounded,
                                      size: 22.sp,
                                      color: const Color(0xFF0F2648),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: 12.h),

                      // Profile Completion Bar Card
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.symmetric(
                          horizontal: 16.w,
                          vertical: 14.h,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16.r),
                          boxShadow: const [
                            BoxShadow(
                              offset: Offset(0, 1),
                              blurRadius: 3,
                              spreadRadius: 0,
                              color: Color(0x050F2648),
                            ),
                            BoxShadow(
                              offset: Offset(0, 3),
                              blurRadius: 12,
                              spreadRadius: -2,
                              color: Color(0x0A0F2648),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                TrText(
                                  'Profile Completion',
                                  style: GoogleFonts.inter(
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF0F2648),
                                  ),
                                ),
                                Text(
                                  '$completionPercent%',
                                  style: GoogleFonts.inter(
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF0F2648),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 10.h),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(6.r),
                              child: LinearProgressIndicator(
                                value: completionProgress,
                                minHeight: 7.h,
                                backgroundColor: const Color(0xFFDDE6F0),
                                valueColor: const AlwaysStoppedAnimation<Color>(
                                  Color(0xFF1E61C1),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: 18.h),

                      // Account Settings Section Header
                      TrText(
                        'Account Settings',
                        style: GoogleFonts.inter(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF0F172A),
                        ),
                      ),

                      SizedBox(height: 10.h),

                      // Account Settings Menu Card
                      _buildMenuCard([
                        _buildMenuItem(
                          assetPath: 'assets/profile_images/leads.png',
                          title: 'My leads',
                          onTap: () {
                            Navigator.push(
                              context,
                              SmoothPageRoute(
                                builder: (context) => const MyLeadsScreen(),
                              ),
                            );
                          },
                        ),
                        _buildMenuItem(
                          assetPath: 'assets/profile_images/subscription.png',
                          title: 'Subscription plan',
                          isHighlighted: true,
                          onTap: () {
                            Navigator.push(
                              context,
                              SmoothPageRoute(
                                builder: (context) =>
                                    const MySubscriptionsScreen(),
                              ),
                            );
                          },
                        ),
                        _buildMenuItem(
                          assetPath: 'assets/profile_images/wallet.png',
                          title: 'My Coins',
                          onTap: () {
                            Navigator.push(
                              context,
                              SmoothPageRoute(
                                builder: (context) =>
                                    const CoinsWalletScreen(),
                              ),
                            );
                          },
                        ),
                        _buildMenuItem(
                          assetPath: 'assets/profile_images/refer.png',
                          title: 'Refer & Earn',
                          isHighlighted: true,
                          onTap: () {
                            Navigator.push(
                              context,
                              SmoothPageRoute(
                                builder: (context) => const ReferEarnScreen(),
                              ),
                            );
                          },
                        ),
                        _buildMenuItem(
                          assetPath: 'assets/profile_images/notification.png',
                          title: 'Notifications',
                          onTap: () {
                            Navigator.push(
                              context,
                              SmoothPageRoute(
                                builder: (context) =>
                                    const NotificationsScreen(),
                              ),
                            );
                          },
                        ),
                        _buildMenuItem(
                          assetPath: 'assets/profile_images/language.png',
                          title: 'Language',
                          isHighlighted: true,
                          trailingValue:
                              TranslationScope.of(context)
                                  .currentLanguageDisplayName,
                          onTap: () {
                            _showLanguageDialog(context);
                          },
                        ),
                      ]),

                      SizedBox(height: 18.h),

                      // Support Section Header
                      TrText(
                        'Support',
                        style: GoogleFonts.inter(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF0F172A),
                        ),
                      ),

                      SizedBox(height: 10.h),

                      // Support Menu Card
                      _buildMenuCard([
                        _buildMenuItem(
                          assetPath: 'assets/profile_images/help.png',
                          title: 'Help & Support',
                          isHighlighted: true,
                          onTap: () {
                            Navigator.push(
                              context,
                              SmoothPageRoute(
                                builder: (context) =>
                                    const HelpSupportScreen(),
                              ),
                            );
                          },
                        ),
                        _buildMenuItem(
                          assetPath: 'assets/profile_images/leads.png',
                          title: 'Terms & Conditions',
                          onTap: () {
                            Navigator.push(
                              context,
                              SmoothPageRoute(
                                builder: (context) =>
                                    const TermsConditionsScreen(),
                              ),
                            );
                          },
                        ),
                        _buildMenuItem(
                          assetPath: 'assets/profile_images/privacy.png',
                          title: 'Privacy Policy',
                          isHighlighted: true,
                          onTap: () {
                            Navigator.push(
                              context,
                              SmoothPageRoute(
                                builder: (context) =>
                                    const PrivacyPolicyScreen(),
                              ),
                            );
                          },
                        ),
                        _buildMenuItem(
                          assetPath: 'assets/profile_images/about.png',
                          title: 'About True Chit',
                          onTap: () {
                            Navigator.push(
                              context,
                              SmoothPageRoute(
                                builder: (context) => const AboutScreen(),
                              ),
                            );
                          },
                        ),
                      ]),

                      SizedBox(height: 18.h),

                      // Logout Button
                      SessionActionOutlinedButton(
                        label: 'Logout',
                        iconAsset: 'assets/profile_images/logout.png',
                        onPressed: () => showLogoutBottomSheet(context),
                      ),

                      SizedBox(height: 20.h),
                  ],
                ),
              ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: widget.isJoinChit
          ? BottomNavJoinChit(
              currentIndex: 3,
              onTap: (index) => _onBottomNavTap(context, index),
            )
          : BottomNavRegister(
              currentIndex: 3, // "Profile" selected
              onTap: (index) => _onBottomNavTap(context, index),
            ),
    );
  }

  Widget _buildMenuCard(List<Widget> children) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(8.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: const [
          BoxShadow(
            offset: Offset(0, 1),
            blurRadius: 3,
            spreadRadius: 0,
            color: Color(0x050F2648),
          ),
          BoxShadow(
            offset: Offset(0, 3),
            blurRadius: 12,
            spreadRadius: -2,
            color: Color(0x0A0F2648),
          ),
        ],
      ),
      child: Column(children: children),
    );
  }

  Widget _buildMenuItem({
    required String assetPath,
    required String title,
    String? trailingValue,
    bool isHighlighted = false,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: EdgeInsets.symmetric(vertical: 2.h),
      decoration: BoxDecoration(
        color: isHighlighted ? const Color(0xFFEFF6FC) : Colors.transparent,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12.r),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
          child: Row(
            children: [
              Image.asset(
                assetPath,
                width: 22.w,
                height: 22.w,
                fit: BoxFit.contain,
              ),
              SizedBox(width: 14.w),
              Expanded(
                child: TrText(
                  title,
                  style: GoogleFonts.inter(
                    fontSize: 14.5.sp,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF0F172A),
                  ),
                ),
              ),
              if (trailingValue != null) ...[
                TrText(
                  trailingValue,
                  style: GoogleFonts.inter(
                    fontSize: 13.5.sp,
                    color: const Color(0xFF64748B),
                    fontWeight: FontWeight.w400,
                  ),
                ),
                SizedBox(width: 6.w),
              ],
              Icon(
                Icons.chevron_right_rounded,
                size: 20.sp,
                color: const Color(0xFF0F2648),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showLanguageDialog(BuildContext context) {
    showAppLanguageDialog(
      context,
      preloadTexts: const [
        'Company Profile',
        'No mobile number',
        'Update your profile',
        'Profile Completion',
        'Account Settings',
        'Support',
        'My leads',
        'Subscription plan',
        'My Coins',
        'Refer & Earn',
        'Notifications',
        'Language',
        'Help & Support',
        'Terms & Conditions',
        'Privacy Policy',
        'About True Chit',
        'Logout',
        'Home',
        'My Listing',
        'Enquiry',
        'Profile',
      ],
    );
  }
}
