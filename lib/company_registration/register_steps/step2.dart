import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../constants/app_colors.dart';
import '../../services/app_session_service.dart';
import '../../widgets/area_cascade_dropdowns.dart';
import 'registration_model.dart';
import 'registration_stepper.dart';
import 'step3.dart';
import 'package:true_chit/widgets/smooth_page_route.dart';
import 'package:true_chit/widgets/tr_text.dart';

class Step2Screen extends StatefulWidget {
  final CompanyRegistrationData data;

  const Step2Screen({super.key, required this.data});

  @override
  State<Step2Screen> createState() => _Step2ScreenState();
}

class _Step2ScreenState extends State<Step2Screen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _mobileController;
  late final TextEditingController _emailController;
  late final TextEditingController _addressController;
  late final TextEditingController _stateController;
  late final TextEditingController _districtController;
  late final TextEditingController _cityController;
  late final TextEditingController _pinController;
  final FocusNode _addressFocusNode = FocusNode();
  final FocusNode _mobileFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _mobileController = TextEditingController(text: widget.data.mobileNumber);
    _emailController = TextEditingController(text: widget.data.email);
    _addressController = TextEditingController(text: widget.data.fullAddress);
    _stateController = TextEditingController(text: widget.data.state ?? '');
    _districtController =
        TextEditingController(text: widget.data.district ?? '');
    _cityController = TextEditingController(text: widget.data.city);
    _pinController = TextEditingController(text: widget.data.pinCode);

    _addressFocusNode.addListener(() {
      if (mounted) setState(() {});
    });
    _mobileFocusNode.addListener(() {
      if (mounted) setState(() {});
    });

    if (_mobileController.text.trim().isEmpty) {
      _prefillSessionMobile();
    }
  }

  Future<void> _prefillSessionMobile() async {
    final sessionMobile = (await AppSessionService.getMobile()).trim();
    if (!mounted || sessionMobile.isEmpty) return;
    if (_mobileController.text.trim().isEmpty) {
      setState(() {
        _mobileController.text = sessionMobile;
      });
    }
  }

  @override
  void dispose() {
    _mobileController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    _stateController.dispose();
    _districtController.dispose();
    _cityController.dispose();
    _pinController.dispose();
    _addressFocusNode.dispose();
    _mobileFocusNode.dispose();
    super.dispose();
  }

  void _onSaveAndContinue() {
    if (_formKey.currentState?.validate() ?? false) {
      widget.data.mobileNumber = _mobileController.text.trim();
      widget.data.email = _emailController.text.trim();
      widget.data.fullAddress = _addressController.text.trim();
      widget.data.state = _stateController.text.trim();
      widget.data.district = _districtController.text.trim();
      widget.data.city = _cityController.text.trim();
      widget.data.pinCode = _pinController.text.trim();

      Navigator.push(
        context,
        SmoothPageRoute(builder: (context) => Step3Screen(data: widget.data)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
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
              const RegistrationHeaderStepper(currentStep: 2),

              SizedBox(height: 20.h),

              // Form Card
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.only(
                    left: 20.w,
                    right: 20.w,
                    bottom: keyboardHeight > 0 ? keyboardHeight + 20.h : 16.h,
                  ),
                  child: Form(
                    key: _formKey,
                    child: Container(
                      padding: EdgeInsets.all(20.w),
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
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Card Header
                          Row(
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
                                    'assets/company_reg/phone.png',
                                  ),
                                ),
                              ),
                              SizedBox(width: 14.w),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    TrText(
                                      'Step 2 - Contact & Address',
                                      style: GoogleFonts.inter(
                                        fontSize: 16.sp,
                                        fontWeight: FontWeight.w700,
                                        color: const Color(0xFF0F172A),
                                      ),
                                    ),
                                    SizedBox(height: 3.h),
                                    TrText(
                                      'Provide the company contact information and address',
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

                          SizedBox(height: 24.h),

                          // Field 1: Mobile Number
                          _buildLabel('Mobile Number'),
                          SizedBox(height: 8.h),
                          FormField<String>(
                            initialValue: _mobileController.text,
                            validator: (val) {
                              if (_mobileController.text.trim().length != 10) {
                                return 'Enter valid 10-digit mobile number';
                              }
                              return null;
                            },
                            builder: (fieldState) {
                              final hasError = fieldState.hasError;
                              final isFocused = _mobileFocusNode.hasFocus;

                              Color borderColor;
                              double borderWidth = 1.0;
                              if (hasError) {
                                borderColor = Color(0xFFBE000C);
                                borderWidth = 1;
                              } else if (isFocused) {
                                borderColor = const Color(0xFF006579);
                                borderWidth = 1;
                              } else {
                                borderColor = const Color(0xFFCBD5E1);
                                borderWidth = 1.0;
                              }

                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    height: 52.h,
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(12.r),
                                      border: Border.all(
                                        color: borderColor,
                                        width: borderWidth,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Padding(
                                          padding: EdgeInsets.only(left: 14.w),
                                          child: Row(
                                            children: [
                                              TrText(
                                                '+91',
                                                style: GoogleFonts.inter(
                                                  fontSize: 14.sp,
                                                  fontWeight: FontWeight.w600,
                                                  color: const Color(
                                                    0xFF0F172A,
                                                  ),
                                                ),
                                              ),
                                              SizedBox(width: 4.w),
                                              Icon(
                                                Icons.keyboard_arrow_down,
                                                size: 18.sp,
                                                color: const Color(0xFF64748B),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Container(
                                          width: 1.w,
                                          height: 24.h,
                                          color: const Color(0xFFE2E8F0),
                                          margin: EdgeInsets.symmetric(
                                            horizontal: 10.w,
                                          ),
                                        ),
                                        Expanded(
                                          child: TextField(
                                            controller: _mobileController,
                                            focusNode: _mobileFocusNode,
                                            keyboardType: TextInputType.phone,
                                            inputFormatters: [
                                              FilteringTextInputFormatter
                                                  .digitsOnly,
                                              LengthLimitingTextInputFormatter(
                                                10,
                                              ),
                                            ],
                                            onChanged: (text) {
                                              fieldState.didChange(text);
                                            },
                                            style: GoogleFonts.inter(
                                              fontSize: 14.sp,
                                              fontWeight: FontWeight.w500,
                                              color: const Color(0xFF0F172A),
                                            ),
                                            decoration: InputDecoration(
                                              border: InputBorder.none,
                                              enabledBorder: InputBorder.none,
                                              focusedBorder: InputBorder.none,
                                              errorBorder: InputBorder.none,
                                              focusedErrorBorder:
                                                  InputBorder.none,
                                              hintText: 'Enter mobile number',
                                              hintStyle: GoogleFonts.inter(
                                                fontSize: 14.sp,
                                                color: const Color(0xFF94A3B8),
                                              ),
                                              isDense: true,
                                              contentPadding:
                                                  EdgeInsets.symmetric(
                                                    vertical: 14.h,
                                                  ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (hasError)
                                    Padding(
                                      padding: EdgeInsets.only(
                                        top: 6.h,
                                        left: 14.w,
                                      ),
                                      child: TrText(
                                        fieldState.errorText ?? '',
                                        style: GoogleFonts.inter(
                                          fontSize: 12.sp,
                                          color: Color(0xFFBE000C),
                                        ),
                                      ),
                                    ),
                                ],
                              );
                            },
                          ),

                          SizedBox(height: 20.h),

                          // Field 2: Email ID
                          _buildLabel('Email ID'),
                          SizedBox(height: 8.h),
                          TextFormField(
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            style: GoogleFonts.inter(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w500,
                              color: const Color(0xFF0F172A),
                            ),
                            decoration: _buildInputDecoration(
                              hintText: 'Enter email address',
                              prefixIcon: Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 14.w,
                                  vertical: 12.h,
                                ),
                                child: Image.asset(
                                  'assets/company_reg/mail.png',
                                  width: 20.w,
                                  height: 20.w,
                                  fit: BoxFit.contain,
                                ),
                              ),
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Please enter email address';
                              }
                              if (!RegExp(
                                r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
                              ).hasMatch(value.trim())) {
                                return 'Please enter a valid email address';
                              }
                              return null;
                            },
                          ),

                          SizedBox(height: 20.h),

                          // Field 3: Full Address
                          _buildLabel('Full Address'),
                          SizedBox(height: 8.h),
                          FormField<String>(
                            initialValue: _addressController.text,
                            validator: (val) {
                              if (_addressController.text.trim().isEmpty) {
                                return 'Please enter full address';
                              }
                              return null;
                            },
                            builder: (fieldState) {
                              final hasError = fieldState.hasError;
                              final isFocused = _addressFocusNode.hasFocus;

                              Color borderColor;
                              double borderWidth = 1.0;
                              if (hasError) {
                                borderColor = Color(0xFFBE000C);
                                borderWidth = 1;
                              } else if (isFocused) {
                                borderColor = const Color(0xFF006579);
                                borderWidth = 1;
                              } else {
                                borderColor = const Color(0xFFCBD5E1);
                                borderWidth = 1.0;
                              }

                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(12.r),
                                      border: Border.all(
                                        color: borderColor,
                                        width: borderWidth,
                                      ),
                                    ),
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 14.w,
                                      vertical: 14.h,
                                    ),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Padding(
                                          padding: EdgeInsets.only(
                                            top: 1.h,
                                            right: 10.w,
                                          ),
                                          child: Image.asset(
                                            'assets/company_reg/location.png',
                                            width: 20.w,
                                            height: 20.w,
                                            fit: BoxFit.contain,
                                          ),
                                        ),
                                        Expanded(
                                          child: TextField(
                                            controller: _addressController,
                                            focusNode: _addressFocusNode,
                                            minLines: 3,
                                            maxLines: 4,
                                            onChanged: (text) {
                                              fieldState.didChange(text);
                                            },
                                            style: GoogleFonts.inter(
                                              fontSize: 14.sp,
                                              fontWeight: FontWeight.w500,
                                              color: const Color(0xFF0F172A),
                                            ),
                                            decoration: InputDecoration(
                                              isDense: true,
                                              border: InputBorder.none,
                                              enabledBorder: InputBorder.none,
                                              focusedBorder: InputBorder.none,
                                              errorBorder: InputBorder.none,
                                              focusedErrorBorder:
                                                  InputBorder.none,
                                              contentPadding: EdgeInsets.zero,
                                              hintText: 'Enter full address',
                                              hintStyle: GoogleFonts.inter(
                                                fontSize: 14.sp,
                                                color: const Color(0xFF94A3B8),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (hasError)
                                    Padding(
                                      padding: EdgeInsets.only(
                                        top: 6.h,
                                        left: 14.w,
                                      ),
                                      child: TrText(
                                        fieldState.errorText ?? '',
                                        style: GoogleFonts.inter(
                                          fontSize: 12.sp,
                                          color: Color(0xFFBE000C),
                                        ),
                                      ),
                                    ),
                                ],
                              );
                            },
                          ),

                          SizedBox(height: 20.h),

                          // Fields 4-6: State -> District -> Area Dropdowns
                          AreaCascadeDropdowns(
                            stateController: _stateController,
                            districtController: _districtController,
                            areaController: _cityController,
                            pincodeController: _pinController,
                            validateRequired: true,
                            showPrefixIcons: false,
                            areaLabel: 'Area',
                            fieldSpacing: 20,
                            fillColor: Colors.white,
                            borderColor: const Color(0xFFCBD5E1),
                            labelColor: const Color(0xFF0F172A),
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 14.w,
                              vertical: 14.h,
                            ),
                          ),

                          SizedBox(height: 20.h),

                          // Field 6: PIN Code
                          _buildLabel('PIN Code'),
                          SizedBox(height: 8.h),
                          TextFormField(
                            controller: _pinController,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(6),
                            ],
                            style: GoogleFonts.inter(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w500,
                              color: const Color(0xFF0F172A),
                            ),
                            decoration: _buildInputDecoration(
                              hintText: 'Enter 6-digit PIN code',
                              prefixIcon: Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 14.w,
                                  vertical: 12.h,
                                ),
                                child: Image.asset(
                                  'assets/company_reg/mail.png',
                                  width: 20.w,
                                  height: 20.w,
                                  fit: BoxFit.contain,
                                ),
                              ),
                            ),
                            validator: (value) {
                              if (value == null || value.trim().length != 6) {
                                return 'Enter valid 6-digit PIN code';
                              }
                              return null;
                            },
                          ),

                          SizedBox(height: 16.h),
                        ],
                      ),
                    ),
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
                    onPressed: _onSaveAndContinue,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryBlue,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(26.r),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        TrText(
                          'Save & Continue',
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

  Widget _buildLabel(String text) {
    return RichText(
      text: TextSpan(
        text: text,
        style: GoogleFonts.inter(
          fontSize: 14.sp,
          fontWeight: FontWeight.w600,
          color: const Color(0xFF0F172A),
        ),
        children: const [
          TextSpan(text: ' '),
          TextSpan(
            text: '*',
            style: TextStyle(color: Colors.red),
          ),
        ],
      ),
    );
  }

  InputDecoration _buildInputDecoration({
    required String hintText,
    Widget? prefixIcon,
    BoxConstraints? prefixIconConstraints,
  }) {
    return InputDecoration(
      isDense: true,
      hintText: hintText,
      hintStyle: GoogleFonts.inter(
        fontSize: 14.sp,
        color: const Color(0xFF94A3B8),
      ),
      prefixIcon: prefixIcon,
      prefixIconConstraints:
          prefixIconConstraints ??
          (prefixIcon != null
              ? BoxConstraints(minWidth: 44.w, minHeight: 44.h)
              : null),
      contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
      filled: true,
      fillColor: Colors.white,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
        borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
        borderSide: const BorderSide(color: Color(0xFF006579), width: 1),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
        borderSide: const BorderSide(color: Color(0xFFBE000C)),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
        borderSide: const BorderSide(color: Color(0xFFBE000C), width: 1),
      ),
    );
  }
}
