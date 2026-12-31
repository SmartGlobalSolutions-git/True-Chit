import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../join_chit/joinchit_screens/notifications_screen.dart';
import 'package:true_chit/widgets/smooth_page_route.dart';
import 'package:true_chit/widgets/tr_text.dart';

class AddGroupHeaderStepper extends StatelessWidget {
  final int currentStep; // 1, 2, 3, or 4
  final String title;
  final String subtitle;
  final VoidCallback? onBack;

  const AddGroupHeaderStepper({
    super.key,
    required this.currentStep,
    required this.title,
    required this.subtitle,
    this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. Top App Bar
        SafeArea(
          bottom: false,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            child: Row(
              children: [
                IconButton(
                  onPressed: onBack ?? () => Navigator.pop(context),
                  icon: Icon(
                    Icons.arrow_back_ios_new_rounded,
                    size: 20.sp,
                    color: const Color(0xFF172B4D),
                  ),
                  splashRadius: 22.r,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: TrText(
                    'Add New Group',
                    style: GoogleFonts.inter(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF172B4D),
                    ),
                  ),
                ),
                // Phone Call Icon
                IconButton(
                  onPressed: () {},
                  icon: Icon(
                    Icons.phone_outlined,
                    size: 22.sp,
                    color: const Color(0xFF15468D),
                  ),
                  splashRadius: 22.r,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
                SizedBox(width: 14.w),
                // Notification Bell button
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
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
          ),
        ),

        const Divider(height: 1, color: Color(0xFFF1F5F9)),
        SizedBox(height: 14.h),

        // 2. 4-Step Stepper Circles & Lines
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          child: Column(
            children: [
              Row(
                children: [
                  _buildStepCircle(1),
                  Expanded(child: _buildConnectorLine(1)),
                  _buildStepCircle(2),
                  Expanded(child: _buildConnectorLine(2)),
                  _buildStepCircle(3),
                  Expanded(child: _buildConnectorLine(3)),
                  _buildStepCircle(4),
                ],
              ),
              SizedBox(height: 8.h),
              // Step Labels
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildStepLabel(1, 'Scheme'),
                  _buildStepLabel(2, 'Schedule'),
                  _buildStepLabel(3, 'PSO & FD'),
                  _buildStepLabel(4, 'Overview'),
                ],
              ),
            ],
          ),
        ),

        SizedBox(height: 20.h),

        // 3. Section Title & Subtitle
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TrText(
                title,
                style: GoogleFonts.inter(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF0F172A),
                ),
              ),
              SizedBox(height: 4.h),
              TrText(
                subtitle,
                style: GoogleFonts.inter(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w400,
                  color: const Color(0xFF64748B),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStepCircle(int step) {
    final isDone = currentStep > step;
    final isActive = currentStep == step;

    return Container(
      width: 32.w,
      height: 32.w,
      decoration: BoxDecoration(
        color: (isActive || isDone)
            ? const Color(0xFF15468D)
            : const Color(0xFFF8FAFC),
        shape: BoxShape.circle,
        border: Border.all(
          color: (isActive || isDone)
              ? const Color(0xFF15468D)
              : const Color(0xFFCBD5E1),
          width: 1,
        ),
      ),
      child: Center(
        child: TrText(
          '$step',
          style: GoogleFonts.inter(
            fontSize: 13.sp,
            fontWeight: FontWeight.w700,
            color: (isActive || isDone)
                ? Colors.white
                : const Color(0xFF94A3B8),
          ),
        ),
      ),
    );
  }

  Widget _buildConnectorLine(int step) {
    final isPassed = currentStep > step;
    return Container(
      height: 2.h,
      color: isPassed ? const Color(0xFF15468D) : const Color(0xFFE2E8F0),
    );
  }

  Widget _buildStepLabel(int step, String label) {
    final isActive = currentStep == step;
    final isPassed = currentStep > step;

    return Expanded(
      child: TrText(
        label,
        textAlign: TextAlign.center,
        style: GoogleFonts.inter(
          fontSize: 10.5.sp,
          fontWeight: (isActive || isPassed) ? FontWeight.w700 : FontWeight.w500,
          color: (isActive || isPassed)
              ? const Color(0xFF15468D)
              : const Color(0xFF94A3B8),
        ),
      ),
    );
  }
}
