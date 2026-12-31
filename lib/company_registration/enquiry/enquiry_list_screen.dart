import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../constants/app_colors.dart';
import '../../join_chit/joinchit_screens/notifications_screen.dart';
import '../../services/add_chit_api.dart';
import '../../services/version_api.dart';
import '../../widgets/bottomnav_register.dart';
import '../register_steps/dashboard.dart';
import 'enquiry_details_screen.dart';
import 'enquiry_model.dart';
import 'package:true_chit/widgets/smooth_page_route.dart';
import 'package:true_chit/widgets/tr_text.dart';

class EnquiryListScreen extends StatefulWidget {
  const EnquiryListScreen({super.key});

  @override
  State<EnquiryListScreen> createState() => _EnquiryListScreenState();
}

class _EnquiryListScreenState extends State<EnquiryListScreen> {
  int _selectedFilter = 0; // 0: All, 1: New, 2: Contacted, 3: In Progress
  bool _isLoading = true;
  String? _errorMessage;
  List<EnquiryModel> _enquiries = [];
  int _totalLeads = 0;

  @override
  void initState() {
    super.initState();
    _loadLeads();
  }

  Future<void> _loadLeads() async {
    if (mounted) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    final result = await AddChitApi.fetchMyLeads();
    if (!mounted) return;

    if (!result.success) {
      setState(() {
        _isLoading = false;
        _errorMessage = result.message;
      });
      return;
    }

    setState(() {
      _enquiries = result.leads;
      _totalLeads =
          result.total > result.leads.length ? result.total : result.leads.length;
      _isLoading = false;
      _errorMessage = null;
    });
  }

  List<EnquiryModel> get _filteredEnquiries {
    if (_selectedFilter == 1) {
      return _enquiries.where((e) => e.status == 'New').toList();
    } else if (_selectedFilter == 2) {
      return _enquiries.where((e) => e.status == 'Contacted').toList();
    } else if (_selectedFilter == 3) {
      return _enquiries.where((e) => e.status == 'In Progress').toList();
    }
    return _enquiries;
  }

  void _onBottomNavTap(int index) {
    BottomNavRegister.handleNavTap(context, index, 2);
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredEnquiries;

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
          'My Leads',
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
      ),
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(height: 20.h),

