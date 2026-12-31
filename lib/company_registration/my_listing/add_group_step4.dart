import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:true_chit/widgets/smooth_page_route.dart';
import '../../constants/app_colors.dart';
import '../../services/add_chit_api.dart';
import 'add_group_step1.dart';
import 'add_group_step2.dart';
import 'add_group_step3.dart';
import 'add_group_stepper.dart';
import 'chit_group_model.dart';
import 'my_listing_screen.dart';
import 'package:true_chit/widgets/tr_text.dart';

class AddGroupStep4Screen extends StatefulWidget {
  final ChitGroupModel model;

  const AddGroupStep4Screen({super.key, required this.model});

  @override
  State<AddGroupStep4Screen> createState() => _AddGroupStep4ScreenState();
}

class _AddGroupStep4ScreenState extends State<AddGroupStep4Screen> {
  bool _isPublishing = false;

  Future<void> _onPublish() async {
    setState(() {
      _isPublishing = true;
    });

    try {
      final res = await AddChitApi.createChit(widget.model);
      if (!mounted) return;

      final isError = res['error'] == true ||
          res['error']?.toString().toLowerCase() == 'true' ||
          res['status']?.toString().toLowerCase() == 'error';

      if (isError) {
        final msg = (res['error_msg'] ??
                res['message'] ??
                'Failed to create chit scheme')
            .toString();
        setState(() {
          _isPublishing = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: TrText(msg),
            backgroundColor: const Color(0xFFEF4444),
          ),
        );
        return;
      }

      final successMsg = (res['error_msg'] ??
              res['message'] ??
              'Scheme "${widget.model.schemeName}" published successfully!')
          .toString();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: TrText(successMsg),
          backgroundColor: const Color(0xFF16A34A),
        ),
      );

