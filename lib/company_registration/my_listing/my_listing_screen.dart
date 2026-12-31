import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:true_chit/constants/app_colors.dart';
import 'package:true_chit/widgets/smooth_page_route.dart';
import '../../join_chit/joinchit_screens/notifications_screen.dart';
import '../../services/add_chit_api.dart';
import '../../widgets/bottomnav_register.dart';
import '../register_steps/dashboard.dart';
import 'add_group_step1.dart';
import 'chit_group_model.dart';
import 'package:true_chit/widgets/tr_text.dart';

class MyListingScreen extends StatefulWidget {
  final ChitGroupModel? newChit;

  const MyListingScreen({super.key, this.newChit});

  @override
  State<MyListingScreen> createState() => _MyListingScreenState();
}

class _MyListingScreenState extends State<MyListingScreen> {
  int _selectedFilter = 0; // 0: All Chits, 1: Active, 2: Inactive
  bool _isLoading = true;
  String? _errorMessage;
  List<ChitGroupModel> _chitList = [];

  @override
  void initState() {
    super.initState();
    _loadListings();
  }

  Future<void> _loadListings() async {
    if (mounted) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    final result = await AddChitApi.fetchMyListings();
    if (!mounted) return;

    if (!result.success) {
      setState(() {
        _isLoading = false;
        _errorMessage = result.message;
      });
      return;
    }

    setState(() {
      _chitList = result.schemes;
      _isLoading = false;
      _errorMessage = null;
    });
  }

  List<ChitGroupModel> get _filteredList {
    if (_selectedFilter == 1) {
      return _chitList.where((c) => c.isActive).toList();
    } else if (_selectedFilter == 2) {
      return _chitList.where((c) => !c.isActive).toList();
    }
    return _chitList;
  }

  void _onBottomNavTap(int index) {
    BottomNavRegister.handleNavTap(context, index, 1);
  }

