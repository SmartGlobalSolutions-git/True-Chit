import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:true_chit/widgets/smooth_page_route.dart';
import '../../services/add_chit_api.dart';
import 'join_chit_home_screen.dart';
import 'package:true_chit/widgets/tr_text.dart';

// Entry point: directly opens Your Enquiry Details (coin deduction commented out for now)
void startEnquiryCoinFlow(BuildContext context, {String chitId = ''}) {
  // showModalBottomSheet(
  //   context: context,
  //   backgroundColor: Colors.transparent,
  //   isScrollControlled: true,
  //   builder: (ctx1) {
  //     return _UseCoinSheet(
  //       onConfirm: () {
  //         Navigator.pop(ctx1);
  //         _showCoinDeductedSheet(context);
  //       },
  //     );
  //   },
  // );
  _showEnquiryDetailsSheet(context, chitId: chitId);
}

// 1. Sheet 1: "Use 1 Connection Coin?"
// ignore: unused_element
class _UseCoinSheet extends StatelessWidget {
  final VoidCallback onConfirm;

  const _UseCoinSheet({required this.onConfirm});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(28.r),
          topRight: Radius.circular(28.r),
        ),
      ),
      padding: EdgeInsets.fromLTRB(20.w, 14.h, 20.w, 24.h),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
          Container(
            width: 44.w,
            height: 4.h,
            decoration: BoxDecoration(
              color: const Color(0xFFCBD5E1),
              borderRadius: BorderRadius.circular(2.r),
            ),
          ),
          SizedBox(height: 20.h),

          // Coin Image
          Image.asset(
            'assets/subscription_images/coin.png',
            width: 88.w,
            height: 88.w,
            fit: BoxFit.contain,
          ),

          SizedBox(height: 20.h),

          // Title
          TrText(
            'Use 1 Connection Coin?',
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              fontSize: 20.sp,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF0B2E63),
              height: 31.74 / 20,
              letterSpacing: -0.58,
            ),
          ),

          SizedBox(height: 8.h),

          // Subtitle
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 25.w),
            child: TrText(
              '1 coin will be deducted from your wallet to connect with this service partner.',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 12.5.sp,
                fontWeight: FontWeight.w400,
                color: const Color(0xFF6D7F99),
                height: 21 / 12,
              ),
            ),
          ),

          SizedBox(height: 18.h),

          // Balance Indicator Row
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                'assets/subscription_images/coin2.png',
                width: 20.w,
                height: 20.w,
                fit: BoxFit.contain,
              ),
              SizedBox(width: 8.w),
              TrText(
                'Available Balance:',
                style: GoogleFonts.inter(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF64748B),
                  height: 23.54 / 14,
                  letterSpacing: 0,
                ),
              ),
              SizedBox(width: 8.w),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: const Color(0xFFDDF8EF),
                  borderRadius: BorderRadius.circular(16.r),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.asset(
                      'assets/subscription_images/round.png',
                      width: 14.w,
                      height: 14.w,
                      fit: BoxFit.contain,
                    ),
                    SizedBox(width: 4.w),
                    TrText(
                      '1 Coin',
                      style: GoogleFonts.inter(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF008767),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          SizedBox(height: 24.h),

          // Cancel and Confirm Buttons
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 40.h,
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(
                        color: Color(0xFF15468D),
                        width: 1.2,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24.r),
                      ),
                    ),
                    child: TrText(
                      'Cancel',
                      style: GoogleFonts.inter(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF15468D),
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(width: 14.w),
              Expanded(
                child: SizedBox(
                  height: 40.h,
                  child: ElevatedButton(
                    onPressed: onConfirm,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF15468D),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24.r),
                      ),
                    ),
                    child: TrText(
                      'Confirm',
                      style: GoogleFonts.inter(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),

          SizedBox(height: 5.h),
        ],
      ),
    );
  }
}