      Navigator.pushAndRemoveUntil(
        context,
        SmoothPageRoute(
          builder: (context) => MyListingScreen(newChit: widget.model),
        ),
        (route) => route.isFirst,
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isPublishing = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: TrText(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: const Color(0xFFEF4444),
        ),
      );
    }
  }

  String _valOrDash(String value, {String prefix = ''}) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return '-';
    return '$prefix$trimmed';
  }

  @override
  Widget build(BuildContext context) {
    final m = widget.model;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                physics: const ClampingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header & Stepper
                    const AddGroupHeaderStepper(
                      currentStep: 4,
                      title: 'Overview',
                      subtitle:
                          'Verify your information, preview the listing, and publish.',
                    ),

                    SizedBox(height: 16.h),

                    // Card 1: Scheme Details
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      child: _buildReviewCard(
                        icon: Icons.inventory_2_outlined,
                        title: 'Scheme Details',
                        onEdit: () {
                          Navigator.push(
                            context,
                            SmoothPageRoute(
                              builder: (context) =>
                                  AddGroupStep1Screen(model: m),
                            ),
                          );
                        },
                        items: [
                          _ReviewRow(
                            label: 'Scheme Name',
                            value: _valOrDash(m.schemeName),
                          ),
                          _ReviewRow(
                            label: 'Chit Type',
                            value: _valOrDash(m.chitType),
                          ),
                          _ReviewRow(
                            label: 'Group Name / ID',
                            value: _valOrDash(m.groupId),
                          ),
                          _ReviewRow(
                            label: 'Branch',
                            value: _valOrDash(m.branch),
                          ),
                          _ReviewRow(
                            label: 'Chit Value',
                            value: _valOrDash(m.targetAmount, prefix: ''),
                          ),
                          _ReviewRow(
                            label: 'Due Amount',
                            value:
                                _valOrDash(m.monthlySubscription, prefix: ''),
                          ),
                          _ReviewRow(
                            label: 'Maximum Bid',
                            value: _valOrDash(m.maximumBid, prefix: ''),
                          ),
                          if (m.dividendInfo.trim().isNotEmpty)
                            _ReviewRow(
                              label: 'Dividend Information',
                              value: m.dividendInfo.trim(),
                            ),
                        ],
                      ),
                    ),

                    SizedBox(height: 16.h),

                    // Card 2: Group & Schedule
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      child: _buildReviewCard(
                        icon: Icons.groups_outlined,
                        title: 'Group & Schedule',
                        onEdit: () {
                          Navigator.push(
                            context,
                            SmoothPageRoute(
                              builder: (context) =>
                                  AddGroupStep2Screen(model: m),
                            ),
                          );
                        },
                        items: [
                          _ReviewRow(
                            label: 'Total Subscribers',
                            value: _valOrDash(m.totalMembers),
                          ),
                          _ReviewRow(
                            label: 'Available Vacancies',
                            value: _valOrDash(m.availableVacancies),
                          ),
                          _ReviewRow(
                            label: 'Duration',
                            value: m.durationDigits.isNotEmpty
                                ? '${m.durationDigits} Months'
                                : '-',
                          ),
                          _ReviewRow(
                            label: 'Installment Type',
                            value: _valOrDash(m.frequency),
                          ),
                          _ReviewRow(
                            label: 'Start Date',
                            value: _valOrDash(m.startDate),
                          ),
                          _ReviewRow(
                            label: 'Description',
                            value: _valOrDash(m.description),
                          ),
                          _ReviewRow(
                            label: 'Terms & Conditions',
                            value: _valOrDash(m.termsAndConditions),
                          ),
                          _ReviewRow(
                            label: 'Contact Information',
                            value: _valOrDash(m.contactInfo),
                          ),
                          _ReviewRow(
                            label: 'Tariff Image',
                            value: (m.tariffChartName != null &&
                                    m.tariffChartName!.trim().isNotEmpty)
                                ? m.tariffChartName!.trim()
                                : '-',
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 16.h),

                    // Card 3: PSO, Agreement & FD Details
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      child: _buildReviewCard(
                        icon: Icons.gavel_outlined,
                        title: 'PSO, Agreement & FD',
                        onEdit: () {
                          Navigator.push(
                            context,
                            SmoothPageRoute(
                              builder: (context) =>
                                  AddGroupStep3Screen(model: m),
                            ),
                          );
                        },
                        items: [
                          _ReviewRow(
                            label: 'PSO Date',
                            value: _valOrDash(m.psoDate),
                          ),
                          _ReviewRow(
                            label: 'PSO Number',
                            value: _valOrDash(m.psoNo),
                          ),
                          _ReviewRow(
                            label: 'Agreement Date',
                            value: _valOrDash(m.agrDate),
                          ),
                          _ReviewRow(
                            label: 'Agreement Number',
                            value: _valOrDash(m.agrNum),
                          ),
                          _ReviewRow(
                            label: 'FD Date',
                            value: _valOrDash(m.fdDate),
                          ),
                          _ReviewRow(
                            label: 'FD Number',
                            value: _valOrDash(m.fdNo),
                          ),
                          _ReviewRow(
                            label: 'FD Maturity Date',
                            value: _valOrDash(m.fdMaturity),
                          ),
                          _ReviewRow(
                            label: 'FD Amount',
                            value: _valOrDash(m.fdAmount, prefix: ''),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 16.h),

                    // Important Note Card
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      child: Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(14.r),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFFBEB),
                          borderRadius: BorderRadius.circular(12.r),
                          border: Border.all(
                            color: const Color(0xFFFDE68A),
                            width: 1.2,
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.error_outline_rounded,
                              size: 22.sp,
                              color: const Color(0xFFD97706),
                            ),
                            SizedBox(width: 10.w),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  TrText(
                                    'Important Note',
                                    style: GoogleFonts.inter(
                                      fontSize: 13.5.sp,
                                      fontWeight: FontWeight.w700,
                                      color: const Color(0xFF92400E),
                                    ),
                                  ),
                                  SizedBox(height: 4.h),
                                  TrText(
                                    'Please verify all details before publishing. Once published, changes may be limited as per platform policy.',
                                    style: GoogleFonts.inter(
                                      fontSize: 12.sp,
                                      color: const Color(0xFF92400E),
                                      height: 1.35,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    SizedBox(height: 24.h),
                  ],
                ),
              ),
            ),

            // Bottom Navigation Bar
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
              child: Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 48.h,
                      child: OutlinedButton(
                        onPressed:
                            _isPublishing ? null : () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(
                              color: Color(0xFF15468D), width: 1.2),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24.r),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.arrow_back_ios_new_rounded,
                              size: 15.sp,
                              color: const Color(0xFF15468D),
                            ),
                            SizedBox(width: 6.w),
                            TrText(
                              'Previous',
                              style: GoogleFonts.inter(
                                fontSize: 14.5.sp,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF15468D),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 14.w),
                  Expanded(
                    child: SizedBox(
                      height: 48.h,
                      child: ElevatedButton(
                        onPressed: _isPublishing ? null : _onPublish,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryBlue,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24.r),
                          ),
                        ),
                        child: _isPublishing
                            ? SizedBox(
                                width: 22.w,
                                height: 22.w,
                                child: const CircularProgressIndicator(
                                  strokeWidth: 2.2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.white),
                                ),
                              )
                            : Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  TrText(
                                    'Publish',
                                    style: GoogleFonts.inter(
                                      fontSize: 14.5.sp,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  SizedBox(width: 6.w),
                                  Icon(
                                    Icons.send_rounded,
                                    size: 16.sp,
                                    color: Colors.white,
                                  ),
                                ],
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

  Widget _buildReviewCard({
    required IconData icon,
    required String title,
    required VoidCallback onEdit,
    required List<_ReviewRow> items,
  }) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x06000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(icon, size: 20.sp, color: const Color(0xFF15468D)),
                  SizedBox(width: 8.w),
                  TrText(
                    title,
                    style: GoogleFonts.inter(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF15468D),
                    ),
                  ),
                ],
              ),
              OutlinedButton.icon(
                onPressed: onEdit,
                icon: Icon(
                  Icons.edit_outlined,
                  size: 14.sp,
                  color: const Color(0xFF15468D),
                ),
                label: TrText(
                  'Edit',
                  style: GoogleFonts.inter(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF15468D),
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Color(0xFF15468D), width: 1),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  padding:
                      EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
            ],
          ),
          SizedBox(height: 14.h),
          ...items.map((it) => Padding(
                padding: EdgeInsets.only(bottom: 10.h),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TrText(
                      it.label,
                      style: GoogleFonts.inter(
                        fontSize: 13.sp,
                        color: const Color(0xFF64748B),
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Flexible(
                      child: TrText(
                        it.value,
                        textAlign: TextAlign.end,
                        style: GoogleFonts.inter(
                          fontSize: 13.sp,
                          color: const Color(0xFF0F172A),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }
}

class _ReviewRow {
  final String label;
  final String value;

  _ReviewRow({required this.label, required this.value});
}
