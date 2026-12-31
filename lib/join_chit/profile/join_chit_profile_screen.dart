import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../profile/about_screen.dart';
import '../../profile/help_support_screen.dart';
import '../../profile/logout_bottom_sheet.dart';
import '../../profile/privacy_policy_screen.dart';
import '../../profile/terms_conditions_screen.dart';
import '../../services/app_session_service.dart';
import '../../services/common_form_api.dart';
import '../../widgets/bottomnav_joinchit.dart';
import '../../widgets/language_picker_dialog.dart';
import '../../widgets/tr_text.dart';
import '../joinchit_screens/notifications_screen.dart';
import '../joinchit_screens/saved_chits_screen.dart';
import 'coins_wallet_screen.dart';
import 'my_enquiries_screen.dart';
import 'my_subscriptions_screen.dart';
import 'refer_earn_screen.dart';
import 'update_profile_screen.dart';
import 'package:true_chit/widgets/smooth_page_route.dart';

class JoinChitProfileScreen extends StatefulWidget {
  final String userName;
  final String phoneNumber;

  const JoinChitProfileScreen({
    super.key,
    this.userName = '',
    this.phoneNumber = '',
  });

  @override
  State<JoinChitProfileScreen> createState() => _JoinChitProfileScreenState();
}

class _JoinChitProfileScreenState extends State<JoinChitProfileScreen> {
  Map<String, dynamic>? _userRecord;
  String _displayName = '';
  String _displayPhone = '';
  String? _logoUrl;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _displayName = widget.userName;
    _displayPhone = widget.phoneNumber;
    _loadUserProfile();
  }

  String _cleanStr(dynamic val) {
    if (val == null) return '';
    final s = '$val'.trim();
    return s.toLowerCase() == 'null' ? '' : s;
  }

  Future<void> _loadUserProfile() async {
    setState(() => _isLoading = true);
    final mobile = (await AppSessionService.getMobile()).trim();
    final res = await CommonFormApi.selectCurrentUser();

    if (!mounted) return;

    final record = res['record'];
    setState(() {
      if (record is Map<String, dynamic>) {
        _userRecord = record;
        final name = _cleanStr(record['name']);
        final phone = _cleanStr(record['mobile_no']);
        _displayName = name.isNotEmpty
            ? name
            : (phone.isNotEmpty ? phone : 'True Chit User');
        _displayPhone = phone.isNotEmpty ? phone : mobile;
        _logoUrl = CommonFormApi.resolveMediaUrl(_cleanStr(record['logo']));
      } else if (mobile.isNotEmpty) {
        _displayName = _displayName.isNotEmpty ? _displayName : mobile;
        _displayPhone = mobile;
      }
      _isLoading = false;
    });
  }

  double get _completionProgress {
    final record = _userRecord;
    if (record == null) {
      return _displayPhone.trim().isNotEmpty ? 0.13 : 0.0;
    }
    final hasMobile = _cleanStr(record['mobile_no']).isNotEmpty ||
        _cleanStr(record['mobile']).isNotEmpty ||
        _cleanStr(record['alt_mob_no']).isNotEmpty ||
        _displayPhone.trim().isNotEmpty;
    final detailChecks = <bool>[
      _cleanStr(record['name']).isNotEmpty,
      hasMobile,
      _cleanStr(record['email']).isNotEmpty,
      _cleanStr(record['address']).isNotEmpty,
      _cleanStr(record['district']).isNotEmpty,
      _cleanStr(record['city']).isNotEmpty,
      _cleanStr(record['state']).isNotEmpty,
      _cleanStr(record['pincode']).isNotEmpty,
    ];
    final filled = detailChecks.where((c) => c).length;
    return filled / detailChecks.length;
  }

  int get _completionPercent => (_completionProgress * 100).round();

  void _onBottomNavTap(int index) {
    BottomNavJoinChit.handleNavTap(context, index, 3);
  }

  void _showLanguageDialog() {
    showAppLanguageDialog(
      context,
      preloadTexts: const [
        'Profile',
        'Update your profile',
        'Profile Completion',
        'Account Settings',
        'Support',
        'My Enquiries',
        'Saved Groups',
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
        'Chit Plans',
        'Saved',
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          onPressed: () {
            BottomNavJoinChit.handleNavTap(context, 0, 3);
          },
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 20.sp,
            color: const Color(0xFF172B4D),
          ),
        ),
        titleSpacing: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        title: TrText(
          'Profile',
          style: GoogleFonts.inter(
            fontSize: 18.sp,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF172B4D),
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            color: const Color(0xFFD0D3D7),
            height: 1,
          ),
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
            Expanded(
              child: RefreshIndicator(
                onRefresh: _loadUserProfile,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: ClampingScrollPhysics(),
                  ),
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 14.h,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 1. Profile Header Card
                      _buildProfileHeaderCard(),

                      SizedBox(height: 14.h),

                      // 2. Profile Completion Card
                      _buildProfileCompletionCard(),

                      SizedBox(height: 18.h),

                      // 3. Account Settings Section Header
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
                      _buildAccountSettingsCard(),

                      SizedBox(height: 18.h),

                      // 4. Support Section Header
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
                      _buildSupportCard(),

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
      bottomNavigationBar: BottomNavJoinChit(
        currentIndex: 3,
        onTap: _onBottomNavTap,
      ),
    );
  }

  Widget _buildProfileHeaderCard() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: const [
          BoxShadow(
            offset: Offset(0, 2),
            blurRadius: 12,
            spreadRadius: 0,
            color: Color(0x0F000000), // 0px 2px 12px 0px #0000000F
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // Top-left curved blue accent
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
            onTap: () async {
              final rawName = _cleanStr(_userRecord?['name']);
              final updated = await Navigator.push<bool>(
                context,
                SmoothPageRoute(
                  builder: (context) => UpdateProfileScreen(
                    initialName: rawName,
                    initialPhone: _displayPhone,
                    initialRecord: _userRecord,
                  ),
                ),
              );
              if (updated == true && mounted) {
                _loadUserProfile();
              }
            },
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
                        child: _logoUrl != null
                            ? Image.network(
                                _logoUrl!,
                                width: double.infinity,
                                height: double.infinity,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Text(
                                  _displayName.isNotEmpty
                                      ? _displayName[0].toUpperCase()
                                      : 'A',
                                  style: GoogleFonts.inter(
                                    fontSize: 22.sp,
                                    fontWeight: FontWeight.w800,
                                    color: const Color(0xFF0F2648),
                                  ),
                                ),
                              )
                            : Text(
                                _displayName.isNotEmpty
                                    ? _displayName[0].toUpperCase()
                                    : 'A',
                                style: GoogleFonts.inter(
                                  fontSize: 22.sp,
                                  fontWeight: FontWeight.w800,
                                  color: const Color(0xFF0F2648),
                                ),
                              ),
                      ),
                    ),
                  ),
                  SizedBox(width: 14.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _displayName,
                          style: GoogleFonts.inter(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF0F172A),
                          ),
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          _displayPhone,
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
                                color: const Color(0xFF1E61C1),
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
    );
  }

  Widget _buildProfileCompletionCard() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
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
        crossAxisAlignment: CrossAxisAlignment.start,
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
                '$_completionPercent%',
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
              value: _completionProgress,
              minHeight: 7.h,
              backgroundColor: const Color(0xFFDDE6F0),
              valueColor: const AlwaysStoppedAnimation<Color>(
                Color(0xFF1E61C1),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAccountSettingsCard() {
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
      child: Column(
        children: [
          _buildMenuItem(
            assetPath: 'assets/profile_images/leads.png',
            title: 'My Enquiries',
            onTap: () {
              Navigator.push(
                context,
                SmoothPageRoute(
                  builder: (context) => const MyEnquiriesScreen(),
                ),
              );
            },
          ),
          _buildMenuItem(
            assetPath: 'assets/profile_images/saved.png',
            title: 'Saved Groups',
            isHighlighted: true,
            onTap: () {
              Navigator.push(
                context,
                SmoothPageRoute(
                  builder: (context) => const SavedChitsScreen(),
                ),
              );
            },
          ),
          _buildMenuItem(
            assetPath: 'assets/profile_images/subscription.png',
            title: 'Subscription plan',
            onTap: () {
              Navigator.push(
                context,
                SmoothPageRoute(
                  builder: (context) => const MySubscriptionsScreen(),
                ),
              );
            },
          ),
          _buildMenuItem(
            assetPath: 'assets/profile_images/wallet.png',
            title: 'My Coins',
            isHighlighted: true,
            onTap: () {
              Navigator.push(
                context,
                SmoothPageRoute(
                  builder: (context) => const CoinsWalletScreen(),
                ),
              );
            },
          ),
          _buildMenuItem(
            assetPath: 'assets/profile_images/refer.png',
            title: 'Refer & Earn',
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
            isHighlighted: true,
            onTap: () {
              Navigator.push(
                context,
                SmoothPageRoute(builder: (context) => const NotificationsScreen()),
              );
            },
          ),
          _buildMenuItem(
            assetPath: 'assets/profile_images/language.png',
            title: 'Language',
            trailingValue:
                TranslationScope.of(context).currentLanguageDisplayName,
            onTap: _showLanguageDialog,
          ),
        ],
      ),
    );
  }

  Widget _buildSupportCard() {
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
      child: Column(
        children: [
          _buildMenuItem(
            assetPath: 'assets/profile_images/help.png',
            title: 'Help & Support',
            isHighlighted: true,
            onTap: () {
              Navigator.push(
                context,
                SmoothPageRoute(
                  builder: (context) => const HelpSupportScreen(),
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
                  builder: (context) => const TermsConditionsScreen(),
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
                  builder: (context) => const PrivacyPolicyScreen(),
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
        ],
      ),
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
}
