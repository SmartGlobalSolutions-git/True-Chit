import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:true_chit/widgets/tr_text.dart';

class RecentlyViewedScreen extends StatefulWidget {
  const RecentlyViewedScreen({super.key});

  @override
  State<RecentlyViewedScreen> createState() => _RecentlyViewedScreenState();
}

class _RecentlyViewedScreenState extends State<RecentlyViewedScreen> {
  int _selectedFilter = 0; // 0: All, 1: Popular
  final String _selectedSort = 'Sort by';

  final List<Map<String, dynamic>> _items = [
    {
      'companyName': 'Sri Lakshmi Chits Pvt. Ltd',
      'location': 'Coimbatore, Tamil Nadu',
      'amount': '1,00,000 Chit',
      'isVerified': true,
      'isPopular': true,
    },
    {
      'companyName': 'Sri Lakshmi Chits Pvt. Ltd',
      'location': 'Coimbatore, Tamil Nadu',
      'amount': '2,00,000 Chit',
      'isVerified': true,
      'isPopular': false,
    },
    {
      'companyName': 'Sri Lakshmi Chits Pvt. Ltd',
      'location': 'Coimbatore, Tamil Nadu',
      'amount': '2,00,000 Chit',
      'isVerified': true,
      'isPopular': true,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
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
          'Recently Viewed',
          style: GoogleFonts.inter(
            fontSize: 18.sp,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF172B4D),
          ),
        ),
        centerTitle: false,
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Search Bar & Filter Row in White Container
            Container(
              color: Colors.white,
              padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 16.h),
              child: Column(
                children: [
                  // Search Input
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24.r),
                      border: Border.all(
                        color: const Color(0xFFCBD5E1),
                        width: 1.2,
                      ),
                    ),
                    child: TextField(
                      decoration: InputDecoration(
                        hintText: context.tr('Search company...'),
                        hintStyle: GoogleFonts.inter(
                          fontSize: 14.sp,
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

                  SizedBox(height: 14.h),

                  // Filter Row: All, Popular, Sort by
                  Row(
                    children: [
                      _buildFilterChip(0, 'All'),
                      SizedBox(width: 10.w),
                      _buildFilterChip(1, 'Popular'),
                      const Spacer(),
                      // Sort by dropdown pill
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 14.w,
                          vertical: 6.h,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20.r),
                          border: Border.all(
                            color: const Color(0xFFCBD5E1),
                            width: 1.2,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            TrText(
                              _selectedSort,
                              style: GoogleFonts.inter(
                                fontSize: 13.sp,
                                fontWeight: FontWeight.w500,
                                color: const Color(0xFF0F172A),
                              ),
                            ),
                            SizedBox(width: 4.w),
                            Icon(
                              Icons.keyboard_arrow_down_rounded,
                              size: 18.sp,
                              color: const Color(0xFF64748B),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            SizedBox(height: 16.h),

            // Groups Count text
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: TrText(
                '2 Groups',
                style: GoogleFonts.inter(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF0F172A),
                ),
              ),
            ),

            SizedBox(height: 12.h),

            // List of Cards
            Expanded(
              child: ListView.separated(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
                itemCount: _items.length,
                separatorBuilder: (context, index) => SizedBox(height: 12.h),
                itemBuilder: (context, index) {
                  final it = _items[index];
                  return _buildChitItemCard(it);
                },
              ),
            ),
          ],
        ),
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
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 7.h),
        decoration: BoxDecoration(
          gradient: isSelected
                      ? const LinearGradient(
                          begin: Alignment(
                            -0.88,
                            -0.47,
                          ), // linear-gradient(118.63deg, #1E64C8 1.23%, #174C99 98.77%)
                          end: Alignment(0.88, 0.47),
                          colors: [Color(0xFF1E64C8), Color(0xFF174C99)],
                        )
                      : null,
          borderRadius: BorderRadius.circular(20.r),
          border: isSelected
                      ? null
                      : Border.all(color: const Color(0xFFC5CBD9), width: 1),
        ),
        child: TrText(
          label,
          style: GoogleFonts.inter(
            fontSize: 13.sp,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            color: isSelected ? Colors.white : const Color(0xFF0F172A),
          ),
        ),
      ),
    );
  }

  Widget _buildChitItemCard(Map<String, dynamic> it) {
    return Container(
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
              border: Border.all(color: const Color(0xFFE2E8F0), width: 1.5),
            ),
            padding: EdgeInsets.all(6.r),
            child: Image.asset(
              'assets/joinchit/sri_lashmi.png',
              fit: BoxFit.contain,
            ),
          ),
          SizedBox(width: 14.w),

          // Details Column
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: TrText(
                        it['companyName'],
                        style: GoogleFonts.inter(
                          fontSize: 13.5.sp,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF102B50),
                        ),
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
                SizedBox(height: 4.h),
                Row(
                  children: [
                    Icon(
                      Icons.location_on,
                      size: 13.5.sp,
                      color: const Color(0xFF102B50),
                    ),
                    SizedBox(width: 4.w),
                    TrText(
                      it['location'],
                      style: GoogleFonts.inter(
                        fontSize: 11.5.sp,
                        color: const Color(0xFF102B50),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 4.h),
                TrText(
                  it['amount'],
                  style: GoogleFonts.inter(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF102B50),
                  ),
                ),
              ],
            ),
          ),

          // Chevron Right
          Icon(
            Icons.chevron_right_rounded,
            size: 22.sp,
            color: const Color(0xFF102B50),
          ),
        ],
      ),
    );
  }
}
