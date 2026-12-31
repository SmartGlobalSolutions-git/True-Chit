import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:true_chit/constants/app_colors.dart';
import '../../join_chit/joinchit_screens/notifications_screen.dart';
import '../../profile/company_profile_edit_screen.dart';
import '../../services/add_chit_api.dart';
import '../../services/app_session_service.dart';
import '../../services/area_dropdown.dart';
import '../../services/common_form_api.dart';
import '../../widgets/bottomnav_register.dart';
import '../enquiry/enquiry_details_screen.dart';
import '../enquiry/enquiry_model.dart';
import '../enquiry/my_leads_screen.dart';
import '../my_listing/add_group_step1.dart';
import '../my_listing/chit_group_model.dart';
import '../my_listing/my_listing_screen.dart';
import 'registration_model.dart';
import 'package:true_chit/widgets/smooth_page_route.dart';
import 'package:true_chit/widgets/tr_text.dart';

class CompanyDashboardScreen extends StatefulWidget {
  final CompanyRegistrationData? registrationData;

  const CompanyDashboardScreen({super.key, this.registrationData});

  @override
  State<CompanyDashboardScreen> createState() => _CompanyDashboardScreenState();
}

class _CompanyDashboardScreenState extends State<CompanyDashboardScreen> {
  int _currentIndex = 0;
  CompanyRegistrationData? _companyData;
  String _sessionCompName = '';
  String _resolvedCityName = '';
  List<ChitGroupModel> _listings = [];
  int _totalListingsCount = 0;
  bool _isLoadingListings = true;
  List<EnquiryModel> _leads = [];
  int _totalLeadsCount = 0;
  bool _isLoadingLeads = true;

  @override
  void initState() {
    super.initState();
    _companyData = widget.registrationData;
    AppSessionService.setCompanyDashboardReached(true);
    _resolveHeaderCity(_companyData);
    _loadCompanyData();
    _loadListings();
    _loadLeads();
  }

  Future<void> _loadCompanyData() async {
    final prefs = await AppSessionService.prefs;
    final compName =
        (prefs.getString(AppSessionService.keyCompName) ?? '').trim();
    final res = await CommonFormApi.selectCurrentUser();
    if (!mounted) return;
    final record = res['record'];
    setState(() {
      _sessionCompName = compName;
      if (record is Map<String, dynamic>) {
        _companyData = CompanyRegistrationData.fromApiMap(record);
      }
    });
    await _resolveHeaderCity(_companyData);
  }

  Future<void> _resolveHeaderCity(CompanyRegistrationData? data) async {
    if (data == null) return;
    final resolved = await AreaDropdownApi.resolveDisplayLocation(
      state: data.state,
      district: data.district,
      area: data.city,
    );
    if (!mounted) return;
    setState(() {
      _resolvedCityName = resolved;
    });
  }

  Future<void> _loadListings() async {
    if (mounted) {
      setState(() {
        _isLoadingListings = true;
      });
    }
    final res = await AddChitApi.fetchMyListings();
    if (!mounted) return;
    setState(() {
      _isLoadingListings = false;
      if (res.success) {
        _listings = res.schemes;
        _totalListingsCount =
            res.total > res.schemes.length ? res.total : res.schemes.length;
      }
    });
  }

  Future<void> _loadLeads() async {
    if (mounted) {
      setState(() {
        _isLoadingLeads = true;
      });
    }
    final res = await AddChitApi.fetchMyLeads();
    if (!mounted) return;
    setState(() {
      _isLoadingLeads = false;
      if (res.success) {
        _leads = res.leads;
        _totalLeadsCount =
            res.total > res.leads.length ? res.total : res.leads.length;
      }
    });
  }

  Future<void> _openMyLeads() async {
    await Navigator.push(
      context,
      SmoothPageRoute(builder: (context) => const MyLeadsScreen()),
    );
    if (mounted) {
      _loadLeads();
    }
  }

  String _formatStatCount(int count) {
    if (count > 0 && count < 10) return '0$count';
    return '$count';
  }

  Future<void> _openMyListing() async {
    await Navigator.push(
      context,
      SmoothPageRoute(builder: (context) => const MyListingScreen()),
    );
    if (mounted) {
      _loadListings();
    }
  }

