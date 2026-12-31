import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:true_chit/widgets/smooth_page_route.dart';
import '../../services/add_chit_api.dart';
import '../../widgets/bottomnav_joinchit.dart';
import '../../widgets/chit_owner_logo.dart';
import 'chit_group_details_screen.dart';
import 'filter_chit_bottom_sheet.dart';
import 'notifications_screen.dart';
import 'saved_chits_manager.dart';
import 'package:true_chit/widgets/tr_text.dart';

class NewChitsScreen extends StatefulWidget {
  const NewChitsScreen({super.key});

  @override
  State<NewChitsScreen> createState() => _NewChitsScreenState();
}

class _NewChitsScreenState extends State<NewChitsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = 'All';
  Map<String, dynamic> _activeFilters = {};

  bool _isLoading = true;
  String? _errorMessage;
  List<Map<String, dynamic>> _allChits = [];

  @override
  void initState() {
    super.initState();
    _loadChitPlans();
    SavedChitsManager.loadWishlist(showLoader: false);
  }

  Future<void> _loadChitPlans() async {
    if (mounted) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    final result = await AddChitApi.fetchChitPlans();
    if (!mounted) return;

    if (!result.success) {
      setState(() {
        _isLoading = false;
        _errorMessage = result.message;
      });
      return;
    }

    setState(() {
      _allChits = result.schemes.map((s) => s.toChitPlanMap()).toList();
      _isLoading = false;
      _errorMessage = null;
    });
  }

  List<String> get _categories {
    final cats = <String>['All'];
    for (final chit in _allChits) {
      final cat = '${chit['category'] ?? ''}'.trim();
      if (cat.isNotEmpty && !cats.contains(cat)) {
        cats.add(cat);
      }
    }
    return cats;
  }

  bool _matchesAmountRange(int rawAmount, String range) {
    if (range.contains('25,000') && range.contains('50,000')) {
      return rawAmount >= 25000 && rawAmount <= 50000;
    }
    if (range.contains('50,000') && range.contains('1,00,000')) {
      return rawAmount >= 50000 && rawAmount <= 100000;
    }
    if (range.contains('1,00,000') && range.contains('2,00,000')) {
      return rawAmount >= 100000 && rawAmount <= 200000;
    }
    if (range.contains('2,00,000+')) {
      return rawAmount >= 200000;
    }
    return true;
  }

  List<Map<String, dynamic>> get _filteredChits {
    final query = _searchController.text.trim().toLowerCase();
    final filterAmount = _activeFilters['amount'] as String?;
    final filterDuration = _activeFilters['duration'] as String?;
    final filterLocation =
        (_activeFilters['location'] as String? ?? '').trim().toLowerCase();
    final filterAvailability = _activeFilters['availability'] as String?;

    return _allChits.where((chit) {
      final matchesCategory =
          _selectedCategory == 'All' || chit['category'] == _selectedCategory;

      final matchesSearch = query.isEmpty ||
          chit['companyName'].toString().toLowerCase().contains(query) ||
          chit['schemeName'].toString().toLowerCase().contains(query) ||
          chit['location'].toString().toLowerCase().contains(query) ||
          chit['amount'].toString().toLowerCase().contains(query) ||
          chit['groupId'].toString().toLowerCase().contains(query);

      final rawAmount = (chit['rawAmount'] as int?) ?? 0;
      final matchesAmount =
          filterAmount == null || _matchesAmountRange(rawAmount, filterAmount);

      final chitFreq =
          '${chit['frequency'] ?? chit['chitType'] ?? ''}'.toLowerCase();
      final matchesDuration = filterDuration == null ||
          chitFreq.contains(filterDuration.toLowerCase());

      final matchesLocation = filterLocation.isEmpty ||
          chit['location'].toString().toLowerCase().contains(filterLocation) ||
          chit['branch'].toString().toLowerCase().contains(filterLocation);

      final rawVacancy = (chit['rawVacancy'] as int?) ?? 0;
      final matchesAvailability =
          filterAvailability != 'Available groups' || rawVacancy > 0;

      return matchesCategory &&
          matchesSearch &&
          matchesAmount &&
          matchesDuration &&
          matchesLocation &&
          matchesAvailability;
    }).toList();
  }

  void _onBottomNavTap(int index) {
    BottomNavJoinChit.handleNavTap(context, index, 1);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: _buildAppBar(),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadChitPlans,
          color: const Color(0xFF15468D),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: ClampingScrollPhysics(),
            ),
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSearchBar(),
                      SizedBox(height: 14.h),
                      _buildCategoryPills(),
                      SizedBox(height: 16.h),
                      _buildPlansBody(),
                      SizedBox(height: 16.h),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: BottomNavJoinChit(
        currentIndex: 1,
        onTap: _onBottomNavTap,
      ),
    );
  }

  Widget _buildPlansBody() {
    if (_isLoading) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 60.h),
        child: const Center(
          child: CircularProgressIndicator(color: Color(0xFF15468D)),
        ),
      );
    }

    if (_errorMessage != null) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 48.h, horizontal: 16.w),
        child: Center(
          child: Column(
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
                onPressed: _loadChitPlans,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF15468D),
                  foregroundColor: Colors.white,
                ),
                child: const TrText('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    return ValueListenableBuilder<List<Map<String, dynamic>>>(
      valueListenable: SavedChitsManager.savedListNotifier,
      builder: (context, savedList, _) {
        final displayed = _filteredChits;

        if (displayed.isEmpty) {
          return Center(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 40.h),
              child: Column(
                children: [
                  Icon(
                    Icons.search_off_rounded,
                    size: 48.sp,
                    color: const Color(0xFF94A3B8),
                  ),
                  SizedBox(height: 12.h),
                  TrText(
                    'No chit plans found',
                    style: GoogleFonts.inter(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF475569),
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        return ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: displayed.length,
          separatorBuilder: (context, index) => SizedBox(height: 14.h),
          itemBuilder: (context, index) {
            final chit = displayed[index];
            final isSaved = SavedChitsManager.isSaved('${chit['id']}');

            return _buildChitCard(
              chit: chit,
              isSaved: isSaved,
              onToggleSave: () async {
                final messenger = ScaffoldMessenger.of(context);
                final res = await SavedChitsManager.toggleSave(chit);
                if (!mounted) return;
                messenger.hideCurrentSnackBar();
                messenger.showSnackBar(
                  SnackBar(
                    content: TrText(
                      res.message,
                      style: GoogleFonts.inter(fontSize: 13.sp),
                    ),
                    duration: const Duration(seconds: 2),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
              onViewDetails: () {
                Navigator.push(
                  context,
                  SmoothPageRoute(
                    builder: (context) => ChitGroupDetailsScreen(chitData: chit),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      titleSpacing: 0,
      surfaceTintColor: Colors.transparent,
      leading: IconButton(
        onPressed: () {
          BottomNavJoinChit.handleNavTap(context, 0, 1);
        },
        icon: Icon(
          Icons.arrow_back_ios_new_rounded,
          size: 20.sp,
          color: const Color(0xFF172B4D),
        ),
      ),
      title: TrText(
        'Chit Plans',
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

  Widget _buildSearchBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28.r),
        border: Border.all(color: const Color(0xFFDCE5F0), width: 1),
        boxShadow: const [
          BoxShadow(
            offset: Offset(0, 1),
            blurRadius: 2,
            spreadRadius: 0,
            color: Color(0x0D000000),
          ),
        ],
      ),
      child: Row(
        children: [
          Padding(
            padding: EdgeInsets.only(left: 14.w, right: 8.w),
            child: Image.asset(
              'assets/joinchit/search.png',
              width: 18.w,
              height: 18.w,
              fit: BoxFit.contain,
            ),
          ),
          Expanded(
            child: TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              style: GoogleFonts.inter(
                fontSize: 14.sp,
                color: const Color(0xFF0F172A),
              ),
              decoration: InputDecoration(
                hintText: context.tr('Search company or scheme...'),
                hintStyle: GoogleFonts.inter(
                  fontSize: 13.5.sp,
                  color: const Color(0xFF929292),
                ),
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.symmetric(vertical: 12.h),
              ),
            ),
          ),
          InkWell(
            onTap: () {
              showFilterChitGroupsBottomSheet(
                context,
                onApply: (filters) {
                  setState(() {
                    _activeFilters = filters;
                  });
                },
              );
            },
            borderRadius: BorderRadius.circular(20.r),
            child: Padding(
              padding: EdgeInsets.all(10.r),
              child: Image.asset(
                'assets/joinchit/sortby.png',
                width: 20.w,
                height: 20.w,
                fit: BoxFit.contain,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryPills() {
    final cats = _categories;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: cats.map((category) {
          final isSelected = _selectedCategory == category;
          return Padding(
            padding: EdgeInsets.only(right: 10.w),
            child: InkWell(
              onTap: () {
                setState(() {
                  _selectedCategory = category;
                });
              },
              borderRadius: BorderRadius.circular(24.r),
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 8.h),
                decoration: BoxDecoration(
                  gradient: isSelected
                      ? const LinearGradient(
                          begin: Alignment(-0.88, -0.47),
                          end: Alignment(0.88, 0.47),
                          colors: [Color(0xFF1E64C8), Color(0xFF174C99)],
                        )
                      : null,
                  color: isSelected ? null : Colors.white,
                  borderRadius: BorderRadius.circular(24.r),
                  border: isSelected
                      ? null
                      : Border.all(color: const Color(0xFFC5CBD9), width: 1),
                ),
                child: TrText(
                  category,
                  style: GoogleFonts.inter(
                    fontSize: 13.5.sp,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    color: isSelected ? Colors.white : const Color(0xFF15468D),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildChitCard({
    required Map<String, dynamic> chit,
    required bool isSaved,
    required VoidCallback onToggleSave,
    required VoidCallback onViewDetails,
  }) {
    final companyName = '${chit['companyName'] ?? '-'}';
    final location = '${chit['location'] ?? '-'}';
    final schemeName = '${chit['schemeName'] ?? ''}';
    final chitType = '${chit['chitType'] ?? 'Monthly'}';
    final tickets = '${chit['tickets'] ?? '0 tickets left'}';
    final amount = '${chit['amount'] ?? '-'}';
    final logoUrl = '${chit['ownerLogo'] ?? ''}';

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
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16.r),
        child: Stack(
          children: [
            Positioned(
              top: 0,
              left: 0,
              child: Container(
                width: 48.w,
                height: 58.h,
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
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ChitOwnerLogo(logoUrl: logoUrl, size: 54),
                      SizedBox(width: 10.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Image.asset(
                                  'assets/joinchit/building.png',
                                  width: 14.w,
                                  height: 14.w,
                                  fit: BoxFit.contain,
                                ),
                                SizedBox(width: 4.w),
                                Expanded(
                                  child: TrText(
                                    companyName,
                                    style: GoogleFonts.inter(
                                      fontSize: 12.sp,
                                      fontWeight: FontWeight.w700,
                                      color: const Color(0xFF102B50),
                                      height: 21.25 / 11,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                SizedBox(width: 4.w),
                                Image.asset(
                                  'assets/joinchit/verified.png',
                                  width: 14.w,
                                  height: 14.w,
                                  fit: BoxFit.contain,
                                ),
                              ],
                            ),
                            SizedBox(height: 2.h),
                            Row(
                              children: [
                                Icon(
                                  Icons.location_on,
                                  size: 13.sp,
                                  color: const Color(0xFF174B98),
                                ),
                                SizedBox(width: 3.w),
                                Expanded(
                                  child: TrText(
                                    location,
                                    style: GoogleFonts.inter(
                                      fontSize: 11.sp,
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
                            SizedBox(height: 8.h),
                            if (schemeName.isNotEmpty)
                              Padding(
                                padding: EdgeInsets.only(bottom: 2.h),
                                child: TrText(
                                  'Scheme Name: $schemeName',
                                  style: GoogleFonts.inter(
                                    fontSize: 12.sp,
                                    fontWeight: FontWeight.w500,
                                    color: const Color(0xFF475569),
                                  ),
                                ),
                              ),
                            TrText(
                              amount,
                              style: GoogleFonts.inter(
                                fontSize: 17.sp,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF102B50),
                                height: 21.25 / 17,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: 6.w),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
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
                          if (tickets.isNotEmpty) ...[
                            SizedBox(height: 4.h),
                            TrText(
                              tickets,
                              style: GoogleFonts.inter(
                                fontSize: 10.sp,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFFF04438),
                                height: 15 / 10,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                  SizedBox(height: 10.h),
                  const Divider(height: 1, color: Color(0xFFF0F0F0)),
                  SizedBox(height: 8.h),
                  Row(
                    children: [
                      InkWell(
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: TrText(
                                'Added to compare list',
                                style: GoogleFonts.inter(fontSize: 13.sp),
                              ),
                              duration: const Duration(seconds: 1),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        },
                        borderRadius: BorderRadius.circular(6.r),
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 6.w,
                            vertical: 4.h,
                          ),
                          child: Row(
                            children: [
                              TrText(
                                'Compare',
                                style: GoogleFonts.inter(
                                  fontSize: 12.5.sp,
                                  fontWeight: FontWeight.w500,
                                  color: const Color(0xFF102B50),
                                ),
                              ),
                              SizedBox(width: 4.w),
                              Image.asset(
                                'assets/joinchit/compare.png',
                                width: 14.w,
                                height: 14.w,
                                fit: BoxFit.contain,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        onPressed: onToggleSave,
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
                        padding: EdgeInsets.symmetric(horizontal: 8.w),
                        constraints: const BoxConstraints(),
                      ),
                      SizedBox(width: 8.w),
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
                          onPressed: onViewDetails,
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
}
