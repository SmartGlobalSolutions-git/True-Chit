import 'dart:async';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sms_autofill/sms_autofill.dart';
import '../company_registration/register_steps/dashboard.dart';
import '../company_registration/register_steps/registration_model.dart';
import '../company_registration/register_steps/step1.dart';
import '../join_chit/joinchit_screens/join_chit_home_screen.dart';
import '../profile/privacy_policy_screen.dart';
import '../profile/terms_conditions_screen.dart';
import 'category_selection_screen.dart';
import 'package:true_chit/constants/app_colors.dart';
import 'package:true_chit/services/app_session_service.dart';
import 'package:true_chit/services/common_form_api.dart';
import 'package:true_chit/services/login_api.dart';
import 'package:true_chit/widgets/smooth_page_route.dart';
import '../widgets/tr_text.dart';

class LoginScreen extends StatefulWidget {
  final int? ledCat;

  const LoginScreen({super.key, this.ledCat});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  static final RegExp _validReferrerCodePattern =
      RegExp(r'^([A-Z]{5}|[A-Z]{4}[0-9]{2})$');
  final TextEditingController _phoneController = TextEditingController();
  final List<TextEditingController> _referralBoxControllers = List.generate(
    6,
    (_) => TextEditingController(),
  );
  final List<FocusNode> _referralBoxFocusNodes = List.generate(
    6,
    (_) => FocusNode(),
  );
  final List<FocusNode> _referralBoxListenerNodes = List.generate(
    6,
    (_) => FocusNode(),
  );
  bool _isPhoneValid = false;
  bool _isCheckingMobile = false;
  bool _showReferralSection = false;
  bool _hasReferralCode = false;
  int? _sendingOtpType;
  String _lastCheckedMobile = '';
  int _mobileCheckRequestId = 0;
  late final TapGestureRecognizer _termsRecognizer;
  late final TapGestureRecognizer _privacyRecognizer;

  @override
  void initState() {
    super.initState();
    _termsRecognizer = TapGestureRecognizer()
      ..onTap = () {
        Navigator.push(
          context,
          SmoothPageRoute(builder: (context) => const TermsConditionsScreen()),
        );
      };
    _privacyRecognizer = TapGestureRecognizer()
      ..onTap = () {
        Navigator.push(
          context,
          SmoothPageRoute(
            builder: (context) =>
                const PrivacyPolicyScreen(showDataDeletion: false),
          ),
        );
      };
    AppSessionService.fetchAndSaveLocation(requestPermission: false);
    _phoneController.addListener(_onPhoneChanged);
    for (final node in _referralBoxFocusNodes) {
      node.addListener(() {
        if (mounted) setState(() {});
      });
    }
  }

  String get _referralCodeValue =>
      _referralBoxControllers.map((c) => c.text).join().trim().toUpperCase();

  void _clearReferralBoxes() {
    for (final controller in _referralBoxControllers) {
      controller.clear();
    }
  }

  void _applyReferralCode(String rawCode) {
    final clean = rawCode.replaceAll(RegExp(r'[^A-Za-z0-9]'), '').toUpperCase();
    final codeToApply = clean.length > 6 ? clean.substring(0, 6) : clean;
    for (int i = 0; i < 6; i++) {
      final char = i < codeToApply.length ? codeToApply[i] : '';
      _referralBoxControllers[i].value = TextEditingValue(
        text: char,
        selection: TextSelection.collapsed(offset: char.length),
      );
    }
    if (codeToApply.length >= 6) {
      FocusScope.of(context).unfocus();
    } else {
      _referralBoxFocusNodes[codeToApply.length].requestFocus();
    }
    setState(() {});
  }

  void _onReferralBoxChanged(String value, int index) {
    final clean = value.replaceAll(RegExp(r'[^A-Za-z0-9]'), '').toUpperCase();
    if (clean.isNotEmpty) {
      if (clean.length >= 3) {
        _applyReferralCode(clean);
        return;
      }
      if (clean.length == 2) {
        final latestChar = clean.substring(clean.length - 1);
        _referralBoxControllers[index].value = TextEditingValue(
          text: latestChar,
          selection: const TextSelection.collapsed(offset: 1),
        );
      } else if (_referralBoxControllers[index].text != clean) {
        _referralBoxControllers[index].value = TextEditingValue(
          text: clean,
          selection: const TextSelection.collapsed(offset: 1),
        );
      }
      if (index < 5) {
        _referralBoxFocusNodes[index + 1].requestFocus();
      } else {
        _referralBoxFocusNodes[index].unfocus();
      }
    }
    setState(() {});
  }

