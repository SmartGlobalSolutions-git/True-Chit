import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:true_chit/widgets/tr_text.dart';

class RegistrationHeaderStepper extends StatelessWidget {
  final int currentStep; // 1, 2, 3, 4
  final VoidCallback? onBack;

  const RegistrationHeaderStepper({
    super.key,
    required this.currentStep,
    this.onBack,
  });

  static const LinearGradient stepGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF006579), Color(0xFF00BADF)],
  );

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Top App Bar: Back button and Title
        SafeArea(
          bottom: false,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 25.w, vertical: 15.h),
            child: Row(
              children: [
                GestureDetector(
                  onTap: onBack ?? () => Navigator.pop(context),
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
        ),

        SizedBox(height: 20.h),

        // 4-Step Stepper Bar
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 30.w),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildStepItem(1, 'Company Details'),
              _buildConnector(1),
              _buildStepItem(2, 'Contact & Address'),
              _buildConnector(2),
              _buildStepItem(3, 'Owner & Documents'),
              _buildConnector(3),
              _buildStepItem(4, 'Review & Submit'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStepItem(int stepNumber, String title) {
    final bool isActive = currentStep >= stepNumber;

    return Expanded(
      flex: 3,
      child: Column(
        children: [
          // Step Circle
          Container(
            width: 30.w,
            height: 30.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: isActive ? stepGradient : null,
              color: isActive ? null : Colors.white,
              border: isActive
                  ? null
                  : Border.all(color: const Color(0xFFCAD5E2), width: 1.5),
            ),
            child: Center(
              child: TrText(
                '$stepNumber',
                style: GoogleFonts.inter(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: isActive ? Colors.white : const Color(0xFF64748B),
                ),
              ),
            ),
          ),
          SizedBox(height: 10.h),
          // Step Label
          TrText(
            title,
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              fontSize: 10.sp,
              fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
              color: isActive
                  ? const Color(0xFF006579)
                  : const Color(0xFF64748B),
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConnector(int stepIndex) {
    final bool isActive = currentStep > stepIndex;

    return Expanded(
      flex: 3,
      child: Padding(
        padding: EdgeInsets.only(top: 15.h),
        child: Container(
          height: 1.h,
          color: isActive ? const Color(0xFF006579) : const Color(0xFFE2E8F0),
        ),
      ),
    );
  }
}
