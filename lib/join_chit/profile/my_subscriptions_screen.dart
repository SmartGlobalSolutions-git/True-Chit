import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:true_chit/widgets/tr_text.dart';

class MySubscriptionsScreen extends StatefulWidget {
  const MySubscriptionsScreen({super.key});

  @override
  State<MySubscriptionsScreen> createState() => _MySubscriptionsScreenState();
}

class _MySubscriptionsScreenState extends State<MySubscriptionsScreen> {
  bool _isYearly = true;
  String _selectedPlan = 'Pro';

  final List<Map<String, dynamic>> _plans = [
    {
      'id': 'Pro',
      'name': 'Pro',
      'subtitle': 'Best for active chit investors',
      'monthlyPrice': '159',
      'yearlyPrice': '1,599',
      'oldYearlyPrice': '1,997',
      'iconAsset': 'assets/subscription_images/diamond.png',
      'isPopular': true,
      'features': [
        'Unlimited chit searches',
        'Enquiry alerts',
        'Saved groups (up to 50)',
        'Priority support',
      ],
    },
    {
      'id': 'Plus',
      'name': 'Plus',
      'subtitle': 'More power, more possibilities',
      'monthlyPrice': '279',
      'yearlyPrice': '2,799',
      'oldYearlyPrice': '3,597',
      'iconAsset': 'assets/subscription_images/plus.png',
      'isPopular': false,
      'features': [
        'Unlimited chit searches',
        'Enquiry alerts',
        'Saved groups (up to 100)',
        'Priority support',
      ],
    },
    {
      'id': 'Premium',
      'name': 'Premium',
      'subtitle': 'For serious investors & businesses',
      'monthlyPrice': '479',
      'yearlyPrice': '4,799',
      'oldYearlyPrice': '5,997',
      'iconAsset': 'assets/subscription_images/crown.png',
      'isPopular': false,
      'features': [
        'Unlimited chit searches',
        'Priority support',
        'Saved groups (Unlimited)',
        'Early access',
      ],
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
          'My Subscriptions',
          style: GoogleFonts.inter(
            fontSize: 18.sp,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF172B4D),
          ),
        ),
        centerTitle: false,
        actions: [
          Container(
            margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
            decoration: BoxDecoration(
              color: const Color(0xFF15468D),
              border: Border.all(color: const Color(0xFFE1D35C), width: 0.8),
              borderRadius: BorderRadius.circular(20.r),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(
                  'assets/subscription_images/double_coin.png',
                  width: 25.w,
                  height: 18.w,
                  fit: BoxFit.cover,
                ),
                SizedBox(width: 6.w),
                TrText(
                  '1',
                  style: GoogleFonts.inter(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: const Color(0xFFD0D3D7), height: 1),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                physics: const ClampingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Hero Top Banner with subscription_banner.png
                    _buildHeroBanner(),

                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Choose a Plan & Monthly/Yearly toggle
                          _buildPlanHeaderToggle(),

                          SizedBox(height: 16.h),

                          // Plan Cards
                          ..._plans.map((plan) => _buildPlanCard(plan)),

                          SizedBox(height: 16.h),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Bottom Continue Button
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 16.h),
              child: SizedBox(
                width: double.infinity,
                height: 48.h,
                child: ElevatedButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: TrText(
                          'Selected $_selectedPlan subscription plan!',
                          style: GoogleFonts.inter(fontSize: 13.sp),
                        ),
                        backgroundColor: const Color(0xFF15468D),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF15468D),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24.r),
                    ),
                  ),
                  child: TrText(
                    'Continue',
                    style: GoogleFonts.inter(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroBanner() {
    return Image.asset(
      'assets/subscription_images/subscription_banner.png',
      width: double.infinity,
      fit: BoxFit.fitWidth,
    );
  }

  Widget _buildPlanHeaderToggle() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: TrText(
            'Choose a Plan',
            style: GoogleFonts.inter(
              fontSize: 16.sp,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF071F4D),
            ),
          ),
        ),
        SizedBox(width: 8.w),

