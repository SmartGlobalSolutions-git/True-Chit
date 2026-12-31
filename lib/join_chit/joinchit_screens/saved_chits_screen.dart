import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:true_chit/widgets/smooth_page_route.dart';
import '../../widgets/bottomnav_joinchit.dart';
import '../../widgets/chit_owner_logo.dart';
import 'chit_group_details_screen.dart';
import 'notifications_screen.dart';
import 'saved_chits_manager.dart';
import 'package:true_chit/widgets/tr_text.dart';

class SavedChitsScreen extends StatefulWidget {
  const SavedChitsScreen({super.key});

  @override
  State<SavedChitsScreen> createState() => _SavedChitsScreenState();
}

class _SavedChitsScreenState extends State<SavedChitsScreen> {
  String _selectedSort = 'Default';

  @override
  void initState() {
    super.initState();
    SavedChitsManager.loadWishlist();
  }

  void _onBottomNavTap(int index) {
    BottomNavJoinChit.handleNavTap(context, index, 2);
  }

  List<Map<String, dynamic>> _sortedItems(List<Map<String, dynamic>> raw) {
    final list = List<Map<String, dynamic>>.from(raw);
    if (_selectedSort == 'Amount: Low to High') {
      list.sort((a, b) =>
          ((a['rawAmount'] as int?) ?? 0).compareTo((b['rawAmount'] as int?) ?? 0));
    } else if (_selectedSort == 'Amount: High to Low') {
      list.sort((a, b) =>
          ((b['rawAmount'] as int?) ?? 0).compareTo((a['rawAmount'] as int?) ?? 0));
    } else if (_selectedSort == 'Recently Saved') {
      list.sort((a, b) {
        final wa = int.tryParse('${a['wishlistId'] ?? ''}') ?? 0;
        final wb = int.tryParse('${b['wishlistId'] ?? ''}') ?? 0;
        return wb.compareTo(wa);
      });
    }
    return list;
  }