// 2. Sheet 2: "Coin Deducted Successfully"
// ignore: unused_element
void _showCoinDeductedSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (ctx2) {
      return Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(28.r),
            topRight: Radius.circular(28.r),
          ),
        ),
        padding: EdgeInsets.fromLTRB(20.w, 14.h, 20.w, 24.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Drag handle
            Container(
              width: 44.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: const Color(0xFFCBD5E1),
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),
            SizedBox(height: 20.h),

            // Coin Image
            Image.asset(
              'assets/subscription_images/coin.png',
              width: 88.w,
              height: 88.w,
              fit: BoxFit.contain,
            ),

            SizedBox(height: 18.h),

            // Pill: 1 Connection Coin Deducted
            Container(
              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 6.h),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF7E6),
                borderRadius: BorderRadius.circular(20.r),
                border: Border.all(color: const Color(0xFFFFE194), width: 0.92),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset(
                    'assets/subscription_images/round.png',
                    width: 14.w,
                    height: 14.w,
                    color: const Color(0xFF7A4100),
                    fit: BoxFit.contain,
                  ),
                  SizedBox(width: 6.w),
                  TrText(
                    '1 Connection Coin Deducted',
                    style: GoogleFonts.inter(
                      fontSize: 12.5.sp,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF7A4100),
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: 14.h),

            // Title
            TrText(
              'Coin Deducted Successfully',
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 20.sp,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF0B2E63),
                height: 31.74 / 20,
                letterSpacing: -0.58,
              ),
            ),

            SizedBox(height: 14.h),

            // Balance Indicator
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(
                  'assets/subscription_images/coin2.png',
                  width: 20.w,
                  height: 20.w,
                  fit: BoxFit.contain,
                ),
                SizedBox(width: 8.w),
                TrText(
                  'Available Balance:',
                  style: GoogleFonts.inter(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF64748B),
                    height: 23.54 / 14,
                    letterSpacing: 0,
                  ),
                ),
                SizedBox(width: 8.w),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 10.w,
                    vertical: 4.h,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFDDF8EF),
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Image.asset(
                        'assets/subscription_images/round.png',
                        width: 14.w,
                        height: 14.w,
                        fit: BoxFit.contain,
                      ),
                      SizedBox(width: 4.w),
                      TrText(
                        '1 Coin',
                        style: GoogleFonts.inter(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF008767),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            SizedBox(height: 24.h),

            // Proceed Button
            SizedBox(
              width: double.infinity,
              height: 48.h,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(ctx2);
                  _showEnquiryDetailsSheet(context);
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
                  'Proceed',
                  style: GoogleFonts.inter(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),

            SizedBox(height: 8.h),
          ],
        ),
      );
    },
  );
}

// 3. Sheet 3: "Your Enquiry Details"
void _showEnquiryDetailsSheet(BuildContext context, {String chitId = ''}) {
  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (ctx3) {
      return Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx3).viewInsets.bottom),
        child: _EnquiryDetailsFormContent(chitId: chitId),
      );
    },
  );
}

class _EnquiryDetailsFormContent extends StatefulWidget {
  final String chitId;

  const _EnquiryDetailsFormContent({required this.chitId});

  @override
  State<_EnquiryDetailsFormContent> createState() =>
      _EnquiryDetailsFormContentState();
}

