import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../constants/app_colors.dart';
import 'dashboard.dart';
import 'registration_model.dart';
import 'package:true_chit/widgets/smooth_page_route.dart';
import 'package:true_chit/widgets/tr_text.dart';

class VerificationStepScreen extends StatelessWidget {
  final CompanyRegistrationData data;

  const VerificationStepScreen({super.key, required this.data});

  String _getInitials(String name) {
    if (name.trim().isEmpty) return 'TC';
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length == 1) {
      return parts[0].substring(0, parts[0].length >= 2 ? 2 : 1).toUpperCase();
    }
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final companyName = data.companyName.trim().isEmpty
        ? 'Sri Lakshmi Chits Pvt. Ltd.'
        : data.companyName.trim();

    final docList = [
      ...(data.certNames.isNotEmpty
          ? data.certNames
          : ['Company Registration.pdf']),
      ...(data.panNames.isNotEmpty ? data.panNames : ['Company PAN Card.pdf']),
      ...data.aadharProofNames,
      ...data.addressProofNames,
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 25.w, vertical: 15.h),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    behavior: HitTestBehavior.opaque,
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        vertical: 4.h,
                        horizontal: 2.w,
                      ),
                      child: Icon(
                        Icons.arrow_back_ios_new_rounded,
                        size: 20.sp,
                        color: const Color(0xFF172B4D),
                      ),
                    ),
                  ),
                  SizedBox(width: 14.w),
                  TrText(
                    'Company Registration',
                    style: GoogleFonts.inter(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF172B4D),
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
                child: Column(
                  children: [
                    SizedBox(height: 10.h),

                    // Big Green Checkmark
                    Image.asset(
                      'assets/login_images/tick.png',
                      width: 76.w,
                      height: 76.h,
                    ),

                    SizedBox(height: 14.h),

                    // UNDER REVIEW Pill
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 16.w,
                        vertical: 6.h,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEF3D6),
                        borderRadius: BorderRadius.circular(20.r),
                      ),
                      child: TrText(
                        'UNDER REVIEW',
                        style: GoogleFonts.inter(
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF875109),
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),

                    SizedBox(height: 15.h),

                    // Headline
                    TrText(
                      'Verification in Progress',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.inter(
                        fontSize: 24.sp,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF0F172A),
                      ),
                    ),

                    SizedBox(height: 8.h),

                    // Subtitle
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      child: TrText(
                        "We're reviewing your company details. This usually takes 2 - 3 business days.",
                        textAlign: TextAlign.center,
                        style: GoogleFonts.inter(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w400,
                          color: const Color(0xFF64748B),
                          height: 1.4,
                        ),
                      ),
                    ),

                    SizedBox(height: 24.h),

                    // Card 1: Submitted Documents
                    Container(
                      padding: EdgeInsets.all(16.w),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16.r),
                        border: Border.all(color: Color(0xE5E5E7EB)),
                        boxShadow: [
  BoxShadow(
    color: const Color(0x08000000),
    offset: const Offset(0, 1),
    blurRadius: 3,
    spreadRadius: 0,
  ),
],
                      ),
                      child: Column(
                        children: [
                          // Header
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              TrText(
                                'Submitted Documents',
                                style: GoogleFonts.inter(
                                  fontSize: 15.sp,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF0F172A),
                                ),
                              ),
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 10.w,
                                  vertical: 4.h,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE8F7EE),
                                  borderRadius: BorderRadius.circular(12.r),
                                ),
                                child: TrText(
                                  '${docList.length} Files',
                                  style: GoogleFonts.inter(
                                    fontSize: 12.sp,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFF15803D),
                                  ),
                                ),
                              ),
                            ],
                          ),

                          SizedBox(height: 14.h),

                          ...docList.map((doc) {
                            return Padding(
                              padding: EdgeInsets.only(bottom: 10.h),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.description_outlined,
                                    size: 18.sp,
                                    color: const Color(0xFF64748B),
                                  ),
                                  SizedBox(width: 10.w),
                                  Expanded(
                                    child: TrText(
                                      doc,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.inter(
                                        fontSize: 13.sp,
                                        fontWeight: FontWeight.w500,
                                        color: const Color(0xFF0F172A),
                                      ),
                                    ),
                                  ),
                                  Icon(
                                    Icons.check,
                                    size: 18.sp,
                                    color: const Color(0xFF16A34A),
                                  ),
                                ],
                              ),
                            );
                          }),
                        ],
                      ),
                    ),

                    SizedBox(height: 16.h),

                    // Card 2: Status Tracking Timeline
                    Container(
                      padding: EdgeInsets.all(16.w),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(color: Color(0xE5E5E7EB)),
                        borderRadius: BorderRadius.circular(16.r),
                        boxShadow: [
                          BoxShadow(
    color: const Color(0x08000000),
    offset: const Offset(0, 1),
    blurRadius: 3,
    spreadRadius: 0,
  ),
],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Company Header Row
                          Row(
                            children: [
                              Container(
                                width: 44.w,
                                height: 44.w,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Color(0xFF0189A5),
                                      Color(0xFF00A5C7),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(10.r),
                                ),
                                child: Center(
                                  child: TrText(
                                    _getInitials(companyName),
                                    style: GoogleFonts.inter(
                                      fontSize: 16.sp,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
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
                                      companyName,
                                      style: GoogleFonts.inter(
                                        fontSize: 15.sp,
                                        fontWeight: FontWeight.w700,
                                        color: const Color(0xFF0F172A),
                                      ),
                                    ),
                                    SizedBox(height: 2.h),
                                    TrText(
                                      'Submitted on ${_formattedCurrentDate()}',
                                      style: GoogleFonts.inter(
                                        fontSize: 12.sp,
                                        color: const Color(0xFF64748B),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),

                          SizedBox(height: 20.h),

                          // Timeline Step 1: Application submitted
                          _buildTimelineStep(
                            icon: Icons.check_circle,
                            iconColor: const Color(0xFF0189A5),
                            title: 'Application submitted',
                            subtitle: '${_formattedCurrentDate()}, 10:42 AM',
                            showLine: true,
                            isHighlighted: false,
                          ),

                          // Timeline Step 2: Document review (in progress)
                          _buildTimelineStep(
                            icon: Icons.radio_button_checked,
                            iconColor: const Color(0xFF0189A5),
                            title: 'Document review',
                            subtitle: 'In progress',
                            showLine: true,
                            isHighlighted: true,
                          ),

                          // Timeline Step 3: Approval decision (pending)
                          _buildTimelineStep(
                            icon: Icons.radio_button_unchecked,
                            iconColor: const Color(0xFFD1D5DB),
                            title: 'Approval decision',
                            subtitle: 'Pending',
                            showLine: false,
                            isHighlighted: false,
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 24.h),
                  ],
                ),
              ),
            ),

            // Bottom Buttons
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
              child: Column(
                children: [
                  // Primary: View Demo Dashboard
                  SizedBox(
                    width: double.infinity,
                    height: 44.h,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pushAndRemoveUntil(
                          context,
                          SmoothPageRoute(
                            settings: const RouteSettings(name: '/company_dashboard'),
                            builder: (context) =>
                                CompanyDashboardScreen(registrationData: data),
                          ),
                          (route) => false,
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryBlue,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(25.r),
                        ),
                      ),
                      child: TrText(
                        'View Demo Dashboard',
                        style: GoogleFonts.inter(
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),

   
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimelineStep({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required bool showLine,
    required bool isHighlighted,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Left Column: Circle icon + vertical connector
        Column(
          children: [
            Icon(icon, size: 22.sp, color: iconColor),
            if (showLine)
              Container(
                width: 1.5.w,
                height: 38.h,
                color: const Color(0xFF01A0C1),
              ),
          ],
        ),
        SizedBox(width: 12.w),
        // Right: Content
        Expanded(
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: isHighlighted ? 12.w : 0,
              vertical: isHighlighted ? 8.h : 2.h,
            ),
            decoration: isHighlighted
                ? BoxDecoration(
                    color: const Color(0xFFE6F9F9),
                    borderRadius: BorderRadius.circular(8.r),
                  )
                : null,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TrText(
                  title,
                  style: GoogleFonts.inter(
                    fontSize: 13.5.sp,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF0F172A),
                  ),
                ),
                SizedBox(height: 2.h),
                TrText(
                  subtitle,
                  style: GoogleFonts.inter(
                    fontSize: 12.sp,
                    color: const Color(0xFF64748B),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  String _formattedCurrentDate() {
    final now = DateTime.now();
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${now.day} ${months[now.month - 1]} ${now.year}';
  }
}