  void _showSortMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TrText(
                  'Sort Saved Chits',
                  style: GoogleFonts.inter(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF0F172A),
                  ),
                ),
                SizedBox(height: 12.h),
                _buildSortOption(ctx, 'Default', 'Default'),
                _buildSortOption(
                    ctx, 'Amount: Low to High', 'Amount: Low to High'),
                _buildSortOption(
                    ctx, 'Amount: High to Low', 'Amount: High to Low'),
                _buildSortOption(ctx, 'Recently Saved', 'Recently Saved'),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSortOption(BuildContext ctx, String label, String value) {
    final isSelected = _selectedSort == value;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: TrText(
        label,
        style: GoogleFonts.inter(
          fontSize: 14.sp,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
          color: isSelected ? const Color(0xFF0C538E) : const Color(0xFF334155),
        ),
      ),
      trailing: isSelected
          ? const Icon(Icons.check, color: Color(0xFF0C538E))
          : null,
      onTap: () {
        setState(() => _selectedSort = value);
        Navigator.pop(ctx);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: _buildAppBar(),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ValueListenableBuilder<bool>(
                valueListenable: SavedChitsManager.loadingNotifier,
                builder: (context, isLoading, _) {
                  return ValueListenableBuilder<String?>(
                    valueListenable: SavedChitsManager.errorNotifier,
                    builder: (context, errorMessage, _) {
                      return ValueListenableBuilder<List<Map<String, dynamic>>>(
                        valueListenable: SavedChitsManager.savedListNotifier,
                        builder: (context, rawList, _) {
                          final savedList = _sortedItems(rawList);

                          if (isLoading && savedList.isEmpty) {
                            return const Center(
                              child: CircularProgressIndicator(
                                color: Color(0xFF15468D),
                              ),
                            );
                          }

                          if (errorMessage != null && savedList.isEmpty) {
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
                                      errorMessage,
                                      textAlign: TextAlign.center,
                                      style: GoogleFonts.inter(
                                        fontSize: 14.sp,
                                        color: const Color(0xFF475569),
                                      ),
                                    ),
                                    SizedBox(height: 14.h),
                                    ElevatedButton(
                                      onPressed: () =>
                                          SavedChitsManager.loadWishlist(),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor:
                                            const Color(0xFF15468D),
                                        foregroundColor: Colors.white,
                                      ),
                                      child: const TrText('Retry'),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }

                          return RefreshIndicator(
                            onRefresh: () => SavedChitsManager.loadWishlist(
                                showLoader: false),
                            color: const Color(0xFF15468D),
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
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      TrText(
                                        '${savedList.length} ${savedList.length == 1 ? 'Saved Group' : 'Saved Groups'}',
                                        style: GoogleFonts.inter(
                                          fontSize: 16.sp,
                                          fontWeight: FontWeight.w700,
                                          color: const Color(0xFF0F172A),
                                        ),
                                      ),
                                      InkWell(
                                        onTap: () => _showSortMenu(context),
                                        borderRadius:
                                            BorderRadius.circular(20.r),
                                        child: Container(
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 12.w,
                                            vertical: 6.h,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            borderRadius:
                                                BorderRadius.circular(20.r),
                                            border: Border.all(
                                              color: const Color(0xFFE2E8F0),
                                            ),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              TrText(
                                                'Sort by',
                                                style: GoogleFonts.inter(
                                                  fontSize: 12.5.sp,
                                                  fontWeight: FontWeight.w500,
                                                  color:
                                                      const Color(0xFF334155),
                                                ),
                                              ),
                                              SizedBox(width: 4.w),
                                              Icon(
                                                Icons
                                                    .keyboard_arrow_down_rounded,
                                                size: 18.sp,
                                                color: const Color(0xFF64748B),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 14.h),
                                  if (savedList.isEmpty)
                                    _buildEmptyState()
                                  else
                                    ListView.separated(
                                      shrinkWrap: true,
                                      physics:
                                          const NeverScrollableScrollPhysics(),
                                      itemCount: savedList.length,
                                      separatorBuilder: (context, index) =>
                                          SizedBox(height: 14.h),
                                      itemBuilder: (context, index) {
                                        return _buildSavedCard(
                                            savedList[index]);
                                      },
                                    ),
                                  SizedBox(height: 20.h),
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavJoinChit(
        currentIndex: 2,
        onTap: _onBottomNavTap,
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
        onPressed: () {
          BottomNavJoinChit.handleNavTap(context, 0, 2);
        },
        icon: Icon(
          Icons.arrow_back_ios_new_rounded,
          size: 20.sp,
          color: const Color(0xFF172B4D),
        ),
      ),
      title: TrText(
        'Saved Chits',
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

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 60.h),
        child: Column(
          children: [
            Container(
              width: 72.w,
              height: 72.w,
              decoration: const BoxDecoration(
                color: Color(0xFFE0F2FE),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.bookmark_border_rounded,
                size: 38.sp,
                color: const Color(0xFF0C538E),
              ),
            ),
            SizedBox(height: 16.h),
            TrText(
              'No Saved Chits Yet',
              style: GoogleFonts.inter(
                fontSize: 17.sp,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF0F172A),
              ),
            ),
            SizedBox(height: 6.h),
            TrText(
              'Bookmark your favourite chit groups\nto quickly compare and review them here.',
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 13.sp,
                color: const Color(0xFF64748B),
                height: 1.4,
              ),
            ),
            SizedBox(height: 20.h),
            ElevatedButton(
              onPressed: () {
                BottomNavJoinChit.handleNavTap(context, 1, 2);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0C538E),
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(
                  horizontal: 24.w,
                  vertical: 11.h,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24.r),
                ),
              ),
              child: TrText(
                'Explore Chit Plans',
                style: GoogleFonts.inter(
                  fontSize: 13.5.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSavedCard(Map<String, dynamic> item) {
    final companyName = '${item['companyName'] ?? '-'}';
    final location = '${item['location'] ?? '-'}';
    final schemeName = '${item['schemeName'] ?? ''}';
    final chitType = '${item['chitType'] ?? item['category'] ?? 'Monthly'}';
    final tickets = '${item['tickets'] ?? ''}'.trim();
    final amount = '${item['amount'] ?? '-'}';
    final logoUrl = '${item['ownerLogo'] ?? ''}';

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
                                    fontWeight: FontWeight.w600,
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
                        onPressed: () async {
                          final messenger = ScaffoldMessenger.of(context);
                          final res = await SavedChitsManager.toggleSave(item);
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
                        icon: const Icon(
                          Icons.bookmark_rounded,
                          color: Color(0xFF15468D),
                        ),
                        iconSize: 22.sp,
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
                          onPressed: () {
                            Navigator.push(
                              context,
                              SmoothPageRoute(
                                builder: (context) =>
                                    ChitGroupDetailsScreen(chitData: item),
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
}