  void _onReferralKeyDown(KeyEvent event, int index) {
    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.backspace) {
      if (_referralBoxControllers[index].text.isEmpty && index > 0) {
        _referralBoxFocusNodes[index - 1].requestFocus();
        _referralBoxControllers[index - 1].clear();
        setState(() {});
      }
    }
  }

  void _onPhoneChanged() {
    final currentMobile = _phoneController.text.trim();
    final isValid = currentMobile.length == 10;

    if (!isValid) {
      _mobileCheckRequestId++;
      if (_isPhoneValid ||
          _isCheckingMobile ||
          _showReferralSection ||
          _hasReferralCode ||
          _lastCheckedMobile.isNotEmpty ||
          _referralCodeValue.isNotEmpty) {
        setState(() {
          _isPhoneValid = false;
          _isCheckingMobile = false;
          _showReferralSection = false;
          _hasReferralCode = false;
          _lastCheckedMobile = '';
          _clearReferralBoxes();
        });
      }
      return;
    }

    if (!_isPhoneValid) {
      setState(() {
        _isPhoneValid = true;
      });
    }

    if (currentMobile != _lastCheckedMobile) {
      _lastCheckedMobile = currentMobile;
      _checkMobileRegistration(currentMobile);
    }
  }

  Future<void> _checkMobileRegistration(String mobileNo) async {
    final requestId = ++_mobileCheckRequestId;
    setState(() {
      _isCheckingMobile = true;
    });

    final result = await LoginApi.checkMobileRegistration(mobileNo: mobileNo);
    if (!mounted ||
        requestId != _mobileCheckRequestId ||
        _phoneController.text.trim() != mobileNo) {
      return;
    }

    final hasError = result['error'] == true ||
        result['error'] == 'true' ||
        result['status'] == false ||
        result['status'] == 'false';
    final rawRegistered = result['registered'];
    final message = (result['message'] ?? '').toString().trim().toLowerCase();
    final isNewlyRegistered = !hasError &&
        (rawRegistered == false ||
            rawRegistered == 'false' ||
            rawRegistered == 0 ||
            rawRegistered == '0' ||
            (rawRegistered == null && message == 'newly registered'));

    setState(() {
      _isCheckingMobile = false;
      _showReferralSection = isNewlyRegistered;
      if (!isNewlyRegistered) {
        _hasReferralCode = false;
        _clearReferralBoxes();
      }
    });
  }

  @override
  void dispose() {
    _termsRecognizer.dispose();
    _privacyRecognizer.dispose();
    _phoneController.dispose();
    for (final c in _referralBoxControllers) {
      c.dispose();
    }
    for (final f in _referralBoxFocusNodes) {
      f.dispose();
    }
    for (final f in _referralBoxListenerNodes) {
      f.dispose();
    }
    super.dispose();
  }

  Future<void> _sendOtpAndOpenSheet({required int sType}) async {
    if (!_isPhoneValid || _sendingOtpType != null) return;
    FocusScope.of(context).unfocus();

    final phoneNumber = _phoneController.text.trim();
    final referralCode =
        (_showReferralSection && _hasReferralCode) ? _referralCodeValue : '';

    if (_showReferralSection &&
        _hasReferralCode &&
        referralCode.isNotEmpty &&
        !_validReferrerCodePattern.hasMatch(referralCode)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: TrText(
            'Referral code must be 5 letters or 4 letters followed by 2 numbers (e.g. ABCDE or ABCD12).',
            style: GoogleFonts.inter(fontSize: 13.sp),
          ),
          backgroundColor: const Color(0xFFDC2626),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() {
      _sendingOtpType = sType;
    });

    final result = await LoginApi.sendOtp(
      mobile: phoneNumber,
      referrerCode: referralCode,
      ledCat: widget.ledCat,
      sType: sType,
    );

    if (!mounted) return;

    setState(() {
      _sendingOtpType = null;
    });

    final hasError = result['error'] == true || result['error'] == 'true';
    if (hasError) {
      final errorMsg = (result['error_msg'] ??
              result['message'] ??
              'Unable to send OTP. Please try again.')
          .toString();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMsg, style: GoogleFonts.inter(fontSize: 13.sp)),
          backgroundColor: const Color(0xFFDC2626),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final otpSent = result['otp_sent'];
    final otpError = (result['otp_error'] ?? '').toString().trim();
    if ((otpSent == false || otpSent == 'false') && otpError.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(otpError, style: GoogleFonts.inter(fontSize: 13.sp)),
          backgroundColor: const Color(0xFFD97706),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return OtpVerificationBottomSheet(
          phoneNumber: phoneNumber,
          referralCode: referralCode.isEmpty ? null : referralCode,
          ledCat: widget.ledCat,
          sType: sType,
        );
      },
    );
  }

  Widget _buildSendOtpButton({
    required int sType,
    required String label,
    required String imagePath,
    required Color activeBorderColor,
  }) {
    final isLoadingThis = _sendingOtpType == sType;
    final canTap = _isPhoneValid && _sendingOtpType == null;
    final isEnabledLook =
        _isPhoneValid && (_sendingOtpType == null || isLoadingThis);

    return Expanded(
      child: SizedBox(
        height: 40.h,
        child: OutlinedButton(
          onPressed: canTap ? () => _sendOtpAndOpenSheet(sType: sType) : null,
          style: OutlinedButton.styleFrom(
            backgroundColor:
                isEnabledLook ? Colors.white : const Color(0xFFF8FAFC),
            foregroundColor: const Color(0xFF0E1726),
            disabledBackgroundColor: const Color(0xFFF8FAFC),
            disabledForegroundColor: const Color(0xFF94A3B8),
            side: BorderSide(
              color: isLoadingThis
                  ? activeBorderColor
                  : (isEnabledLook
                      ? const Color(0xFFD5DCED)
                      : const Color(0xFFE2E8F0)),
              width: isLoadingThis ? 1 : 1.0,
            ),
            elevation: 0,
            padding: EdgeInsets.symmetric(horizontal: 12.w),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(35.r),
            ),
          ),
          child: isLoadingThis
              ? SizedBox(
                  width: 20.w,
                  height: 20.w,
                  child: CircularProgressIndicator(
                    color: activeBorderColor,
                    strokeWidth: 2.2,
                  ),
                )
              : Opacity(
                  opacity: isEnabledLook ? 1.0 : 0.55,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Image.asset(
                        imagePath,
                        width: 22.w,
                        height: 22.w,
                        fit: BoxFit.contain,
                      ),
                      SizedBox(width: 8.w),
                      Flexible(
                        child: TrText(
                          label,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.inter(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFF0E1726),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: SizedBox(
          height: 812.h > MediaQuery.of(context).size.height
              ? 812.h
              : MediaQuery.of(context).size.height,
          child: Column(
            children: [
              // Header Section with Gradient & Logo
              Expanded(
                flex: 38,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    // Gradient background
                    Container(
                      width: double.infinity,
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment(-0.6, -0.8),
                          end: Alignment(0.6, 0.8),
                          colors: [
                            Color(0xFF133E80),
                            Color(0xFF0C538E),
                            Color(0xFF086C96),
                            Color(0xFF039690),
                          ],
                          stops: [0.0, 0.5105, 0.6619, 1.0],
                        ),
                      ),
                      child: Image.asset(
                        'assets/login_images/background.png',
                        fit: BoxFit.cover,
                        alignment: Alignment.topCenter,
                      ),
                    ),

                    // Header content: TrueChit pill + Headline + Subtitle
                    SafeArea(
                      bottom: false,
                      child: Stack(
                        children: [
                          if (Navigator.canPop(context))
                            Positioned(
                              top: 8.h,
                              left: 8.w,
                              child: IconButton(
                                onPressed: () => Navigator.pop(context),
                                icon: Icon(
                                  Icons.arrow_back_ios_new_rounded,
                                  size: 20.sp,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          Align(
                            alignment: Alignment.topCenter,
                            child: Padding(
                              padding: EdgeInsets.symmetric(horizontal: 24.w),
                              child: Column(
                                children: [
                                  SizedBox(height: 30.h),
                                  // TrueChit Logo Pill
                                  Image.asset(
                                    width: 140.w,
                                    'assets/login_images/logo_with_name.png',
                                    height: 45.h,
                                  ),
                                  SizedBox(height: 30.h),
                                  // Headline
                                  TrText(
                                    'Your Chit Journey\nStarts Here',
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.inter(
                                      fontSize: 28.sp,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                      height: 1.4,
                                    ),
                                  ),
                                  SizedBox(height: 20.h),
                                  // Subtitle
                                  TrText(
                                    'Enter your mobile number to continue',
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.inter(
                                      fontSize: 16.sp,
                                      fontWeight: FontWeight.w400,
                                      color: const Color(0xE6FFFFFF),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Wave Transition to White Section
                    Positioned(
                      bottom: -1,
                      left: 0,
                      right: 0,
                      child: ClipPath(
                        clipper: WaveClipper(),
                        child: Container(height: 48.h, color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),

              // White Card Section (Form controls)
              Expanded(
                flex: 52,
                child: Container(
                  color: Colors.white,
                  padding: EdgeInsets.symmetric(horizontal: 24.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TrText(
                        'Log in',
                        style: GoogleFonts.inter(
                          fontSize: 20.sp,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF0E1726),
                        ),
                      ),
                      SizedBox(height: 16.h),

                      // Mobile number input field
                      Container(
                        height: 48.h,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16.r),
                          border: Border.all(
                            color: const Color(0xFFD5DCED),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            // Country Code selector
                            Padding(
                              padding: EdgeInsets.only(left: 14.w),
                              child: Row(
                                children: [
                                  Text(
                                    '+91',
                                    style: GoogleFonts.inter(
                                      fontSize: 14.sp,
                                      fontWeight: FontWeight.w600,
                                      color: const Color(0xFF0E1726),
                                    ),
                                  ),
                                  SizedBox(width: 4.w),
                                  Icon(
                                    Icons.keyboard_arrow_down,
                                    size: 16.sp,
                                    color: const Color(0xFF0E1726),
                                  ),
                                ],
                              ),
                            ),
                            // Divider
                            Container(
                              width: 1.w,
                              height: 24.h,
                              color: const Color(0xFFE2E8F0),
                              margin: EdgeInsets.symmetric(horizontal: 12.w),
                            ),
                            // Number TextField
                            Expanded(
                              child: TextField(
                                controller: _phoneController,
                                keyboardType: TextInputType.phone,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                  LengthLimitingTextInputFormatter(10),
                                ],
                                style: GoogleFonts.inter(
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w500,
                                  color: const Color(0xFF0F172A),
                                ),
                                decoration: InputDecoration(
                                  border: InputBorder.none,
                                  hintText:
                                      context.tr('Enter your mobile number'),
                                  hintStyle: GoogleFonts.inter(
                                    fontSize: 14.sp,
                                    color: const Color(0xFF9BA6B7),
                                  ),
                                  isDense: true,
                                  contentPadding: EdgeInsets.symmetric(
                                    vertical: 14.h,
                                  ),
                                ),
                              ),
                            ),
                            if (_isCheckingMobile)
                              Padding(
                                padding: EdgeInsets.only(right: 14.w),
                                child: SizedBox(
                                  width: 16.w,
                                  height: 16.w,
                                  child: const CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Color(0xFF15468D),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),

                      SizedBox(height: 12.h),
                      TrText(
                        'We will send a 6-digit OTP to verify this number.',
                        style: GoogleFonts.inter(
                          fontSize: 12.sp,
                          color: const Color(0xFF64748B),
                        ),
                      ),

                      SizedBox(height: 14.h),

                      // Referral code section (only shown for newly registered numbers)
                      AnimatedCrossFade(
                        duration: const Duration(milliseconds: 220),
                        sizeCurve: Curves.easeInOut,
                        crossFadeState: _showReferralSection
                            ? CrossFadeState.showSecond
                            : CrossFadeState.showFirst,
                        firstChild: const SizedBox(width: double.infinity),
                        secondChild: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Referral code checkbox
                            InkWell(
                              onTap: () {
                                setState(() {
                                  _hasReferralCode = !_hasReferralCode;
                                  if (!_hasReferralCode) {
                                    _clearReferralBoxes();
                                  }
                                });
                              },
                              borderRadius: BorderRadius.circular(8.r),
                              child: Padding(
                                padding: EdgeInsets.symmetric(vertical: 4.h),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    SizedBox(
                                      width: 20.w,
                                      height: 20.w,
                                      child: Checkbox(
                                        value: _hasReferralCode,
                                        onChanged: (val) {
                                          setState(() {
                                            _hasReferralCode = val ?? false;
                                            if (!_hasReferralCode) {
                                              _clearReferralBoxes();
                                            }
                                          });
                                        },
                                        activeColor: const Color(0xFF15468D),
                                        checkColor: Colors.white,
                                        side: const BorderSide(
                                          color: Color(0xFF64748B),
                                          width: 1,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(4.r),
                                        ),
                                        materialTapTargetSize:
                                            MaterialTapTargetSize.shrinkWrap,
                                      ),
                                    ),
                                    SizedBox(width: 10.w),
                                    Flexible(
                                      child: TrText(
                                        'I had a referral code',
                                        style: GoogleFonts.inter(
                                          fontSize: 14.sp,
                                          fontWeight: FontWeight.w600,
                                          color: const Color(0xFF15468D),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),

                            // Conditional 6-Box Referral Code Field
                            AnimatedCrossFade(
                              duration: const Duration(milliseconds: 220),
                              sizeCurve: Curves.easeInOut,
                              crossFadeState: _hasReferralCode
                                  ? CrossFadeState.showSecond
                                  : CrossFadeState.showFirst,
                              firstChild:
                                  const SizedBox(width: double.infinity),
                              secondChild: Padding(
                                padding: EdgeInsets.only(top: 12.h),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: List.generate(6, (index) {
                                    final isFocused =
                                        _referralBoxFocusNodes[index].hasFocus;
                                    final hasValue =
                                        _referralBoxControllers[index]
                                            .text
                                            .isNotEmpty;
                                    return KeyboardListener(
                                      focusNode:
                                          _referralBoxListenerNodes[index],
                                      onKeyEvent: (event) =>
                                          _onReferralKeyDown(event, index),
                                      child: Container(
                                        width: 44.w,
                                        height: 44.h,
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius:
                                              BorderRadius.circular(10.r),
                                          border: Border.all(
                                            color: (isFocused || hasValue)
                                                ? AppColors.primaryBlue
                                                : const Color(0xFFBDC1C7),
                                            width: 1.0,
                                          ),
                                        ),
                                        alignment: Alignment.center,
                                        child: TextField(
                                          controller:
                                              _referralBoxControllers[index],
                                          focusNode:
                                              _referralBoxFocusNodes[index],
                                          textAlign: TextAlign.center,
                                          keyboardType: TextInputType.text,
                                          textCapitalization:
                                              TextCapitalization.characters,
                                          inputFormatters: [
                                            FilteringTextInputFormatter.allow(
                                              RegExp(r'[A-Za-z0-9]'),
                                            ),
                                            _UpperCaseTextFormatter(),
                                          ],
                                          style: GoogleFonts.inter(
                                            fontSize: 16.sp,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.primaryBlue,
                                          ),
                                          decoration: const InputDecoration(
                                            border: InputBorder.none,
                                            contentPadding: EdgeInsets.zero,
                                          ),
                                          onChanged: (val) =>
                                              _onReferralBoxChanged(val, index),
                                        ),
                                      ),
                                    );
                                  }),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: 20.h),

                      TrText(
                        'Send OTP via',
                        style: GoogleFonts.inter(
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF0E1726),
                        ),
                      ),
                      SizedBox(height: 15.h),

                      // Send OTP Buttons: SMS (s_type: 1) and WhatsApp (s_type: 2)
                      Row(
                        children: [
                          _buildSendOtpButton(
                            sType: 1,
                            label: 'SMS',
                            imagePath: 'assets/login_images/sms.png',
                            activeBorderColor: const Color(0xFF15468D),
                          ),
                          SizedBox(width: 12.w),
                          _buildSendOtpButton(
                            sType: 2,
                            label: 'Whatsapp',
                            imagePath: 'assets/login_images/whatsapp.png',
                            activeBorderColor: const Color(0xFF16A34A),
                          ),
                        ],
                      ),

                      const Spacer(),

                      // Terms and Privacy Policy
                      Center(
                        child: Padding(
                          padding: EdgeInsets.only(bottom: 24.h, left: 8.w, right: 8.w),
                          child: RichText(
                            textAlign: TextAlign.center,
                            text: TextSpan(
                              style: GoogleFonts.inter(
                                fontSize: context.scaledFontSize(13.sp),
                                color: const Color(0xFF64748B),
                                height: 1.6,
                              ),
                              children: [
                                TextSpan(
                                  text: context.tr(
                                    'By continuing you agree to our ',
                                  ),
                                ),
                                TextSpan(
                                  text: '${context.tr('Terms & Conditions')} ',
                                  style: const TextStyle(color: Color(0xFF079F9C)),
                                  recognizer: _termsRecognizer,
                                ),
                                TextSpan(text: '${context.tr('and')} '),
                                TextSpan(
                                  text: context.tr('Privacy Policy'),
                                  style: const TextStyle(color: Color(0xFF079F9C)),
                                  recognizer: _privacyRecognizer,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Wave clipper for header transition matching figma design
class WaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    Path path = Path();
    path.moveTo(0, size.height * 0.4);
    path.quadraticBezierTo(
      size.width * 0.25,
      0,
      size.width * 0.5,
      size.height * 0.35,
    );
    path.quadraticBezierTo(
      size.width * 0.75,
      size.height * 0.7,
      size.width,
      size.height * 0.4,
    );
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}

// ==========================================
// OTP Verification Bottom Sheet (Modal)
// ==========================================
class OtpVerificationBottomSheet extends StatefulWidget {
  final String phoneNumber;
  final String? referralCode;
  final int? ledCat;
  final int sType;

  const OtpVerificationBottomSheet({
    super.key,
    required this.phoneNumber,
    this.referralCode,
    this.ledCat,
    this.sType = 1,
  });

  @override
  State<OtpVerificationBottomSheet> createState() =>
      _OtpVerificationBottomSheetState();
}

class _OtpVerificationBottomSheetState
    extends State<OtpVerificationBottomSheet>
    with CodeAutoFill {
  final List<TextEditingController> _otpControllers = List.generate(
    6,
    (_) => TextEditingController(),
  );
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());

  int _resendTimerSeconds = 23;
  Timer? _timer;
  Timer? _verifiedNavTimer;
  bool _isLoading = false;
  bool _isResending = false;
  bool _isVerified = false;
  bool _hasNavigated = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _startTimer();
    if (widget.sType == 1) {
      _startSmsListener();
    }
    // Auto-focus first box
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_focusNodes[0].canRequestFocus) {
        _focusNodes[0].requestFocus();
      }
    });
  }

  Future<void> _startSmsListener() async {
    try {
      await SmsAutoFill().unregisterListener();
    } catch (_) {}
    try {
      listenForCode(smsCodeRegexPattern: r'\b\d{6}\b');
    } catch (e) {
      debugPrint('SmsAutoFill listenForCode error: $e');
    }
  }

  @override
  void codeUpdated() {
    final rawCode = code;
    if (!mounted || rawCode == null || rawCode.isEmpty) return;
    final clean = rawCode.replaceAll(RegExp(r'\D'), '');
    if (clean.isEmpty) return;
    _applyOtpCode(clean, autoSubmit: true);
  }

  void _applyOtpCode(String cleanDigits, {bool autoSubmit = false}) {
    final codeToApply =
        cleanDigits.length > 6 ? cleanDigits.substring(0, 6) : cleanDigits;
    for (int i = 0; i < 6; i++) {
      final char = i < codeToApply.length ? codeToApply[i] : '';
      _otpControllers[i].value = TextEditingValue(
        text: char,
        selection: TextSelection.collapsed(offset: char.length),
      );
    }

    if (codeToApply.length >= 6) {
      FocusScope.of(context).unfocus();
    } else {
      _focusNodes[codeToApply.length].requestFocus();
    }

    setState(() {
      _errorMessage = null;
    });

    if (autoSubmit &&
        codeToApply.length == 6 &&
        !_isLoading &&
        !_isVerified) {
      _verifyOtp();
    }
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() {
      _resendTimerSeconds = 23;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_resendTimerSeconds > 0) {
        setState(() {
          _resendTimerSeconds--;
        });
      } else {
        _timer?.cancel();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _verifiedNavTimer?.cancel();
    try {
      cancel();
      SmsAutoFill().unregisterListener();
    } catch (_) {}
    for (var c in _otpControllers) {
      c.dispose();
    }
    for (var f in _focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  String get _otpCode => _otpControllers.map((c) => c.text).join();

  bool get _isOtpComplete => _otpCode.length == 6;

  void _onOtpChanged(String value, int index) {
    final clean = value.replaceAll(RegExp(r'\D'), '');
    if (clean.isNotEmpty) {
      if (clean.length >= 3) {
        // Handle paste or OS autofill of full OTP
        _applyOtpCode(clean, autoSubmit: clean.length >= 6);
        return;
      }
      if (clean.length == 2) {
        // Keep only the newly entered digit in this single box
        final latestChar = clean.substring(clean.length - 1);
        _otpControllers[index].value = TextEditingValue(
          text: latestChar,
          selection: const TextSelection.collapsed(offset: 1),
        );
      }
      if (index < 5) {
        _focusNodes[index + 1].requestFocus();
      } else {
        _focusNodes[index].unfocus();
      }
    }
    _errorMessage = null;
    setState(() {});
  }

  void _onKeyDown(KeyEvent event, int index) {
    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.backspace) {
      if (_otpControllers[index].text.isEmpty && index > 0) {
        _focusNodes[index - 1].requestFocus();
        _otpControllers[index - 1].clear();
        _errorMessage = null;
        setState(() {});
      }
    }
  }

  Future<void> _resendOtp() async {
    if (_isResending) return;
    setState(() {
      _isResending = true;
      _errorMessage = null;
    });

    final result = await LoginApi.sendOtp(
      mobile: widget.phoneNumber,
      referrerCode: widget.referralCode,
      ledCat: widget.ledCat,
      sType: widget.sType,
    );

    if (!mounted) return;

    setState(() {
      _isResending = false;
    });

    final hasError = result['error'] == true || result['error'] == 'true';
    if (hasError) {
      setState(() {
        _errorMessage = (result['error_msg'] ??
                result['message'] ??
                'Failed to resend OTP.')
            .toString();
      });
    } else {
      final otpSent = result['otp_sent'];
      final otpError = (result['otp_error'] ?? '').toString().trim();
      if ((otpSent == false || otpSent == 'false') && otpError.isNotEmpty) {
        setState(() {
          _errorMessage = otpError;
        });
      }
      _startTimer();
      if (widget.sType == 1) {
        _startSmsListener();
      }
    }
  }

  Future<void> _verifyOtp() async {
    if (!_isOtpComplete || _isLoading) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final result = await LoginApi.verifyOtp(
      mobile: widget.phoneNumber,
      otp: _otpCode,
    );

    if (!mounted) return;

    final hasError = result['error'] == true || result['error'] == 'true';
    if (!hasError) {
      setState(() {
        _isLoading = false;
        _isVerified = true;
      });
      _verifiedNavTimer?.cancel();
      _verifiedNavTimer = Timer(
        const Duration(milliseconds: 800),
        _navigateToDestination,
      );
    } else {
      setState(() {
        _isLoading = false;
        _errorMessage = (result['message'] ??
                result['error_msg'] ??
                'Invalid OTP. Please try again.')
            .toString();
      });
    }
  }

  Future<void> _navigateToDestination() async {
    _verifiedNavTimer?.cancel();
    if (!mounted || _hasNavigated) return;
    _hasNavigated = true;

    final navigator = Navigator.of(context);
    final resolvedLedCat = await AppSessionService.getLedCat() ?? widget.ledCat;
    if (resolvedLedCat != null && resolvedLedCat > 0) {
      await AppSessionService.setLedCat(resolvedLedCat);
    }

    if (!mounted) return;

    if (resolvedLedCat == AppSessionService.ledCatCompanyRegister) {
      CompanyRegistrationData? existingCompany;
      final isNew = await AppSessionService.isNewUser();
      var dashboardReached = await AppSessionService.isCompanyDashboardReached();
      if (!dashboardReached && !isNew) {
        final userRes = await CommonFormApi.selectCurrentUser();
        final record = userRes['record'];
        if (record is Map<String, dynamic>) {
          final parsed = CompanyRegistrationData.fromApiMap(record);
          if (parsed.companyName.trim().isNotEmpty &&
              parsed.registrationNumber.trim().isNotEmpty) {
            existingCompany = parsed;
            dashboardReached = true;
          }
        }
      }

      if (!mounted) return;
      navigator.pop();
      if (dashboardReached) {
        navigator.pushAndRemoveUntil(
          SmoothPageRoute(
            settings: const RouteSettings(name: '/company_dashboard'),
            builder: (context) =>
                CompanyDashboardScreen(registrationData: existingCompany),
          ),
          (route) => false,
        );
      } else {
        navigator.pushAndRemoveUntil(
          SmoothPageRoute(builder: (context) => const Step1Screen()),
          (route) => false,
        );
      }
    } else if (resolvedLedCat == AppSessionService.ledCatJoinChit) {
      navigator.pop();
      navigator.pushAndRemoveUntil(
        SmoothPageRoute(
          settings: const RouteSettings(name: '/join_chit_home'),
          builder: (context) => const JoinChitHomeScreen(),
        ),
        (route) => false,
      );
    } else {
      navigator.pop();
      navigator.pushAndRemoveUntil(
        SmoothPageRoute(
          builder: (context) => const CategorySelectionScreen(),
        ),
        (route) => false,
      );
    }
  }

  String _formatPhoneNumber(String num) {
    if (num.length == 10) {
      return '+91 ${num.substring(0, 5)} ${num.substring(5)}';
    }
    return '+91 $num';
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 20.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
          boxShadow: [
            BoxShadow(
              color: const Color(0x1F000000),
              blurRadius: 20,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: _isVerified ? _buildVerifiedState() : _buildInputState(),
      ),
    );
  }

  // State 1, 2, 3: Verify OTP Input / Loading State
  Widget _buildInputState() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Top Row: Title + Close Icon
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                decoration: const BoxDecoration(shape: BoxShape.circle),
                child: Icon(
                  Icons.close,
                  size: 20.sp,
                  color: const Color(0xFF334155),
                ),
              ),
            ),
          ],
        ),
        RichText(
              text: TextSpan(
                style: GoogleFonts.inter(
                  fontSize: context.scaledFontSize(24.sp),
                  fontWeight: FontWeight.w700,
                ),
                children: [
                  TextSpan(
                    text: '${context.tr('Verify')} ',
                    style: const TextStyle(color: AppColors.primaryBlue),
                  ),
                  TextSpan(
                    text: context.tr('your number'),
                    style: const TextStyle(color: AppColors.teal),
                  ),
                ],
              ),
            ),
        SizedBox(height: 12.h),

        // Subtitle & Phone Number with "Change"
        TrText(
          widget.sType == 2
              ? 'Enter the 6-digit code sent via WhatsApp to'
              : 'Enter the 6-digit code sent via SMS to',
          style: GoogleFonts.inter(
            fontSize: 12.sp,
            color: const Color(0xFF687C98),
          ),
        ),
        SizedBox(height: 6.h),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              _formatPhoneNumber(widget.phoneNumber),
              style: GoogleFonts.inter(
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.primaryBlue,
              ),
            ),
            SizedBox(width: 8.w),
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: TrText(
                'Change',
                style: GoogleFonts.inter(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.teal,
                ),
              ),
            ),
          ],
        ),

        SizedBox(height: 24.h),

        // 6 OTP Pin Input Boxes
        AutofillGroup(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(6, (index) {
              final isFocused = _focusNodes[index].hasFocus;
              final hasValue = _otpControllers[index].text.isNotEmpty;
              return KeyboardListener(
                focusNode: FocusNode(),
                onKeyEvent: (event) => _onKeyDown(event, index),
                child: Container(
                  width: 44.w,
                  height: 48.h,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10.r),
                    border: Border.all(
                      color: (isFocused || hasValue)
                          ? AppColors.primaryBlue
                          : const Color(0xFFBDC1C7),
                      width: 1.0,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: TextField(
                    controller: _otpControllers[index],
                    focusNode: _focusNodes[index],
                    textAlign: TextAlign.center,
                    keyboardType: TextInputType.number,
                    autofillHints: index == 0
                        ? const [AutofillHints.oneTimeCode]
                        : null,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    style: GoogleFonts.inter(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryBlue,
                    ),
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.zero,
                    ),
                    onChanged: (val) => _onOtpChanged(val, index),
                  ),
                ),
              );
            }),
          ),
        ),

        SizedBox(height: 18.h),

        if (_errorMessage != null) ...[
          TrText(
            _errorMessage!,
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              fontSize: 12.sp,
              fontWeight: FontWeight.w500,
              color: const Color(0xFFDC2626),
            ),
          ),
          SizedBox(height: 12.h),
        ],

        // Resend Timer
        if (_resendTimerSeconds > 0)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TrText('Resend code in  ',
              style: GoogleFonts.inter(fontSize: 12.sp, color: Color(0xFF64748B)),
              ),
              Text(
                '00:${_resendTimerSeconds.toString().padLeft(2, '0')}',
                style: GoogleFonts.inter(
                  fontSize: 12.sp,
                  color: AppColors.primaryBlue,
                  fontWeight: FontWeight.w600
                ),
              ),
            ],
          )
        else
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TrText(
                "Didn't receive code? ",
                style: GoogleFonts.inter(
                  fontSize: 12.sp,
                  color: const Color(0xFF64748B),
                ),
              ),
              GestureDetector(
                onTap: _isResending ? null : _resendOtp,
                child: TrText(
                  _isResending ? 'Sending...' : 'Resend',
                  style: GoogleFonts.inter(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.teal,
                  ),
                ),
              ),
            ],
          ),

        SizedBox(height: 22.h),

        // Verify Button (with loading spinner state)
        SizedBox(
          width: double.infinity,
          height: 44.h,
          child: ElevatedButton(
            onPressed: (_isOtpComplete && !_isLoading) ? _verifyOtp : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: _isOtpComplete
                  ? AppColors.primaryBlue
                  : const Color(0xFFE0E7ED),
              foregroundColor: _isOtpComplete
                  ? Colors.white
                  : const Color(0xFF687C98),
              disabledBackgroundColor: const Color(0xFFE0E7ED),
              disabledForegroundColor: const Color(0xFF687C98),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24.r),
              ),
            ),
            child: _isLoading
                ? SizedBox(
                    width: 22.w,
                    height: 22.w,
                    child: const CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2.5,
                    ),
                  )
                : TrText(
                    'Verify',
                    style: GoogleFonts.inter(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
          ),
        ),
        SizedBox(height: 8.h),
      ],
    );
  }

  // State 4: Number Verified Success State (auto-navigates to destination)
  Widget _buildVerifiedState() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Top Row: Close Icon
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            GestureDetector(
              onTap: _navigateToDestination,
              child: Icon(
                Icons.close,
                size: 20.sp,
                color: const Color(0xFF173B70),
              ),
            ),
          ],
        ),

        SizedBox(height: 8.h),

        // Big Green Checkmark
        Image.asset('assets/login_images/tick.png', height: 66.h, width: 66.w,),

        SizedBox(height: 20.h),

        // Number Verified Title
        RichText(
          text: TextSpan(
            style: GoogleFonts.inter(
              fontSize: context.scaledFontSize(24.sp),
              fontWeight: FontWeight.w700,
            ),
            children: [
              TextSpan(
                text: '${context.tr('Number')} ',
                style: const TextStyle(color: AppColors.primaryBlue),
              ),
              TextSpan(
                text: context.tr('Verified'),
                style: const TextStyle(color: AppColors.teal),
              ),
            ],
          ),
        ),

        SizedBox(height: 10.h),

        // Subtitle
        TrText(
          "You're all set! Welcome to True Chit.",
          textAlign: TextAlign.center,
          style: GoogleFonts.inter(
            fontSize: 12.sp,
            color: const Color(0xFF64748B),
          ),
        ),

        SizedBox(height: 20.h),
      ],
    );
  }
}

class _UpperCaseTextFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    return newValue.copyWith(text: newValue.text.toUpperCase());
  }
}
