import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:true_chit/widgets/smooth_page_route.dart';
import '../../company_registration/my_listing/chit_group_model.dart';
import '../../constants/app_colors.dart';
import '../../services/add_chit_api.dart';
import '../../services/common_form_api.dart';
import '../../services/version_api.dart';
import '../../widgets/chit_owner_logo.dart';
import '../joinchit_screens/chit_group_details_screen.dart';
import '../joinchit_screens/notifications_screen.dart';
import 'package:true_chit/widgets/tr_text.dart';

class MyEnquiriesScreen extends StatefulWidget {
  const MyEnquiriesScreen({super.key});

  @override
  State<MyEnquiriesScreen> createState() => _MyEnquiriesScreenState();
}

class _MyEnquiriesScreenState extends State<MyEnquiriesScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _isLoading = true;
  String? _errorMessage;
  List<UserEnquiryItem> _enquiries = [];
  int _totalEnquiries = 0;

  @override
  void initState() {
    super.initState();
    _loadEnquiries();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadEnquiries() async {
    if (mounted) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    final result = await AddChitApi.fetchMyEnquiries();
    if (!mounted) return;

    if (!result.success) {
      setState(() {
        _isLoading = false;
        _errorMessage = result.message;
      });
      return;
    }

    setState(() {
      _enquiries = result.enquiries;
      _totalEnquiries = result.total > result.enquiries.length
          ? result.total
          : result.enquiries.length;
      _isLoading = false;
      _errorMessage = null;
    });
  }

  List<UserEnquiryItem> get _filteredEnquiries {
    final q = _searchController.text.trim().toLowerCase();
    if (q.isEmpty) return _enquiries;
    return _enquiries.where((item) {
      final chit = item.chit;
      return item.name.toLowerCase().contains(q) ||
          item.mobile.toLowerCase().contains(q) ||
          item.location.toLowerCase().contains(q) ||
          (chit?.ownerName ?? '').toLowerCase().contains(q) ||
          (chit?.schemeName ?? '').toLowerCase().contains(q) ||
          (chit?.groupId ?? '').toLowerCase().contains(q) ||
          (chit?.branch ?? '').toLowerCase().contains(q);
    }).toList();
  }

  Future<void> _callCompany(UserEnquiryItem item) async {
    final chit = item.chit;
    if (chit == null) {
      _showNoPhoneError();
      return;
    }

    var phone = '';
    if (RegExp(r'\d{6,}').hasMatch(chit.ownerMobile)) {
      phone = chit.ownerMobile.trim();
    } else if (chit.ledId.trim().isNotEmpty) {
      phone = await CommonFormApi.fetchUserMobileById(chit.ledId);
    }

    if (phone.isEmpty && RegExp(r'\d{6,}').hasMatch(chit.contactInfo)) {
      phone = chit.contactInfo.trim();
    }

    if (phone.isEmpty && chit.id.trim().isNotEmpty) {
      final plans = await AddChitApi.fetchChitPlans();
      if (plans.success) {
        for (final scheme in plans.schemes) {
          if (scheme.id.trim() == chit.id.trim()) {
            if (RegExp(r'\d{6,}').hasMatch(scheme.ownerMobile)) {
              phone = scheme.ownerMobile.trim();
            } else if (scheme.ledId.trim().isNotEmpty) {
              phone = await CommonFormApi.fetchUserMobileById(scheme.ledId);
            }
            if (phone.isEmpty &&
                RegExp(r'\d{6,}').hasMatch(scheme.contactInfo)) {
              phone = scheme.contactInfo.trim();
            }
            break;
          }
        }
      }
    }

    if (!mounted) return;
    if (phone.isNotEmpty) {
      await VersionApi.openDownloadUrl('tel:$phone');
    } else {
      _showNoPhoneError();
    }
  }

  void _showNoPhoneError() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: TrText('Company phone number not available'),
        backgroundColor: Color(0xFFEF4444),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: _buildAppBar(),
      body: SafeArea(
        child: _buildBody(),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      titleSpacing: 0,
      surfaceTintColor: Colors.transparent,
      leading: IconButton(
        onPressed: () => Navigator.pop(context),
        icon: Icon(
          Icons.arrow_back_ios_new_rounded,
          size: 20.sp,
          color: const Color(0xFF172B4D),
        ),
      ),
      title: TrText(
        'My Enquiries',
        style: GoogleFonts.inter(
          fontSize: 18.sp,
          fontWeight: FontWeight.w700,
          color: const Color(0xFF172B4D),
        ),
      ),
      centerTitle: false,
      actions: [
        IconButton(
          onPressed: () {
            Navigator.push(
              context,
              SmoothPageRoute(
                builder: (context) => const NotificationsScreen(),
              ),
            );
          },
          icon: Image.asset(
            'assets/joinchit/notification_button.png',
            width: 24.w,
            height: 24.w,
            fit: BoxFit.contain,
          ),
          splashRadius: 22.r,
        ),
        SizedBox(width: 8.w),
      ],
      bottom: const PreferredSize(
        preferredSize: Size.fromHeight(1),
        child: Divider(height: 1, color: Color(0xFFD0D3D7)),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primaryBlue),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.cloud_off_rounded,
                size: 46.sp,
                color: const Color(0xFF94A3B8),
              ),
              SizedBox(height: 12.h),
              TrText(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 14.sp,
                  color: const Color(0xFF475569),
                ),
              ),
              SizedBox(height: 14.h),
              ElevatedButton(
                onPressed: _loadEnquiries,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryBlue,
                  foregroundColor: Colors.white,
                ),
                child: const TrText('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    final filtered = _filteredEnquiries;

    return RefreshIndicator(
      onRefresh: _loadEnquiries,
      color: AppColors.primaryBlue,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 24.h),
        children: [
          // Summary Banner
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF35A639), Color(0xFF067F7F)],
              ),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Row(
              children: [
                Image.asset(
                  'assets/dashboard/mail_box.png',
                  width: 38.w,
                  height: 38.h,
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: TrText(
                    '$_totalEnquiries ${_totalEnquiries == 1 ? 'Enquiry Sent' : 'Enquiries Sent'}',
                    style: GoogleFonts.inter(
                      fontSize: 14.5.sp,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: 14.h),

          // Search Box
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: const Color(0xFFDCE5F0)),
            ),
            child: TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              style: GoogleFonts.inter(fontSize: 13.5.sp),
              decoration: InputDecoration(
                hintText: context.tr(
                  'Search by company, scheme, group ID or location...',
                ),
                hintStyle: GoogleFonts.inter(
                  fontSize: 13.sp,
                  color: const Color(0xFF94A3B8),
                ),
                prefixIcon: Icon(
                  Icons.search_rounded,
                  size: 20.sp,
                  color: const Color(0xFF64748B),
                ),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(vertical: 12.h),
              ),
            ),
          ),

          SizedBox(height: 16.h),

          if (filtered.isEmpty)
            Padding(
              padding: EdgeInsets.symmetric(vertical: 60.h),
              child: Column(
                children: [
                  Icon(
                    Icons.inbox_outlined,
                    size: 48.sp,
                    color: const Color(0xFF94A3B8),
                  ),
                  SizedBox(height: 12.h),
                  TrText(
                    'No enquiries found',
                    style: GoogleFonts.inter(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF475569),
                    ),
                  ),
                ],
              ),
            )
          else
            ...List.generate(filtered.length, (index) {
              return Padding(
                padding: EdgeInsets.only(
                  bottom: index == filtered.length - 1 ? 0 : 14.h,
                ),
                child: _buildEnquiryCard(filtered[index]),
              );
            }),
        ],
      ),
    );
  }

  Widget _buildEnquiryCard(UserEnquiryItem item) {
    final chit = item.chit;
    final ownerName = (chit?.ownerName ?? '').isNotEmpty
        ? chit!.ownerName
        : (chit?.schemeName ?? 'Chit Scheme');
    final location = chit?.displayLocation ?? '';
    final dateShort =
        item.addedOn.isNotEmpty ? item.addedOn.split(' ').first : '-';

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFFD6DCE5)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Header Row: Company Logo + Company Name + Location + Date Pill
          Row(
            children: [
              ChitOwnerLogo(logoUrl: chit?.ownerLogo ?? '', size: 44),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TrText(
                      ownerName,
                      style: GoogleFonts.inter(
                        fontSize: 14.5.sp,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF111827),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 2.h),
                    Row(
                      children: [
                        Icon(
                          Icons.location_on_outlined,
                          size: 13.sp,
                          color: const Color(0xFF64748B),
                        ),
                        SizedBox(width: 3.w),
                        Expanded(
                          child: TrText(
                            location.isNotEmpty ? location : '-',
                            style: GoogleFonts.inter(
                              fontSize: 12.sp,
                              color: const Color(0xFF64748B),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: const Color(0xFFE3EEFF),
                  borderRadius: BorderRadius.circular(14.r),
                ),
                child: TrText(
                  dateShort,
                  style: GoogleFonts.inter(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryBlue,
                  ),
                ),
              ),
            ],
          ),

          SizedBox(height: 10.h),

          // Submitted Enquiry Contact Row
          Row(
            children: [
              Icon(
                Icons.person_outline_rounded,
                size: 14.sp,
                color: AppColors.primaryBlue,
              ),
              SizedBox(width: 5.w),
              Expanded(
                child: TrText(
                  '${item.name.isNotEmpty ? item.name : '-'}  ${item.mobile.isNotEmpty ? item.mobile : '-'}${item.location.isNotEmpty ? "  ${item.location}" : ""}',
                  style: GoogleFonts.inter(
                    fontSize: 12.5.sp,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF0F172A),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),

          if (chit != null) ...[
            SizedBox(height: 12.h),

            // Scheme Details Box
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(12.r),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(10.r),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        flex: 6,
                        child: _chitMeta(
                          'Scheme Enquired',
                          chit.schemeName,
                          valueColor: AppColors.primaryBlue,
                        ),
                      ),
                      SizedBox(width: 10.w),
                      Expanded(
                        flex: 4,
                        child: _chitMeta('Group ID', chit.groupId),
                      ),
                    ],
                  ),
                  SizedBox(height: 8.h),
                  Row(
                    children: [
                      Expanded(
                        child: _chitMeta('Branch', chit.branch),
                      ),
                      Expanded(
                        child: _chitMeta(
                          'Chit Value',
                          ChitGroupModel.formatIndianAmount(chit.targetAmount),
                        ),
                      ),
                      Expanded(
                        child: _chitMeta(
                          'Due Amount',
                          ChitGroupModel.formatIndianAmount(
                              chit.monthlySubscription),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],

          SizedBox(height: 12.h),

          // Action Buttons Row: View Details & Call Now
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 38.h,
                  child: OutlinedButton.icon(
                    onPressed: chit == null
                        ? null
                        : () {
                            Navigator.push(
                              context,
                              SmoothPageRoute(
                                builder: (context) => ChitGroupDetailsScreen(
                                  chitData: chit.toChitPlanMap(),
                                ),
                              ),
                            );
                          },
                    icon: Icon(
                      Icons.visibility_outlined,
                      size: 16.sp,
                      color: const Color(0xFF4B5563),
                    ),
                    label: TrText(
                      'View Details',
                      style: GoogleFonts.inter(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF1F2937),
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Color(0xFFD1D5DB)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: SizedBox(
                  height: 38.h,
                  child: ElevatedButton.icon(
                    onPressed: () => _callCompany(item),
                    icon: Icon(Icons.phone, size: 16.sp, color: Colors.white),
                    label: TrText(
                      'Call Now',
                      style: GoogleFonts.inter(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryBlue,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _chitMeta(String label, String value, {Color? valueColor}) {
    final display = value.trim().isNotEmpty ? value.trim() : '-';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TrText(
          label,
          style: GoogleFonts.inter(
            fontSize: 10.5.sp,
            color: const Color(0xFF64748B),
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: 2.h),
        TrText(
          display,
          style: GoogleFonts.inter(
            fontSize: 12.5.sp,
            fontWeight: FontWeight.w700,
            color: valueColor ?? const Color(0xFF111827),
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}