  Future<void> _openAddOrEdit([ChitGroupModel? model]) async {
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

  void _showSchemeDetails(ChitGroupModel item) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.72,
          minChildSize: 0.45,
          maxChildSize: 0.92,
          expand: false,
          builder: (context, scrollController) {
            return SingleChildScrollView(
              controller: scrollController,
              padding: EdgeInsets.fromLTRB(18.w, 12.h, 18.w, 24.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40.w,
                      height: 4.h,
                      decoration: BoxDecoration(
                        color: const Color(0xFFCBD5E1),
                        borderRadius: BorderRadius.circular(2.r),
                      ),
                    ),
                  ),
                  SizedBox(height: 16.h),
                  Row(
                    children: [
                      Expanded(
                        child: TrText(
                          item.schemeName.isNotEmpty ? item.schemeName : '-',
                          style: GoogleFonts.inter(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF0F172A),
                          ),
                        ),
                      ),
                      _buildStatusBadge(item.isActive),
                    ],
                  ),
                  SizedBox(height: 4.h),
                  TrText(
                    'Group ID: ${item.groupId.isNotEmpty ? item.groupId : '-'}',
                    style: GoogleFonts.inter(
                      fontSize: 13.sp,
                      color: const Color(0xFF64748B),
                    ),
                  ),
                  SizedBox(height: 16.h),
                  _detailSection('Scheme Information', [
                    _detailRow('Chit Type', item.chitType),
                    _detailRow('Branch', item.branch),
                    _detailRow(
                        'Chit Value',
                        ChitGroupModel.formatIndianAmount(item.targetAmount)),
                    _detailRow(
                        'Due Amount',
                        ChitGroupModel.formatIndianAmount(
                            item.monthlySubscription)),
                    _detailRow('Maximum Bid',
                        ChitGroupModel.formatIndianAmount(item.maximumBid)),
                    if (item.dividendInfo.isNotEmpty)
                      _detailRow('Dividend Info', item.dividendInfo),
                  ]),
                  SizedBox(height: 12.h),
                  _detailSection('Group & Schedule', [
                    _detailRow('Total Subscribers', item.totalMembers),
                    _detailRow('Vacancy', item.availableVacancies),
                    _detailRow(
                      'Duration',
                      item.durationDigits.isNotEmpty
                          ? '${item.durationDigits} Months'
                          : '-',
                    ),
                    _detailRow('Installment Type', item.frequency),
                    _detailRow('Start Date', item.startDate),
                    _detailRow('Description', item.description),
                    _detailRow('Terms & Conditions', item.termsAndConditions),
                    _detailRow('Contact Info', item.contactInfo),
                  ]),
                  SizedBox(height: 12.h),
                  _detailSection('PSO, Agreement & FD', [
                    _detailRow('PSO Date', item.psoDate),
                    _detailRow('PSO Number', item.psoNo),
                    _detailRow('Agreement Date', item.agrDate),
                    _detailRow('Agreement Number', item.agrNum),
                    _detailRow('FD Date', item.fdDate),
                    _detailRow('FD Number', item.fdNo),
                    _detailRow('FD Maturity', item.fdMaturity),
                    _detailRow(
                      'FD Amount',
                      item.fdAmount.isNotEmpty
                          ? ChitGroupModel.formatIndianAmount(item.fdAmount)
                          : '-',
                    ),
                    if (item.addedOn.isNotEmpty)
                      _detailRow('Added On', item.addedOn),
                  ]),
                  if (item.tariffImageUrl.isNotEmpty) ...[
                    SizedBox(height: 12.h),
                    TrText(
                      'Tariff Chart',
                      style: GoogleFonts.inter(
                        fontSize: 13.5.sp,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF15468D),
                      ),
                    ),
                    SizedBox(height: 8.h),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12.r),
                      child: Image.network(
                        item.tariffImageUrl,
                        width: double.infinity,
                        height: 180.h,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          width: double.infinity,
                          padding: EdgeInsets.all(12.r),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          child: TrText(
                            item.tariffImageUrl,
                            style: GoogleFonts.inter(
                              fontSize: 12.sp,
                              color: const Color(0xFF475569),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _detailSection(String title, List<Widget> rows) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TrText(
            title,
            style: GoogleFonts.inter(
              fontSize: 13.5.sp,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF15468D),
            ),
          ),
          SizedBox(height: 10.h),
          ...rows,
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    final display = value.trim().isNotEmpty ? value.trim() : '-';
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TrText(
            label,
            style: GoogleFonts.inter(
              fontSize: 12.5.sp,
              color: const Color(0xFF64748B),
            ),
          ),
          SizedBox(width: 12.w),
          Flexible(
            child: TrText(
              display,
              textAlign: TextAlign.end,
              style: GoogleFonts.inter(
                fontSize: 12.5.sp,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF0F172A),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredList;

    return Scaffold(
      backgroundColor: const Color(0xFFF7FAFC),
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
          'My Chit',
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

            // Filter Chips Row
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Row(
                children: [
                  _buildFilterChip(0, 'All Chits'),
                  SizedBox(width: 10.w),
                  _buildFilterChip(1, 'Active'),
                  SizedBox(width: 10.w),
                  _buildFilterChip(2, 'Inactive'),
                ],
              ),
            ),

            SizedBox(height: 16.h),

            // Listing Count & + Add New Button Row
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TrText(
                    '${filtered.length} ${filtered.length == 1 ? 'Listing' : 'Listings'}',
                    style: GoogleFonts.inter(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w500,
                      color: Colors.black,
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: () => _openAddOrEdit(),
                    icon: Icon(Icons.add, size: 16.sp, color: Colors.white),
                    label: TrText(
                      'Add New',
                      style: GoogleFonts.inter(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF5FB111),
                      elevation: 3,
                      shadowColor:
                          const Color(0xFF5FB111).withValues(alpha: 0.4),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20.r),
                      ),
                      padding: EdgeInsets.symmetric(
                        horizontal: 14.w,
                        vertical: 8.h,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: 20.h),

            // Scrollable List of Chits
            Expanded(
              child: _buildBodyContent(filtered),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavRegister(
        currentIndex: 1,
        onTap: _onBottomNavTap,
      ),
    );
  }

  Widget _buildBodyContent(List<ChitGroupModel> filtered) {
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
                size: 42.sp,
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
              SizedBox(height: 16.h),
              ElevatedButton(
                onPressed: _loadListings,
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

    if (filtered.isEmpty) {
      return RefreshIndicator(
        onRefresh: _loadListings,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            SizedBox(height: 90.h),
            Icon(
              Icons.inventory_2_outlined,
              size: 48.sp,
              color: const Color(0xFF94A3B8),
            ),
            SizedBox(height: 12.h),
            TrText(
              _selectedFilter == 2
                  ? 'No inactive chit schemes found'
                  : 'No chit schemes found',
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 15.sp,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF475569),
              ),
            ),
            SizedBox(height: 6.h),
            TrText(
              'Tap "Add New" to publish a chit scheme.',
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 13.sp,
                color: const Color(0xFF94A3B8),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadListings,
      color: AppColors.primaryBlue,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 16.h),
        itemCount: filtered.length,
        separatorBuilder: (context, index) => SizedBox(height: 20.h),
        itemBuilder: (context, index) {
          return _buildChitCard(filtered[index]);
        },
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
          border: Border.all(
            color: AppColors.primaryBlue,
            width: 1,
          ),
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

  Widget _buildStatusBadge(bool isActive) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 12.w,
        vertical: 4.h,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isActive
              ? const [Color(0xFF139618), Color(0xFF0BE5E5)]
              : const [Color(0xFFDC2626), Color(0xFFF97316)],
        ),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: TrText(
        isActive ? 'Active' : 'Inactive',
        style: GoogleFonts.inter(
          fontSize: 11.sp,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _buildChitCard(ChitGroupModel item) {
    return InkWell(
      onTap: () => _showSchemeDetails(item),
      borderRadius: BorderRadius.circular(16.r),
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
              color: const Color(0xFFE0FBFF),
              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
              child: Row(
                children: [
                  Image.asset(
                    'assets/dashboard/leafcoin.png',
                    height: 40.h,
                    width: 40.w,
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
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF0F172A),
                          ),
                        ),
                        SizedBox(height: 2.h),
                        TrText(
                          'Group ID: ${item.groupId.isNotEmpty ? item.groupId : "-"}${item.branch.isNotEmpty ? "  ${item.branch}" : ""}',
                          style: GoogleFonts.inter(
                            fontSize: 11.5.sp,
                            color: const Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  ),
                  _buildStatusBadge(item.isActive),
                  SizedBox(width: 8.w),
                  GestureDetector(
                    onTap: () => _openAddOrEdit(item),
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
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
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
            fontSize: 9.sp,
            fontWeight: FontWeight.w500,
            color: const Color(0xCCFFFFFF),
          ),
        ),
        SizedBox(height: 2.h),
        TrText(
          value,
          style: GoogleFonts.inter(
            fontSize: 14.sp,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
      ],
    );
  }
}