  Future<void> _openAddOrEditListing([ChitGroupModel? model]) async {
    await Navigator.push(
      context,
      SmoothPageRoute(
        builder: (context) => AddGroupStep1Screen(model: model),
      ),
    );
    if (mounted) {
      _loadListings();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7FAFC),
      body: IndexedStack(
        index: _currentIndex,
        children: [
          _buildHomeScreen(),
          _buildPlaceholderScreen('My Listing', Icons.assignment_outlined),
          _buildPlaceholderScreen('Enquiry', Icons.person_outline_rounded),
          _buildPlaceholderScreen('Profile', Icons.account_circle_outlined),
        ],
      ),
      bottomNavigationBar: BottomNavRegister(
        currentIndex: _currentIndex,
        onTap: (index) {
          BottomNavRegister.handleNavTap(context, index, 0);
        },
      ),
    );
  }

  Widget _buildPlaceholderScreen(String title, IconData icon) {
    return SafeArea(
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 64.sp, color: const Color(0xFF0C538E)),
            SizedBox(height: 16.h),
            TrText(
              title,
              style: GoogleFonts.inter(
                fontSize: 20.sp,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF0F172A),
              ),
            ),
            SizedBox(height: 8.h),
            TrText(
              'Manage your $title here',
              style: GoogleFonts.inter(
                fontSize: 14.sp,
                color: const Color(0xFF64748B),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHomeScreen() {
    final data = _companyData ?? widget.registrationData;
    final companyName =
        (data?.companyName != null && data!.companyName.trim().isNotEmpty)
            ? data.companyName
            : (_sessionCompName.isNotEmpty
                ? _sessionCompName
                : 'True Chit Company');

    final rawCity = (data?.city ?? '').trim();
    final rawState = (data?.state ?? '').trim();
    final city = _resolvedCityName.isNotEmpty
        ? _resolvedCityName
        : (rawCity.isNotEmpty && int.tryParse(rawCity) == null
            ? rawCity
            : (rawState.isNotEmpty && int.tryParse(rawState) == null
                ? rawState
                : 'India'));

    return RefreshIndicator(
      onRefresh: () async {
        await Future.wait([_loadCompanyData(), _loadListings(), _loadLeads()]);
      },
      color: AppColors.primaryBlue,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: ClampingScrollPhysics(),
        ),
        child: Stack(
        children: [
          // Navy Blue extended background behind header and banner with curved bottom corners
          Container(
            width: double.infinity,
            height: 240.h,
            decoration: BoxDecoration(
              color: const Color(0xFF15468D),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(28.r),
                bottomRight: Radius.circular(28.r),
              ),
            ),
          ),

          // Scrollable Content
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Top Header
              _buildHeader(companyName: companyName, city: city, data: data),

              SizedBox(height: 10.h),

              // 2. Banner and following content
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Hero Banner Image
                    _buildHeroBanner(),

                    SizedBox(height: 18.h),

                    // 4 Metric Stat Cards in a row
                    _buildMetricCards(),

                    SizedBox(height: 18.h),

                    // Profile Completion Card
                    _buildProfileCompletionCard(),

                    SizedBox(height: 25.h),

                    // Section: My Listing
                    _buildMyListingSection(),

                    SizedBox(height: 25.h),

                    // Section: Recent Enquires
                    _buildRecentEnquiresSection(),

                    SizedBox(height: 40.h),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      ),
    );
  }

  Future<void> _openCompanyProfileEdit() async {
    final updated = await Navigator.push<bool>(
      context,
      SmoothPageRoute(
        builder: (context) => CompanyProfileEditScreen(
          initialData: _companyData ?? widget.registrationData,
        ),
      ),
    );
    if (updated == true && mounted) {
      _loadCompanyData();
    }
  }

  Widget _buildCompanyAvatar(CompanyRegistrationData? data) {
    final logoPath = (data?.logoPath ?? '').trim();
    final logoUrl = (data?.logoUrl ?? '').trim();

    Widget fallbackIcon() => Icon(
          Icons.person_rounded,
          size: 26.sp,
          color: AppColors.primaryBlue,
        );

    Widget avatarContent;
    if (logoPath.isNotEmpty) {
      if (!kIsWeb &&
          !logoPath.startsWith('data:') &&
          !logoPath.startsWith('http')) {
        avatarContent = Image.file(
          File(logoPath),
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => fallbackIcon(),
        );
      } else {
        avatarContent = Image.network(
          logoPath,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => fallbackIcon(),
        );
      }
    } else if (logoUrl.isNotEmpty) {
      avatarContent = Image.network(
        logoUrl,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => fallbackIcon(),
      );
    } else {
      avatarContent = fallbackIcon();
    }

    return GestureDetector(
      onTap: _openCompanyProfileEdit,
      child: CircleAvatar(
        radius: 24.r,
        backgroundColor: Colors.white,
        child: Padding(
          padding: EdgeInsets.all(2.r),
          child: ClipOval(
            child: SizedBox(
              width: 44.r,
              height: 44.r,
              child: avatarContent,
            ),
          ),
        ),
      ),
    );
  }

  // 1. Top Header
  Widget _buildHeader({
    required String companyName,
    required String city,
    CompanyRegistrationData? data,
  }) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 6.h),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Profile Avatar + Company Name & Location
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  _buildCompanyAvatar(data),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TrText(
                          'Welcome Back',
                          style: GoogleFonts.inter(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFFFFFFFF),
                          ),
                        ),
                        SizedBox(height: 4.h),
                        TrText(
                          companyName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.inter(
                            fontSize: 20.sp,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Row(
                          children: [
                            Icon(
                              Icons.location_on,
                              size: 16.sp,
                              color: const Color(0xFFFFE310),
                            ),
                            SizedBox(width: 4.w),
                            Expanded(
                              child: TrText(
                                city,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.inter(
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.white,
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

            SizedBox(width: 12.w),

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
              borderRadius: BorderRadius.circular(12.r),
              child: Container(
                width: 44.w,
                height: 44.w,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                padding: EdgeInsets.all(9.r),
                child: Image.asset(
                  'assets/joinchit/notification_button.png',
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 2. Hero Promo Banner
  Widget _buildHeroBanner() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Image.asset(
        'assets/dashboard/dashboard_banner.png',
        width: double.infinity,
        fit: BoxFit.cover,
      ),
    );
  }

  // 3. 4 Stat Metric Cards in a row
  Widget _buildMetricCards() {
    final activeCount = _listings.where((c) => c.isActive).length;
    final totalDisplay = _isLoadingListings && _listings.isEmpty
        ? '--'
        : _formatStatCount(_totalListingsCount);
    final activeDisplay = _isLoadingListings && _listings.isEmpty
        ? '--'
        : _formatStatCount(activeCount);

    final newLeadsCount =
        _leads.where((l) => l.status.toLowerCase() == 'new').length;
    final totalLeadsDisplay = _isLoadingLeads && _leads.isEmpty
        ? '--'
        : _formatStatCount(_totalLeadsCount);
    final newLeadsDisplay = _isLoadingLeads && _leads.isEmpty
        ? '--'
        : _formatStatCount(newLeadsCount);

    return Row(
      children: [
        _buildStatCard(
          value: totalDisplay,
          label: 'Total\nListings',
          color: const Color(0xFF18B382),
        ),
        SizedBox(width: 10.w),
        _buildStatCard(
          value: activeDisplay,
          label: 'Active\nListing',
          color: const Color(0xFF28BA2D),
        ),
        SizedBox(width: 10.w),
        _buildStatCard(
          value: totalLeadsDisplay,
          label: 'Total\nEnquiries',
          color: const Color(0xD16437CA),
        ),
        SizedBox(width: 10.w),
        _buildStatCard(
          value: newLeadsDisplay,
          label: 'New\nEnquiries',
          color: const Color(0xFFEAAB22),
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required String value,
    required String label,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        height: 85.h,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(12.r),
        ),
        padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 8.h),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TrText(
              value,
              style: GoogleFonts.inter(
                fontSize: 18.sp,
                fontWeight: FontWeight.w800,
                color: Colors.white,
                height: 1.1,
              ),
            ),
            SizedBox(height: 10.h),
            TrText(
              label,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 10.sp,
                fontWeight: FontWeight.w500,
                color: Colors.white,
                height: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 4. Profile Completion Card
  Widget _buildProfileCompletionCard() {
    final progress = _companyData?.completionProgress ?? 0.0;
    final percent = _companyData?.completionPercent ?? 0;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: AppColors.primaryBlue,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Row(
        children: [
          // Circular Progress
          SizedBox(
            width: 50.w,
            height: 50.w,
            child: Stack(
              fit: StackFit.expand,
              children: [
                CircularProgressIndicator(
                  value: progress,
                  strokeWidth: 7.w,
                  backgroundColor: Color(0xFFABAEB2),
                  valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                ),
                Center(
                  child: TrText(
                    '$percent%',
                    style: GoogleFonts.inter(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 20.w),

          // Titles & Subtitles
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TrText(
                  'Profile Completion',
                  style: GoogleFonts.inter(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 3.h),
                TrText(
                  'Complete Your Company Profile',
                  style: GoogleFonts.inter(
                    fontSize: 12.sp,
                    color: const Color(0xFFFFFFFF),
                  ),
                ),
                SizedBox(height: 10.h),
                // Button
                Align(
                  alignment: Alignment.centerRight,
                  child: GestureDetector(
                    onTap: _openCompanyProfileEdit,
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 12.w,
                        vertical: 6.h,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          TrText(
                            'Complete Profile',
                            style: GoogleFonts.inter(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w500,
                              color: AppColors.primaryBlue,
                            ),
                          ),
                          SizedBox(width: 4.w),
                          Icon(
                            Icons.arrow_forward_rounded,
                            size: 13.sp,
                            color: const Color(0xFF0F3D78),
                          ),
                        ],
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

  // 5. My Listing Section
  Widget _buildMyListingSection() {
    final previewListings = _listings.take(3).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: TrText(
                'My Listing',
                style: GoogleFonts.inter(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF0F172A),
                ),
              ),
            ),
            SizedBox(width: 8.w),
            InkWell(
              onTap: _openMyListing,
              child: TrText(
                'View All',
                style: GoogleFonts.inter(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF15468D),
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 15.h),
        if (_isLoadingListings && _listings.isEmpty)
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(vertical: 32.h),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: const Center(
              child: CircularProgressIndicator(color: AppColors.primaryBlue),
            ),
          )
        else if (previewListings.isEmpty)
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 22.h),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Column(
              children: [
                TrText(
                  'No chit schemes listed yet',
                  style: GoogleFonts.inter(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF334155),
                  ),
                ),
                SizedBox(height: 10.h),
                ElevatedButton.icon(
                  onPressed: () => _openAddOrEditListing(),
                  icon: Icon(Icons.add, size: 16.sp, color: Colors.white),
                  label: TrText(
                    'Add New',
                    style: GoogleFonts.inter(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF5FB111),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20.r),
                    ),
                  ),
                ),
              ],
            ),
          )
        else
          ...List.generate(previewListings.length, (index) {
            final item = previewListings[index];
            return Padding(
              padding: EdgeInsets.only(
                bottom: index == previewListings.length - 1 ? 0 : 14.h,
              ),
              child: _buildDashboardListingCard(item),
            );
          }),
      ],
    );
  }

  Widget _buildDashboardListingCard(ChitGroupModel item) {
    return GestureDetector(
      onTap: _openMyListing,
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.r),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            // Top Part (Mint tint)
            Container(
              color: const Color(0xFFE6F8F8),
              padding: EdgeInsets.symmetric(
                horizontal: 14.w,
                vertical: 15.h,
              ),
              child: Row(
                children: [
                  Center(
                    child: Image.asset(
                      'assets/dashboard/leafcoin.png',
                      height: 40,
                      width: 40,
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TrText(
                          item.schemeName.isNotEmpty ? item.schemeName : '-',
                          style: GoogleFonts.inter(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF0F172A),
                          ),
                        ),
                        SizedBox(height: 2.h),
                        TrText(
                          'Group ID: ${item.groupId.isNotEmpty ? item.groupId : "-"}${item.branch.isNotEmpty ? "  ${item.branch}" : ""}',
                          style: GoogleFonts.inter(
                            fontSize: 11.sp,
                            color: const Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 14.w,
                      vertical: 3.h,
                    ),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: item.isActive
                            ? const [Color(0xFF139618), Color(0xFF0BE5E5)]
                            : const [Color(0xFFDC2626), Color(0xFFF97316)],
                      ),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: TrText(
                      item.isActive ? 'Active' : 'Inactive',
                      style: GoogleFonts.inter(
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  GestureDetector(
                    onTap: () => _openAddOrEditListing(item),
                    child: Container(
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                      ),
                      child: Padding(
                        padding: EdgeInsets.all(4.w),
                        child: Icon(
                          Icons.edit,
                          size: 15.sp,
                          color: const Color(0xFF123568),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Bottom Part (Gradient Teal / Navy bar)
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(
                horizontal: 12.w,
                vertical: 12.h,
              ),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF007A87), Color(0xFF0A3961)],
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildListingMetric(
                    title: 'CHIT AMOUNT',
                    value: ChitGroupModel.formatIndianAmount(item.targetAmount),
                  ),
                  Container(
                    height: 30.h,
                    width: 0.5.w,
                    color: Colors.white,
                  ),
                  _buildListingMetric(
                    title: 'DURATION',
                    value: item.durationDigits.isNotEmpty
                        ? '${item.durationDigits} Months'
                        : '-',
                  ),
                  Container(
                    height: 30.h,
                    width: 0.5.w,
                    color: Colors.white,
                  ),
                  _buildListingMetric(
                    title: 'VACANCIES',
                    value: item.availableVacancies.isNotEmpty
                        ? item.availableVacancies
                        : '-',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildListingMetric({required String title, required String value}) {
    return Column(
      children: [
        TrText(
          title,
          style: GoogleFonts.inter(
            fontSize: 10.sp,
            fontWeight: FontWeight.w500,
            color: const Color(0xFFFFFFFF),
          ),
        ),
        SizedBox(height: 4.h),
        TrText(
          value,
          style: GoogleFonts.inter(
            fontSize: 14.sp,
            fontWeight: FontWeight.w500,
            color: Colors.white,
          ),
        ),
      ],
    );
  }

  // 6. Recent Enquires Section
  Widget _buildRecentEnquiresSection() {
    final previewLeads = _leads.take(3).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: TrText(
                'Recent Enquires',
                style: GoogleFonts.inter(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF0F172A),
                ),
              ),
            ),
            SizedBox(width: 8.w),
            InkWell(
              onTap: _openMyLeads,
              child: TrText(
                'View All',
                style: GoogleFonts.inter(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF15468D),
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 10.h),
        if (_isLoadingLeads && _leads.isEmpty)
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(vertical: 28.h),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14.r),
              border: Border.all(color: const Color(0xFFDDDDDD)),
            ),
            child: const Center(
              child: CircularProgressIndicator(color: AppColors.primaryBlue),
            ),
          )
        else if (previewLeads.isEmpty)
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 20.h),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14.r),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: TrText(
              'No enquiries received yet',
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 13.5.sp,
                color: const Color(0xFF64748B),
              ),
            ),
          )
        else
          ...List.generate(previewLeads.length, (index) {
            final lead = previewLeads[index];
            final isNew = lead.status.toLowerCase() == 'new';
            return Padding(
              padding: EdgeInsets.only(
                bottom: index == previewLeads.length - 1 ? 0 : 10.h,
              ),
              child: InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    SmoothPageRoute(
                      builder: (context) => EnquiryDetailsScreen(enquiry: lead),
                    ),
                  );
                },
                child: _buildEnquiryCard(
                  initials: lead.initials,
                  name: lead.name.isNotEmpty ? lead.name : '-',
                  subtitle:
                      '${lead.schemeEnquired.isNotEmpty ? lead.schemeEnquired : "Chit Enquiry"}  ${lead.timeAgo}',
                  badgeText: '${lead.status}',
                  badgeBg: isNew
                      ? const Color(0xFFE6F8EE)
                      : const Color(0xFFEAF2FE),
                  badgeColor: isNew
                      ? const Color(0xFF139D64)
                      : const Color(0xFF2477E6),
                  avatarColor: isNew
                      ? const Color(0xFF15468D)
                      : const Color(0xFF007A87),
                ),
              ),
            );
          }),
      ],
    );
  }

  Widget _buildEnquiryCard({
    required String initials,
    required String name,
    required String subtitle,
    required String badgeText,
    required Color badgeBg,
    required Color badgeColor,
    required Color avatarColor,
  }) {

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: const Color(0xFFDDDDDD), width: 1),
      ),
      child: Row(
        children: [
          // Avatar
          CircleAvatar(
            radius: 20.r,
            backgroundColor: avatarColor,
            child: TrText(
              initials,
              style: GoogleFonts.inter(
                fontSize: 12.sp,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
          SizedBox(width: 12.w),

          // Name and Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TrText(
                  name,
                  style: GoogleFonts.inter(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF111827),
                  ),
                ),
                SizedBox(height: 2.h),
                TrText(
                  subtitle,
                  style: GoogleFonts.inter(
                    fontSize: 11.sp,
                    color: const Color(0xFF6B7280),
                  ),
                ),
              ],
            ),
          ),

          // Status Badge
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
            decoration: BoxDecoration(
              color: badgeBg,
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: TrText(
              badgeText,
              style: GoogleFonts.inter(
                fontSize: 11.sp,
                fontWeight: FontWeight.w600,
                color: badgeColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
