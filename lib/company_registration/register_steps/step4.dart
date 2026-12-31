import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../constants/app_colors.dart';
import '../../services/common_form_api.dart';
import 'registration_model.dart';
import 'registration_stepper.dart';
import 'step1.dart';
import 'step2.dart';
import 'step3.dart';
import 'verification_step.dart';
import 'package:true_chit/widgets/smooth_page_route.dart';
import 'package:true_chit/widgets/tr_text.dart';

class Step4Screen extends StatefulWidget {
  final CompanyRegistrationData data;

  const Step4Screen({super.key, required this.data});

  @override
  State<Step4Screen> createState() => _Step4ScreenState();
}

class _Step4ScreenState extends State<Step4Screen> {
  bool _confirmAccuracy = false;
  bool _agreeTerms = false;
  bool _isSubmitting = false;

  Future<void> _onSubmit() async {
    if (!_confirmAccuracy || !_agreeTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: TrText('Please accept both declarations to proceed'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    final result = await CommonFormApi.saveUserForm(
      recordId: widget.data.recordId,
      fields: widget.data.toApiFields(),
      files: widget.data.toApiFiles(),
      multiFiles: widget.data.toApiMultiFiles(),
    );

    if (!mounted) return;

    setState(() {
      _isSubmitting = false;
    });

    final hasError = result['error'] == true ||
        result['error'] == 'true' ||
        result['status'] == false ||
        result['status'] == 'false';
    if (hasError) {
      final errorMsg = (result['message'] ??
              result['error_msg'] ??
              'Unable to submit registration. Please try again.')
          .toString();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: TrText(errorMsg, style: GoogleFonts.inter(fontSize: 13.sp)),
          backgroundColor: const Color(0xFFDC2626),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    if (result['id'] != null && '${result['id']}'.trim().isNotEmpty) {
      widget.data.recordId = '${result['id']}'.trim();
    }

    Navigator.pushReplacement(
      context,
      SmoothPageRoute(
        builder: (context) => VerificationStepScreen(data: widget.data),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.data;

    final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        child: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          behavior: HitTestBehavior.opaque,
          child: Column(
            children: [
              // Shared Top Header & Stepper
              const RegistrationHeaderStepper(currentStep: 4),

              SizedBox(height: 20.h),

              // Scrollable Content
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.only(
                    left: 20.w,
                    right: 20.w,
                    bottom: keyboardHeight > 0 ? keyboardHeight + 20.h : 16.h,
                  ),
                  child: Column(
                    children: [
                      // Top Card Header Banner
                      Container(
                        padding: EdgeInsets.all(16.w),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16.r),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0x0A000000),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 48.w,
                              height: 48.w,
                              decoration: const BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Color(0xFF006579),
                                    Color(0xFF00BADF),
                                  ],
                                ),
                                shape: BoxShape.circle,
                              ),
                              child: Padding(
                                padding: EdgeInsets.all(12.w),
                                child: Image.asset(
                                  'assets/company_reg/notes.png',
                                ),
                              ),
                            ),
                            SizedBox(width: 14.w),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  TrText(
                                    'Step 4 - Review & Submit',
                                    style: GoogleFonts.inter(
                                      fontSize: 16.sp,
                                      fontWeight: FontWeight.w700,
                                      color: const Color(0xFF0F172A),
                                    ),
                                  ),
                                  SizedBox(height: 3.h),
                                  TrText(
                                    'Review your company information before submitting for verification.',
                                    style: GoogleFonts.inter(
                                      fontSize: 12.5.sp,
                                      color: const Color(0xFF64748B),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: 16.h),

                      // Section 1: Company Details
                      _buildReviewCard(
                        stepNumber: 1,
                        title: 'Company Details',
                        onEdit: () {
                          Navigator.push(
                            context,
                            SmoothPageRoute(
                              builder: (context) =>
                                  Step1Screen(initialData: data),
                            ),
                          );
                        },
                        children: [
                          _buildInfoRow(
                            'Authorized Person',
                            data.authorizedPerson,
                          ),
                          SizedBox(height: 12.h),
                          _buildInfoRow('Company Name', data.companyName),
                          SizedBox(height: 12.h),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              TrText(
                                'Company Logo',
                                style: GoogleFonts.inter(
                                  fontSize: 13.sp,
                                  color: const Color(0xFF64748B),
                                ),
                              ),
                              SizedBox(width: 12.w),
                              Flexible(
                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 10.w,
                                    vertical: 4.h,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFE8F8F3),
                                    borderRadius: BorderRadius.circular(6.r),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.check,
                                        size: 14.sp,
                                        color: const Color(0xFF039690),
                                      ),
                                      SizedBox(width: 4.w),
                                      Flexible(
                                        child: Text(
                                          data.logoName ?? 'logo.png',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: GoogleFonts.inter(
                                            fontSize: 12.5.sp,
                                            fontWeight: FontWeight.w600,
                                            color: const Color(0xFF039690),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),

                      SizedBox(height: 16.h),

                      // Section 2: Contact & Address
                      _buildReviewCard(
                        stepNumber: 2,
                        title: 'Contact & Address',
                        onEdit: () {
                          Navigator.push(
                            context,
                            SmoothPageRoute(
                              builder: (context) => Step2Screen(data: data),
                            ),
                          );
                        },
                        children: [
                          _buildInfoRow(
                            'Mobile Number',
                            '+91 ${data.mobileNumber}',
                          ),
                          SizedBox(height: 12.h),
                          _buildInfoRow('Email ID', data.email),
                          SizedBox(height: 12.h),
                          _buildInfoRow('Registered Address', data.fullAddress),
                          SizedBox(height: 12.h),
                          _buildInfoRow('PIN Code', data.pinCode),
                        ],
                      ),

                      SizedBox(height: 16.h),

                      // Section 3: Owner & Documents
                      _buildReviewCard(
                        stepNumber: 3,
                        title: 'Owner & Documents',
                        onEdit: () {
                          Navigator.push(
                            context,
                            SmoothPageRoute(
                              builder: (context) => Step3Screen(data: data),
                            ),
                          );
                        },
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              TrText(
                                'Registration No.',
                                style: GoogleFonts.inter(
                                  fontSize: 13.sp,
                                  color: const Color(0xFF64748B),
                                ),
                              ),
                              SizedBox(width: 12.w),
                              Flexible(
                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 10.w,
                                    vertical: 4.h,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF1F5F9),
                                    borderRadius: BorderRadius.circular(6.r),
                                  ),
                                  child: Text(
                                    data.registrationNumber,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.inter(
                                      fontSize: 13.sp,
                                      fontWeight: FontWeight.w600,
                                      color: const Color(0xFF0F172A),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 10.h),
                          _buildInfoRow('PAN Number', data.panNumber),
                          SizedBox(height: 10.h),
                          _buildInfoRow('Aadhaar Number', data.aadharNumber),
                          SizedBox(height: 16.h),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: TrText(
                              'VERIFIED DOCUMENTS',
                              style: GoogleFonts.inter(
                                fontSize: 11.5.sp,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF94A3B8),
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                          SizedBox(height: 10.h),
                          _buildDocumentTile(
                            imagePath: 'assets/company_reg/green_note.png',
                            title: data.certNames.isNotEmpty
                                ? data.certNames.join(', ')
                                : 'chit_cert.pdf',
                            subtitle: 'Chit Registration Certificate',
                          ),
                          SizedBox(height: 8.h),
                          _buildDocumentTile(
                            imagePath: 'assets/company_reg/pan_card.png',
                            title: data.panNames.isNotEmpty
                                ? data.panNames.join(', ')
                                : 'company_pan.jpg',
                            subtitle: 'Company PAN Card',
                          ),
                          SizedBox(height: 8.h),
                          _buildDocumentTile(
                            imagePath: 'assets/company_reg/notes.png',
                            title: data.aadharProofNames.isNotEmpty
                                ? data.aadharProofNames.join(', ')
                                : 'aadhar_proof.jpg',
                            subtitle: 'Aadhaar Proof',
                          ),
                          SizedBox(height: 8.h),
                          _buildDocumentTile(
                            imagePath: 'assets/company_reg/home.png',
                            title: data.addressProofNames.isNotEmpty
                                ? data.addressProofNames.join(', ')
                                : 'address_proof.pdf',
                            subtitle: 'Address Proof',
                          ),
                        ],
                      ),

                      SizedBox(height: 16.h),

                      // Declaration & Terms
                      Container(
                        padding: EdgeInsets.all(16.w),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFEF7EA),
                          borderRadius: BorderRadius.circular(12.r),
                          border: Border.all(color: const Color(0xFFFFEDD5)),
                        ),
                        child: Column(
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(
                                  width: 24.w,
                                  height: 24.w,
                                  child: Checkbox(
                                    value: _confirmAccuracy,
                                    activeColor: const Color(0xFF039690),
                                    onChanged: (val) {
                                      setState(() {
                                        _confirmAccuracy = val ?? false;
                                      });
                                    },
                                  ),
                                ),
                                SizedBox(width: 8.w),
                                Expanded(
                                  child: GestureDetector(
                                    onTap: () {
                                      setState(() {
                                        _confirmAccuracy = !_confirmAccuracy;
                                      });
                                    },
                                    child: TrText(
                                      'I confirm that all the information and documents provided above are genuine, accurate, and valid.',
                                      style: GoogleFonts.inter(
                                        fontSize: 12.sp,
                                        color: const Color(0xFF0F172A),
                                        height: 1.35,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 12.h),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(
                                  width: 24.w,
                                  height: 24.w,
                                  child: Checkbox(
                                    value: _agreeTerms,
                                    activeColor: const Color(0xFF039690),
                                    onChanged: (val) {
                                      setState(() {
                                        _agreeTerms = val ?? false;
                                      });
                                    },
                                  ),
                                ),
                                SizedBox(width: 8.w),
                                Expanded(
                                  child: GestureDetector(
                                    onTap: () {
                                      setState(() {
                                        _agreeTerms = !_agreeTerms;
                                      });
                                    },
                                    child: RichText(
                                      text: TextSpan(
                                        style: GoogleFonts.inter(
                                          fontSize: 12.sp,
                                          color: const Color(0xFF0F172A),
                                          height: 1.35,
                                        ),
                                        children: const [
                                          TextSpan(text: 'I agree to the '),
                                          TextSpan(
                                            text: 'Terms & Conditions',
                                            style: TextStyle(
                                              color: Color(0xFF039690),
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          TextSpan(text: ' and '),
                                          TextSpan(
                                            text: 'Privacy Policy',
                                            style: TextStyle(
                                              color: Color(0xFF039690),
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          TextSpan(text: ' of TRUECHIT.'),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: 24.h),
                    ],
                  ),
                ),
              ),

              // Bottom Action Button
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(16.w),
                decoration: const BoxDecoration(
                  color: Color(0xFFFFFFFF),
                  border: Border(
                    top: BorderSide(color: Color(0xFFEDF2F7), width: 1),
                  ),
                ),
                child: SizedBox(
                  width: double.infinity,
                  height: 48.h,
                  child: ElevatedButton(
                    onPressed:
                        (_confirmAccuracy && _agreeTerms && !_isSubmitting)
                        ? _onSubmit
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryBlue,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: const Color(0xFFCBD5E1),
                      disabledForegroundColor: Colors.white70,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(26.r),
                      ),
                    ),
                    child: _isSubmitting
                        ? SizedBox(
                            width: 22.w,
                            height: 22.w,
                            child: const CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2.5,
                            ),
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              TrText(
                                'Submit for Verification',
                                style: GoogleFonts.inter(
                                  fontSize: 15.sp,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              SizedBox(width: 8.w),
                              Icon(Icons.arrow_forward, size: 18.sp),
                            ],
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReviewCard({
    required int stepNumber,
    required String title,
    required VoidCallback onEdit,
    required List<Widget> children,
  }) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: const Color(0x0A000000),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header with Edit
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 24.w,
                    height: 24.w,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8F8F3),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: TrText(
                        '$stepNumber',
                        style: GoogleFonts.inter(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF039690),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  TrText(
                    title,
                    style: GoogleFonts.inter(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF0F172A),
                    ),
                  ),
                ],
              ),
              GestureDetector(
                onTap: onEdit,
                behavior: HitTestBehavior.opaque,
                child: Row(
                  children: [
                    Icon(
                      Icons.edit_outlined,
                      size: 14.sp,
                      color: const Color(0xFF039690),
                    ),
                    SizedBox(width: 4.w),
                    TrText(
                      'Edit',
                      style: GoogleFonts.inter(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF039690),
                      ),
                    ),
                  ],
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

  Widget _buildInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TrText(
          label,
          style: GoogleFonts.inter(
            fontSize: 13.sp,
            color: const Color(0xFF64748B),
          ),
        ),
        SizedBox(width: 16.w),
        Expanded(
          child: TrText(
            value.isEmpty ? '' : value,
            textAlign: TextAlign.end,
            style: GoogleFonts.inter(
              fontSize: 13.sp,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF0F172A),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDocumentTile({
    required String imagePath,
    required String title,
    required String subtitle,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Container(
            width: 36.w,
            height: 36.w,
            decoration: BoxDecoration(
              color: const Color(0xFFE8F8F3),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Padding(
              padding: EdgeInsets.all(8.w),
              child: Image.asset(imagePath)),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TrText(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.inter(
                    fontSize: 12.5.sp,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF0F172A),
                  ),
                ),
                SizedBox(height: 2.h),
                TrText(
                  subtitle,
                  style: GoogleFonts.inter(
                    fontSize: 11.sp,
                    color: const Color(0xFF94A3B8),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
            decoration: BoxDecoration(
              color: const Color(0xFFE8F8F3),
              borderRadius: BorderRadius.circular(6.r),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.check, size: 13.sp, color: const Color(0xFF039690)),
                SizedBox(width: 3.w),
                TrText(
                  'Ready',
                  style: GoogleFonts.inter(
                    fontSize: 11.5.sp,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF039690),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