class _EnquiryDetailsFormContentState
    extends State<_EnquiryDetailsFormContent> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isSubmitting = true);

    final res = await AddChitApi.sendEnquiry(
      chitId: widget.chitId,
      name: _nameController.text.trim(),
      mobile: _phoneController.text.trim(),
      location: _locationController.text.trim(),
    );

    if (!mounted) return;

    final isSuccess = res['status']?.toString().toLowerCase() == 'success' ||
        res['error'] == false;

    if (!isSuccess) {
      final errMsg = (res['error_msg'] ??
              res['message'] ??
              'Failed to submit enquiry')
          .toString();
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: TrText(errMsg),
          backgroundColor: const Color(0xFFEF4444),
        ),
      );
      return;
    }

    final successMsg =
        (res['message'] ?? 'Submitted successfully').toString();

    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    navigator.pop(); // close bottom sheet

    messenger.showSnackBar(
      SnackBar(
        content: TrText(successMsg),
        backgroundColor: const Color(0xFF16A34A),
      ),
    );

    // Navigate back to JoinChitHomeScreen
    navigator.pushAndRemoveUntil(
      SmoothPageRoute(
        settings: const RouteSettings(name: '/join_chit_home'),
        builder: (context) => const JoinChitHomeScreen(),
      ),
      (route) => route.isFirst,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(28.r),
          topRight: Radius.circular(28.r),
        ),
      ),
      padding: EdgeInsets.fromLTRB(20.w, 18.h, 20.w, 24.h),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Row
            Row(
              children: [
                Container(
                  width: 40.w,
                  height: 40.w,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE1EDFC),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  padding: EdgeInsets.all(8.r),
                  child: Image.asset(
                    'assets/joinchit/enquiry_details.png',
                    fit: BoxFit.contain,
                  ),
                ),
                SizedBox(width: 12.w),
                Container(
                  height: 24.h,
                  width: 1.5.w,
                  color: const Color(0xFFCBD5E1),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: TrText(
                    'Your Enquiry Details',
                    style: GoogleFonts.inter(
                      fontSize: 17.sp,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF092147),
                      height: 25.5 / 17,
                      letterSpacing: -0.43,
                    ),
                  ),
                ),
                InkWell(
                  onTap: () => Navigator.pop(context),
                  borderRadius: BorderRadius.circular(20.r),
                  child: Container(
                    width: 34.w,
                    height: 34.w,
                    decoration: BoxDecoration(
                      color: const Color(0xFFEDF3FA),
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Icon(
                      Icons.close_rounded,
                      size: 18.sp,
                      color: const Color(0xFF092147),
                    ),
                  ),
                ),
              ],
            ),

            SizedBox(height: 20.h),

            // Full Name *
            _buildLabel('Full Name'),
            SizedBox(height: 6.h),
            _buildTextField(
              controller: _nameController,
              hintText: 'Enter your full name',
              prefixAsset: 'assets/company_reg/person.png',
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Please enter name' : null,
            ),

            SizedBox(height: 16.h),

            // Mobile Number *
            _buildLabel('Mobile Number'),
            SizedBox(height: 6.h),
            _buildTextField(
              controller: _phoneController,
              hintText: 'Enter your mobile number',
              prefixAsset: 'assets/joinchit/phone.png',
              keyboardType: TextInputType.phone,
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Please enter mobile number'
                  : null,
            ),

            SizedBox(height: 16.h),

            // Your Location *
            _buildLabel('Your Location'),
            SizedBox(height: 6.h),
            _buildTextField(
              controller: _locationController,
              hintText: 'Enter your city / area',
              prefixAsset: 'assets/profile_images/location.png',
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Please enter location'
                  : null,
            ),

            SizedBox(height: 24.h),

            // Submit Enquiry Button
            SizedBox(
              width: double.infinity,
              height: 48.h,
              child: ElevatedButton(
                onPressed: _isSubmitting ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF15468D),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24.r),
                  ),
                ),
                child: _isSubmitting
                    ? SizedBox(
                        width: 22.w,
                        height: 22.w,
                        child: const CircularProgressIndicator(
                          strokeWidth: 2.2,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : TrText(
                        'Submit Enquiry',
                        style: GoogleFonts.inter(
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
              ),
            ),

            SizedBox(height: 8.h),
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return RichText(
      text: TextSpan(
        text: text,
        style: GoogleFonts.inter(
          fontSize: 13.5.sp,
          fontWeight: FontWeight.w600,
          color: const Color(0xFF0F172A),
        ),
        children: const [
          TextSpan(
            text: ' *',
            style: TextStyle(color: Color(0xFFEF4444)),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    required String prefixAsset,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      style: GoogleFonts.inter(
        fontSize: 14.sp,
        fontWeight: FontWeight.w500,
        color: const Color(0xFF0F172A),
      ),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: GoogleFonts.inter(
          fontSize: 13.5.sp,
          color: const Color(0xFF94A3B8),
        ),
        prefixIcon: Padding(
          padding: EdgeInsets.symmetric(horizontal: 12.w),
          child: Image.asset(
            prefixAsset,
            width: 20.w,
            height: 20.w,
            color: const Color(0xFF1853A3),
            fit: BoxFit.contain,
          ),
        ),
        prefixIconConstraints: BoxConstraints(minWidth: 44.w, minHeight: 20.w),
        contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
        filled: true,
        fillColor: Colors.white,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: const BorderSide(color: Color(0xFFCAD8EA), width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: const BorderSide(color: Color(0xFF1853A3), width: 1),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: const BorderSide(color: Color(0xFFBE000C)),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: const BorderSide(color: Color(0xFFBE000C), width: 1),
        ),
      ),
    );
  }
}
