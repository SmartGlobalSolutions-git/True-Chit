import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../constants/app_colors.dart';
import 'add_group_step2.dart';
import 'add_group_stepper.dart';
import 'chit_group_model.dart';
import 'package:true_chit/widgets/smooth_page_route.dart';
import 'package:true_chit/widgets/tr_text.dart';

class AddGroupStep1Screen extends StatefulWidget {
  final ChitGroupModel? model;

  const AddGroupStep1Screen({super.key, this.model});

  @override
  State<AddGroupStep1Screen> createState() => _AddGroupStep1ScreenState();
}

class _AddGroupStep1ScreenState extends State<AddGroupStep1Screen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _schemeNameController;
  late TextEditingController _groupIdController;
  late TextEditingController _branchController;
  late TextEditingController _targetAmountController;
  late TextEditingController _monthlySubscriptionController;
  late TextEditingController _maximumBidController;
  late TextEditingController _dividendInfoController;

  String _selectedChitType = 'Monthly';
  final List<String> _chitTypes = [
    'Monthly',
    'Weekly',
    'Bi-Weekly',
    'Daily',
  ];

  @override
  void initState() {
    super.initState();
    final m = widget.model;
    _schemeNameController = TextEditingController(text: m?.schemeName ?? '');
    _groupIdController = TextEditingController(text: m?.groupId ?? '');
    _branchController = TextEditingController(text: m?.branch ?? '');
    _targetAmountController = TextEditingController(text: m?.targetAmount ?? '');
    _monthlySubscriptionController =
        TextEditingController(text: m?.monthlySubscription ?? '');
    _maximumBidController = TextEditingController(text: m?.maximumBid ?? '');
    _dividendInfoController = TextEditingController(text: m?.dividendInfo ?? '');
    if (m?.chitType != null &&
        m!.chitType.isNotEmpty &&
        _chitTypes.contains(m.chitType)) {
      _selectedChitType = m.chitType;
    }
  }

  @override
  void dispose() {
    _schemeNameController.dispose();
    _groupIdController.dispose();
    _branchController.dispose();
    _targetAmountController.dispose();
    _monthlySubscriptionController.dispose();
    _maximumBidController.dispose();
    _dividendInfoController.dispose();
    super.dispose();
  }

  void _onNext() {
    if (_formKey.currentState?.validate() ?? false) {
      final updatedModel = (widget.model ?? ChitGroupModel()).copyWith(
        schemeName: _schemeNameController.text.trim(),
        chitType: _selectedChitType,
        groupId: _groupIdController.text.trim(),
        branch: _branchController.text.trim(),
        targetAmount: _targetAmountController.text.trim(),
        monthlySubscription: _monthlySubscriptionController.text.trim(),
        maximumBid: _maximumBidController.text.trim(),
        dividendInfo: _dividendInfoController.text.trim(),
      );

      Navigator.push(
        context,
        SmoothPageRoute(
          builder: (context) => AddGroupStep2Screen(model: updatedModel),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                physics: const ClampingScrollPhysics(),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header & Stepper
                      const AddGroupHeaderStepper(
                        currentStep: 1,
                        title: 'Scheme Details',
                        subtitle:
                            'Add basic and financial information of your chit scheme.',
                      ),

                      SizedBox(height: 16.h),

                      // Card 1: Basic Information
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.w),
                        child: _buildCardContainer(
                          icon: Icons.info_outline,
                          title: 'Basic Information',
                          children: [
                            _buildLabel('Scheme Name', isRequired: true),
                            SizedBox(height: 6.h),
                            _buildTextField(
                              controller: _schemeNameController,
                              hintText: 'e.g., Gold Chit 5 Lakh',
                              validator: (v) => (v == null || v.trim().isEmpty)
                                  ? 'Please enter scheme name'
                                  : null,
                            ),
                            SizedBox(height: 16.h),
                            _buildLabel('Chit Type', isRequired: true),
                            SizedBox(height: 6.h),
                            _buildChitTypeDropdown(),
                            SizedBox(height: 16.h),
                            _buildLabel('Group Name / ID', isRequired: true),
                            SizedBox(height: 6.h),
                            _buildTextField(
                              controller: _groupIdController,
                              hintText: 'e.g., GC-01',
                              validator: (v) => (v == null || v.trim().isEmpty)
                                  ? 'Please enter group name or ID'
                                  : null,
                            ),
                            SizedBox(height: 16.h),
                            _buildLabel('Branch', isRequired: true),
                            SizedBox(height: 6.h),
                            _buildTextField(
                              controller: _branchController,
                              hintText: 'e.g., Coimbatore',
                              validator: (v) => (v == null || v.trim().isEmpty)
                                  ? 'Please enter branch'
                                  : null,
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: 16.h),

                      // Card 2: Financial Information
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.w),
                        child: _buildCardContainer(
                          icon: Icons.account_balance_wallet_outlined,
                          title: 'Financial Information',
                          children: [
                            _buildLabel('Target Amount', isRequired: true),
                            SizedBox(height: 6.h),
                            _buildTextField(
                              controller: _targetAmountController,
                              hintText: 'e.g., 500000',
                              prefixText: '',
                              keyboardType: TextInputType.number,
                              validator: (v) => (v == null || v.trim().isEmpty)
                                  ? 'Please enter chit value'
                                  : null,
                            ),
                            SizedBox(height: 16.h),
                            _buildLabel('Monthly Subscription',
                                isRequired: true),
                            SizedBox(height: 6.h),
                            _buildTextField(
                              controller: _monthlySubscriptionController,
                              hintText: 'e.g., 10000',
                              prefixText: '',
                              keyboardType: TextInputType.number,
                              validator: (v) => (v == null || v.trim().isEmpty)
                                  ? 'Please enter due amount'
                                  : null,
                            ),
                            SizedBox(height: 16.h),
                            _buildLabel('Maximum Bid', isRequired: true),
                            SizedBox(height: 6.h),
                            _buildTextField(
                              controller: _maximumBidController,
                              hintText: 'e.g., 100000',
                              prefixText: '',
                              keyboardType: TextInputType.number,
                              validator: (v) => (v == null || v.trim().isEmpty)
                                  ? 'Please enter maximum bid'
                                  : null,
                            ),
                            SizedBox(height: 16.h),
                            Row(
                              children: [
                                _buildLabel('Dividend Information',
                                    isRequired: false),
                                SizedBox(width: 4.w),
                                Icon(
                                  Icons.info_outline,
                                  size: 15.sp,
                                  color: const Color(0xFF64748B),
                                ),
                              ],
                            ),
                            SizedBox(height: 6.h),
                            _buildTextField(
                              controller: _dividendInfoController,
                              hintText:
                                  'e.g., 2% of bid amount / As per group rules',
                              maxLines: 3,
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: 24.h),
                    ],
                  ),
                ),
              ),
            ),

            // Bottom Next Button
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
                child: ElevatedButton(
                  onPressed: _onNext,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryBlue,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25.r),
                    ),
                  ),
                  child: TrText(
                    'Next',
                    style: GoogleFonts.inter(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w600,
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

  Widget _buildCardContainer({
    required IconData icon,
    required String title,
    required List<Widget> children,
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
          SizedBox(height: 16.h),
          ...children,
        ],
      ),
    );
  }

  Widget _buildLabel(String text, {required bool isRequired}) {
    return RichText(
      text: TextSpan(
        text: context.tr(text),
        style: GoogleFonts.inter(
          fontSize: 13.sp,
          fontWeight: FontWeight.w600,
          color: const Color(0xFF0F172A),
        ),
        children: isRequired
            ? [
                TextSpan(
                  text: ' *',
                  style: GoogleFonts.inter(
                    color: const Color(0xFFEF4444),
                    fontWeight: FontWeight.w600,
                  ),
                )
              ]
            : null,
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    String? prefixText,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      style: GoogleFonts.inter(
        fontSize: 14.sp,
        fontWeight: FontWeight.w500,
        color: const Color(0xFF0F172A),
      ),
      validator: validator,
      decoration: InputDecoration(
        hintText: context.tr(hintText),
        prefixText: prefixText,
        prefixStyle: GoogleFonts.inter(
          fontSize: 14.sp,
          fontWeight: FontWeight.w600,
          color: const Color(0xFF0F172A),
        ),
        hintStyle: GoogleFonts.inter(
          fontSize: 13.5.sp,
          fontWeight: FontWeight.w400,
          color: const Color(0xFF94A3B8),
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: EdgeInsets.symmetric(
          horizontal: 14.w,
          vertical: maxLines > 1 ? 12.h : 14.h,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10.r),
          borderSide: const BorderSide(color: Color(0xFFCBD5E1), width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10.r),
          borderSide: const BorderSide(color: Color(0xFF15468D), width: 1),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10.r),
          borderSide: const BorderSide(color: Color(0xFFBE000C), width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10.r),
          borderSide: const BorderSide(color: Color(0xFFBE000C), width: 1),
        ),
      ),
    );
  }

  Widget _buildChitTypeDropdown() {
    return DropdownButtonFormField<String>(
      isExpanded: true,
      initialValue: _selectedChitType,
      decoration: InputDecoration(
        hintText: 'Select Chit Type',
        hintStyle: GoogleFonts.inter(
          fontSize: 13.5.sp,
          color: const Color(0xFF94A3B8),
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10.r),
          borderSide: const BorderSide(color: Color(0xFFCBD5E1), width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10.r),
          borderSide: const BorderSide(color: Color(0xFF15468D), width: 1),
        ),
      ),
      items: _chitTypes
          .map((t) => DropdownMenuItem(
                value: t,
                child: TrText(
                  t,
                  style: GoogleFonts.inter(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF0F172A),
                  ),
                ),
              ))
          .toList(),
      onChanged: (val) {
        if (val != null) {
          setState(() {
            _selectedChitType = val;
          });
        }
      },
    );
  }
}
