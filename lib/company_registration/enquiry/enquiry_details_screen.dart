import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../constants/app_colors.dart';
import '../../join_chit/joinchit_screens/notifications_screen.dart';
import '../../services/version_api.dart';
import 'enquiry_model.dart';
import 'package:true_chit/widgets/smooth_page_route.dart';
import 'package:true_chit/widgets/tr_text.dart';

class EnquiryDetailsScreen extends StatelessWidget {
  final EnquiryModel enquiry;

  const EnquiryDetailsScreen({super.key, required this.enquiry});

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
          'Lead Details',
          style: GoogleFonts.inter(
            fontSize: 18.sp,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF172B4D),
          ),
        ),
        centerTitle: false,
        actions: [
          IconButton(
            onPressed: () {},
            icon: Icon(
              Icons.phone_outlined,
              size: 22.sp,
              color: const Color(0xFF15468D),
            ),
            splashRadius: 22.r,
          ),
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
            SizedBox(height: 10.h),

            Expanded(
              child: SingleChildScrollView(
                physics: const ClampingScrollPhysics(),
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
                child: Column(
                  children: [
                    // Card 1: Customer Profile Header Card
                    _buildProfileHeaderCard(),

                    SizedBox(height: 20.h),

                    // Card 2: Enquiry Information
                    _buildEnquiryInfoCard(),

                    if (enquiry.customerMessage.trim().isNotEmpty) ...[
                      SizedBox(height: 16.h),
                      // Card 3: Customer Message
                      _buildCustomerMessageCard(),
                    ],

                    SizedBox(height: 20.h),
                  ],
                ),
              ),
            ),

            // Bottom Call Customer Button
            Container(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
              decoration: const BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Color(0x0A000000),
                    blurRadius: 8,
                    offset: Offset(0, -3),
                  ),
                ],
              ),
              child: SizedBox(
                width: double.infinity,
                height: 50.h,
                child: ElevatedButton.icon(
                  onPressed: () {
                    final mobile = enquiry.mobileNumber.trim();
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
                  icon: Icon(Icons.phone, size: 18.sp, color: Colors.white),
                  label: TrText(
                    'Call Customer',
                    style: GoogleFonts.inter(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryBlue,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25.r),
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

  Widget _buildProfileHeaderCard() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
  BoxShadow(
    color: Color(0x0A0F172A),
    offset: Offset(0, 1.77),
    blurRadius: 5.31,
    spreadRadius: -0.89,
  ),
  BoxShadow(
    color: Color(0x0F0F172A),
    offset: Offset(0, 3.54),
    blurRadius: 14.17,
    spreadRadius: -1.77,
  ),
],
      ),
      child: Row(
        children: [
          // Green Square Avatar
          Container(
            width: 56.w,
            height: 56.w,
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [Color(0xFF034B3E), Color(0xFF139618)]),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Center(
              child: TrText(
                enquiry.initials,
                style: GoogleFonts.inter(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          SizedBox(width: 14.w),
          // Name and Location
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TrText(
                  enquiry.name,
                  style: GoogleFonts.inter(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF0F172A),
                  ),
                ),
                SizedBox(height: 4.h),
                Row(
                  children: [
                    Icon(
                      Icons.location_on,
                      size: 15.sp,
                      color: const Color(0xFFF59E0B),
                    ),
                    SizedBox(width: 4.w),
                    Flexible(
                      child: TrText(
                        enquiry.location,
                        style: GoogleFonts.inter(
                          fontSize: 13.sp,
                          color: const Color(0xFF64748B),
                          fontWeight: FontWeight.w500,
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
    );
  }

  Widget _buildEnquiryInfoCard() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
  BoxShadow(
    color: Color(0x0A0F172A),
    offset: Offset(0, 2),
    blurRadius: 6,
    spreadRadius: -1,
  ),
  BoxShadow(
    color: Color(0x0F0F172A),
    offset: Offset(0, 4),
    blurRadius: 16,
    spreadRadius: -2,
  ),
],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          // Mint Header
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
            color: const Color(0xFFDEF0EA),
            child: Row(
              children: [
                Image.asset('assets/company_reg/grey_note.png', height: 20.h, width: 20.w, color: Color(0xFF034D40),),
                SizedBox(width: 8.w),
                TrText(
                  'Enquiry Information',
                  style: GoogleFonts.inter(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF1E293B),
                  ),
                ),
              ],
            ),
          ),

          // Items List
          Padding(
            padding: EdgeInsets.all(16.r),
            child: Column(
              children: [
                _buildInfoRow(
                  icon: Icons.phone_outlined,
                  label: 'Mobile Number',
                  value: enquiry.mobileNumber.isNotEmpty
                      ? enquiry.mobileNumber
                      : enquiry.maskedMobileNumber,
                ),
                Divider(height: 24.h, color: const Color(0xFFF1F5F9)),
                _buildInfoRow(
                  icon: Icons.calendar_today_outlined,
                  label: 'Enquiry Date',
                  value: enquiry.enquiryDate.isNotEmpty
                      ? enquiry.enquiryDate
                      : '-',
                ),
                Divider(height: 24.h, color: const Color(0xFFF1F5F9)),
                _buildInfoRow(
                  icon: Icons.layers_outlined,
                  label: 'Interested Scheme',
                  value: enquiry.schemeEnquired.isNotEmpty
                      ? enquiry.schemeEnquired
                      : '-',
                ),
                Divider(height: 24.h, color: const Color(0xFFF1F5F9)),
                _buildInfoRow(
                  icon: Icons.people_alt_outlined,
                  label: 'Group ID',
                  value: enquiry.groupId.isNotEmpty ? enquiry.groupId : '-',
                ),
                if (enquiry.branch.isNotEmpty) ...[
                  Divider(height: 24.h, color: const Color(0xFFF1F5F9)),
                  _buildInfoRow(
                    icon: Icons.account_balance_outlined,
                    label: 'Branch',
                    value: enquiry.branch,
                  ),
                ],
                if (enquiry.chitValue.isNotEmpty && enquiry.chitValue != '-') ...[
                  Divider(height: 24.h, color: const Color(0xFFF1F5F9)),
                  _buildInfoRow(
                    icon: Icons.currency_rupee_rounded,
                    label: 'Chit Value',
                    value: enquiry.chitValue,
                  ),
                ],
                if (enquiry.dueAmount.isNotEmpty && enquiry.dueAmount != '-') ...[
                  Divider(height: 24.h, color: const Color(0xFFF1F5F9)),
                  _buildInfoRow(
                    icon: Icons.payments_outlined,
                    label: 'Due Amount',
                    value: enquiry.dueAmount,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Container(
          width: 36.w,
          height: 36.w,
          decoration: BoxDecoration(
            color: const Color(0xFFEBF7F3),
            borderRadius: BorderRadius.circular(10.r),
          ),
          child: Icon(
            icon,
            size: 18.sp,
            color: const Color(0xFF15803D),
          ),
        ),
        SizedBox(width: 12.w),
        TrText(
          label,
          style: GoogleFonts.inter(
            fontSize: 13.5.sp,
            color: const Color(0xFF64748B),
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(width: 12.w),
        Flexible(
          child: TrText(
            value,
            textAlign: TextAlign.right,
            style: GoogleFonts.inter(
              fontSize: 14.sp,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF0F172A),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCustomerMessageCard() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
       boxShadow: [
  BoxShadow(
    color: Color(0x0A0F172A),
    offset: Offset(0, 2),
    blurRadius: 6,
    spreadRadius: -1,
  ),
  BoxShadow(
    color: Color(0x0F0F172A),
    offset: Offset(0, 4),
    blurRadius: 16,
    spreadRadius: -2,
  ),
],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Peach / Cream Header
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
            color: const Color(0xFFFCF3E8),
            child: Row(
              children: [
                Icon(
                  Icons.chat_bubble_outline_rounded,
                  size: 20.sp,
                  color: const Color(0xFFD97706),
                ),
                SizedBox(width: 8.w),
                TrText(
                  'Customer Message',
                  style: GoogleFonts.inter(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF1E293B),
                  ),
                ),
              ],
            ),
          ),

          // Message Quote Box
          Padding(
            padding: EdgeInsets.all(16.r),
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.all(14.r),
              decoration: BoxDecoration(
                color: const Color(0xFFF4F7F6),
                borderRadius: BorderRadius.circular(12.r),
                
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TrText(
                    '',
                    style: GoogleFonts.inter(
                      fontSize: 22.sp,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF009688),
                    ),
                  ),
                  SizedBox(width: 6.w),
                  Expanded(
                    child: TrText(
                      enquiry.customerMessage,
                      style: GoogleFonts.inter(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF334155),
                        height: 1.45,
                      ),
                    ),
                  ),
                  SizedBox(width: 6.w),
                  TrText(
                    '',
                    style: GoogleFonts.inter(
                      fontSize: 22.sp,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF009688),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