        // Toggle Pill
        Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              padding: EdgeInsets.all(3.r),
              decoration: BoxDecoration(
                color: const Color(0xFFE6ECF5),
                borderRadius: BorderRadius.circular(22.r),
              ),
              child: Row(
                children: [
                  _buildPeriodTab(
                    label: 'Monthly',
                    isActive: !_isYearly,
                    onTap: () => setState(() => _isYearly = false),
                  ),
                  _buildPeriodTab(
                    label: 'Yearly',
                    isActive: _isYearly,
                    onTap: () => setState(() => _isYearly = true),
                  ),
                ],
              ),
            ),

            // Save 20% badge
            Positioned(
              top: -8.h,
              right: 8.w,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                decoration: BoxDecoration(
                  color: const Color(0xFF12B76A),
                  borderRadius: BorderRadius.circular(6.r),
                  boxShadow: const [
                    BoxShadow(
                      offset: Offset(0, 0.84),
                      blurRadius: 1.68,
                      spreadRadius: 0,
                      color: Color(0x0D000000),
                    ),
                  ],
                ),
                child: TrText(
                  'Save 20%',
                  style: GoogleFonts.inter(
                    fontSize: 8.5.sp,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPeriodTab({
    required String label,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18.r),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: context.isTamil ? 10.w : 14.w,
          vertical: 6.h,
        ),
        decoration: BoxDecoration(
          gradient: isActive
              ? const LinearGradient(
                  begin: Alignment.centerRight,
                  end: Alignment.centerLeft,
                  colors: [Color(0xFF092656), Color(0xFF02727F)],
                )
              : null,
          color: isActive ? null : Colors.transparent,
          borderRadius: BorderRadius.circular(18.r),
          boxShadow: isActive
              ? const [
                  BoxShadow(
                    offset: Offset(0, 1),
                    blurRadius: 2,
                    spreadRadius: -1,
                    color: Color(0x1A000000),
                  ),
                  BoxShadow(
                    offset: Offset(0, 1),
                    blurRadius: 3,
                    spreadRadius: 0,
                    color: Color(0x1A000000),
                  ),
                ]
              : null,
        ),
        child: TrText(
          label,
          style: GoogleFonts.inter(
            fontSize: 12.sp,
            fontWeight: FontWeight.w600,
            color: isActive ? Colors.white : const Color(0xFF475569),
          ),
        ),
      ),
    );
  }

  Widget _buildPlanCard(Map<String, dynamic> plan) {
    final isSelected = _selectedPlan == plan['id'];
    final price = _isYearly ? plan['yearlyPrice'] : plan['monthlyPrice'];
    final oldPrice = _isYearly ? plan['oldYearlyPrice'] : null;
    final period = _isYearly ? '/ Year' : '/ Month';
    final features = plan['features'] as List<String>;

    return GestureDetector(
      onTap: () {
        setState(() => _selectedPlan = plan['id']);
      },
      child: Container(
        margin: EdgeInsets.only(bottom: 14.h),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16.r),
          gradient: isSelected
              ? const LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  stops: [0.0, 0.5, 1.0],
                  colors: [
                    Color(0xFF072456),
                    Color(0xFF05436E),
                    Color(0xFF017781),
                  ],
                )
              : null,
          color: isSelected ? null : Colors.white,
          border: isSelected
              ? null
              : Border.all(
                  color: const Color(0xCCE2E8F0),
                  width: 1,
                ),
          boxShadow: isSelected
              ? const [
                  BoxShadow(
                    offset: Offset(0, 4),
                    blurRadius: 6,
                    spreadRadius: -4,
                    color: Color(0x33134E4A),
                  ),
                  BoxShadow(
                    offset: Offset(0, 10),
                    blurRadius: 15,
                    spreadRadius: -3,
                    color: Color(0x33134E4A),
                  ),
                ]
              : const [
                  BoxShadow(
                    offset: Offset(0, 1),
                    blurRadius: 2,
                    spreadRadius: 0,
                    color: Color(0x0D000000),
                  ),
                ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16.r),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Most Popular Banner
              if (plan['isPopular'] == true)
                Container(
                  margin: EdgeInsets.only(left: 12.w, top: 10.h),
                  padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 3.h),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFDB022),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.star, size: 11.sp, color: Color(0xFF593000)),
                      SizedBox(width: 4.w),
                      TrText(
                        'Most Popular',
                        style: GoogleFonts.inter(
                          fontSize: 10.sp,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF593000),
                        ),
                      ),
                    ],
                  ),
                ),

              Padding(
                padding: EdgeInsets.all(14.r),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header Row: Icon + Name + Radio
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12.r),
                          child: BackdropFilter(
                            filter: isSelected
                                ? ImageFilter.blur(sigmaX: 8, sigmaY: 8)
                                : ImageFilter.blur(sigmaX: 0, sigmaY: 0),
                            child: Container(
                              width: 44.w,
                              height: 44.w,
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? const Color(0x26FFFFFF)
                                    : (plan['id'] == 'Plus'
                                        ? const Color(0xFFECFDF5)
                                        : (plan['id'] == 'Pro'
                                            ? const Color(0xFFE0F2FE)
                                            : const Color(0xFFFAF5FF))),
                                borderRadius: BorderRadius.circular(12.r),
                                border: isSelected
                                    ? Border.all(
                                        color: const Color(0x33FFFFFF),
                                        width: 1,
                                      )
                                    : (plan['id'] == 'Plus'
                                        ? Border.all(
                                            color: const Color(0xFFD1FAE5),
                                            width: 1,
                                          )
                                        : (plan['id'] == 'Premium'
                                            ? Border.all(
                                                color: const Color(0xFFF3E8FF),
                                                width: 1,
                                              )
                                            : null)),
                              ),
                              padding: EdgeInsets.all(6.r),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(8.r),
                                child: Image.asset(
                                  plan['iconAsset'],
                                  width: 32.w,
                                  height: 32.w,
                                  fit: BoxFit.contain,
                                ),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              TrText(
                                plan['name'],
                                style: GoogleFonts.inter(
                                  fontSize: 17.sp,
                                  fontWeight: FontWeight.w700,
                                  color: isSelected
                                      ? Colors.white
                                      : const Color(0xFF0F172A),
                                ),
                              ),
                              SizedBox(height: 2.h),
                              TrText(
                                plan['subtitle'],
                                style: GoogleFonts.inter(
                                  fontSize: 11.5.sp,
                                  color: isSelected
                                      ? Colors.white.withValues(alpha: 0.8)
                                      : const Color(0xFF64748B),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          width: 22.sp,
                          height: 22.sp,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isSelected
                                  ? Colors.white
                                  : const Color(0xFFCBD5E1),
                              width: 2,
                            ),
                          ),
                          child: isSelected
                              ? Center(
                                  child: Container(
                                    width: 10.sp,
                                    height: 10.sp,
                                    decoration: const BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Colors.white,
                                    ),
                                  ),
                                )
                              : null,
                        ),
                      ],
                    ),

                    SizedBox(height: 12.h),

                    // Price Row
                    Row(
                      children: [
                        TrText(
                          price,
                          style: GoogleFonts.inter(
                            fontSize: 20.sp,
                            fontWeight: FontWeight.w800,
                            color: isSelected
                                ? const Color(0xFFFCD34D)
                                : const Color(0xFF0F172A),
                          ),
                        ),
                        SizedBox(width: 4.w),
                        TrText(
                          period,
                          style: GoogleFonts.inter(
                            fontSize: 12.sp,
                            color: isSelected
                                ? Colors.white.withValues(alpha: 0.8)
                                : const Color(0xFF64748B),
                          ),
                        ),
                        if (oldPrice != null) ...[
                          SizedBox(width: 8.w),
                          TrText(
                            oldPrice,
                            style: GoogleFonts.inter(
                              fontSize: 12.sp,
                              color: isSelected
                                  ? Colors.white.withValues(alpha: 0.5)
                                  : const Color(0xFF94A3B8),
                              decoration: TextDecoration.lineThrough,
                              decorationColor: const Color(0xFF94A3B8),
                            ),
                          ),
                        ],
                        if (_isYearly) ...[
                          SizedBox(width: 8.w),
                          Container(
                            padding: EdgeInsets.symmetric(
                                horizontal: 6.w, vertical: 2.h),
                            decoration: BoxDecoration(
                              color: const Color(0xFF10B981)
                                  .withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(6.r),
                            ),
                            child: TrText(
                              'Save 20%',
                              style: GoogleFonts.inter(
                                fontSize: 9.sp,
                                fontWeight: FontWeight.w700,
                                color: isSelected
                                    ? const Color(0xFF34D399)
                                    : const Color(0xFF059669),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),

                    SizedBox(height: 12.h),

                    Divider(
                      height: 1,
                      color: isSelected
                          ? Colors.white.withValues(alpha: 0.15)
                          : const Color(0xFFF1F5F9),
                    ),

                    SizedBox(height: 10.h),

                    // Features 2-column grid
                    Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                                child: _buildPlanFeatureItem(
                                    features[0], isSelected)),
                            SizedBox(width: 8.w),
                            Expanded(
                                child: _buildPlanFeatureItem(
                                    features[1], isSelected)),
                          ],
                        ),
                        SizedBox(height: 6.h),
                        Row(
                          children: [
                            Expanded(
                                child: _buildPlanFeatureItem(
                                    features[2], isSelected)),
                            SizedBox(width: 8.w),
                            Expanded(
                                child: _buildPlanFeatureItem(
                                    features[3], isSelected)),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPlanFeatureItem(String feat, bool isSelected) {
    return Row(
      children: [
        Icon(
          Icons.check,
          size: 13.sp,
          color:
              isSelected ? const Color(0xFF38BDF8) : const Color(0xFF10B981),
        ),
        SizedBox(width: 6.w),
        Expanded(
          child: TrText(
            feat,
            style: GoogleFonts.inter(
              fontSize: 10.5.sp,
              fontWeight: FontWeight.w500,
              color: isSelected
                  ? Colors.white.withValues(alpha: 0.9)
                  : const Color(0xFF334155),
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