            // Filter Chips Horizontal Row
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Row(
                children: [
                  _buildFilterChip(0, 'All'),
                  SizedBox(width: 10.w),
                  _buildFilterChip(1, 'New'),
                  SizedBox(width: 10.w),
                  _buildFilterChip(2, 'Contacted'),
                  SizedBox(width: 10.w),
                  _buildFilterChip(3, 'In Progress'),
                ],
              ),
            ),

            SizedBox(height: 20.h),

            // Green "7 Pending Enquiries" Banner
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Container(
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
                      width: 40.w,
                      height: 40.h,
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: TrText(
                        '$_totalLeads ${_totalLeads == 1 ? 'Lead Received' : 'Leads Received'}',
                        style: GoogleFonts.inter(
                          fontSize: 14.5.sp,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 22.sp,
                      color: Colors.white,
                    ),
                  ],
                ),
              ),
            ),

            SizedBox(height: 20.h),

            // Scrollable List of Enquiry Cards
            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                          color: AppColors.primaryBlue),
                    )
                  : _errorMessage != null
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              TrText(
                                _errorMessage!,
                                textAlign: TextAlign.center,
                                style: GoogleFonts.inter(
                                  fontSize: 14.sp,
                                  color: const Color(0xFF475569),
                                ),
                              ),
                              SizedBox(height: 12.h),
                              ElevatedButton(
                                onPressed: _loadLeads,
                                child: const TrText('Retry'),
                              ),
                            ],
                          ),
                        )
                      : filtered.isEmpty
                          ? RefreshIndicator(
                              onRefresh: _loadLeads,
                              child: ListView(
                                physics:
                                    const AlwaysScrollableScrollPhysics(),
                                children: [
                                  SizedBox(height: 80.h),
                                  Center(
                                    child: TrText(
                                      'No leads found',
                                      style: GoogleFonts.inter(
                                        fontSize: 15.sp,
                                        fontWeight: FontWeight.w600,
                                        color: const Color(0xFF64748B),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : RefreshIndicator(
                              onRefresh: _loadLeads,
                              child: ListView.separated(
                                physics:
                                    const AlwaysScrollableScrollPhysics(),
                                padding:
                                    EdgeInsets.fromLTRB(16.w, 0, 16.w, 45.h),
                                itemCount: filtered.length,
                                separatorBuilder: (context, index) =>
                                    SizedBox(height: 20.h),
                                itemBuilder: (context, index) {
                                  return _buildEnquiryCard(filtered[index]);
                                },
                              ),
                            ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavRegister(
        currentIndex: 2, // "Enquiry" selected
        onTap: _onBottomNavTap,
      ),
    );
  }

  Widget _buildFilterChip(int index, String label) {
    final isSelected = _selectedFilter == index;

    return InkWell(
      onTap: () {
        setState(() {
          _selectedFilter = index;
        });
      },
      borderRadius: BorderRadius.circular(20.r),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 6.h),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryBlue : Colors.white,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(color: AppColors.primaryBlue, width: 1),
        ),
        child: TrText(
          label,
          style: GoogleFonts.inter(
            fontSize: 13.sp,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            color: isSelected ? Colors.white : AppColors.primaryBlue,
          ),
        ),
      ),
    );
  }

  Widget _buildEnquiryCard(EnquiryModel item) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFFD6DCE5)),
      ),
      child: Column(
        children: [
          // Top Row: Avatar + Name + Subtitle + Actions + Status
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Circular Initials Avatar
              CircleAvatar(
                radius: 22.r,
                backgroundColor: const Color(0xFFD3E4FB),
                child: TrText(
                  item.initials,
                  style: GoogleFonts.inter(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryBlue,
                  ),
                ),
              ),
              SizedBox(width: 12.w),
              // Name and Date
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TrText(
                      item.name,
                      style: GoogleFonts.inter(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF111827),
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Row(
                      children: [
                        Icon(
                          Icons.calendar_today_outlined,
                          size: 13.sp,
                          color: const Color(0xFF9CA3AF),
                        ),
                        SizedBox(width: 4.w),
                        TrText(
                          item.timeAgo,
                          style: GoogleFonts.inter(
                            fontSize: 12.sp,
                            color: const Color(0xFF6B7280),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Bookmark Button
              Container(
                width: 32.w,
                height: 32.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Icon(
                  Icons.bookmark_outline_rounded,
                  size: 16.sp,
                  color: const Color(0xFF64748B),
                ),
              ),
              SizedBox(width: 6.w),

              // Phone Call Icon Button
              Container(
                width: 32.w,
                height: 32.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Icon(
                  Icons.phone_outlined,
                  size: 16.sp,
                  color: const Color(0xFF64748B),
                ),
              ),
              SizedBox(width: 8.w),

              // Status Pill
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: const Color(0xFFE3EEFF),
                  borderRadius: BorderRadius.circular(16.r),
                ),
                child: TrText(
                  '${item.status}',
                  style: GoogleFonts.inter(
                    fontSize: 11.5.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryBlue,
                  ),
                ),
              ),
            ],
          ),

          SizedBox(height: 12.h),

          // Middle Box: Scheme Enquired & Group ID
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(10.r),
              border: Border.all(color: const Color(0xFFF1F5F9)),
            ),
            child: Row(
              children: [
                Expanded(
                  flex: 6,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TrText(
                        'Scheme Enquired',
                        style: GoogleFonts.inter(
                          fontSize: 11.sp,
                          color: const Color(0xFF64748B),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      SizedBox(height: 2.h),
                      TrText(
                        item.schemeEnquired,
                        style: GoogleFonts.inter(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primaryBlue,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  height: 32.h,
                  width: 1.w,
                  color: const Color(0xFFE2E8F0),
                ),
                SizedBox(width: 14.w),
                Expanded(
                  flex: 4,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TrText(
                        'Group ID',
                        style: GoogleFonts.inter(
                          fontSize: 11.sp,
                          color: const Color(0xFF64748B),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      SizedBox(height: 2.h),
                      TrText(
                        item.groupId,
                        style: GoogleFonts.inter(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF111827),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: 12.h),

          // Bottom Action Buttons Row
          Row(
            children: [
              // View Details Outlined Button
              Expanded(
                child: SizedBox(
                  height: 38.h,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        SmoothPageRoute(
                          builder: (context) =>
                              EnquiryDetailsScreen(enquiry: item),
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
                      side: const BorderSide(
                        color: Color(0xFFD1D5DB),
                        width: 1,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(width: 10.w),
              // Call Now Solid Button
              Expanded(
                child: SizedBox(
                  height: 38.h,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      final mobile = item.mobileNumber.trim();
                      if (mobile.isNotEmpty) {
                        VersionApi.openDownloadUrl('tel:$mobile');
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: TrText('Mobile number not available'),
                            backgroundColor: Color(0xFFEF4444),
                          ),
                        );
                      }
                    },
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
}
