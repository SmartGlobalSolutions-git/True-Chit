import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import '../../constants/app_colors.dart';
import '../../login_sections/login_screen.dart';
import '../../services/app_session_service.dart';
import '../../services/common_form_api.dart';
import '../../services/profile_image_crop_helper.dart';
import '../../widgets/dotted_border.dart';
import 'registration_model.dart';
import 'registration_stepper.dart';
import 'step2.dart';
import 'package:true_chit/widgets/smooth_page_route.dart';
import 'package:true_chit/widgets/tr_text.dart';

class Step1Screen extends StatefulWidget {
  final CompanyRegistrationData? initialData;

  const Step1Screen({super.key, this.initialData});

  @override
  State<Step1Screen> createState() => _Step1ScreenState();
}

class _Step1ScreenState extends State<Step1Screen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _authorizedPersonController;
  late final TextEditingController _companyNameController;

  late CompanyRegistrationData _registrationData;
  String? _logoPath;
  String? _logoUrl;
  String? _logoName;
  bool _logoError = false;
  bool _isLoadingInitial = false;

  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _registrationData = widget.initialData ?? CompanyRegistrationData();
    _authorizedPersonController = TextEditingController(
      text: _registrationData.authorizedPerson,
    );
    _companyNameController = TextEditingController(
      text: _registrationData.companyName,
    );
    _logoPath = _registrationData.logoPath;
    _logoUrl = _registrationData.logoUrl;
    _logoName = _registrationData.logoName;

    if (widget.initialData == null) {
      _loadExistingCompanyData();
    }
  }

  Future<void> _loadExistingCompanyData() async {
    setState(() => _isLoadingInitial = true);
    final res = await CommonFormApi.selectCurrentUser();
    final sessionMobile = await AppSessionService.getMobile();
    if (!mounted) return;

    final record = res['record'];
    if (record is Map<String, dynamic>) {
      final fetched = CompanyRegistrationData.fromApiMap(record);
      if (fetched.mobileNumber.isEmpty) {
        fetched.mobileNumber = sessionMobile;
      }
      _registrationData.recordId = fetched.recordId;
      if (_registrationData.mobileNumber.trim().isEmpty) {
        _registrationData.mobileNumber = fetched.mobileNumber;
      }
      if (_authorizedPersonController.text.trim().isEmpty &&
          fetched.authorizedPerson.isNotEmpty) {
        _authorizedPersonController.text = fetched.authorizedPerson;
      }
      if (_companyNameController.text.trim().isEmpty &&
          fetched.companyName.isNotEmpty) {
        _companyNameController.text = fetched.companyName;
      }
      if ((_logoPath == null || _logoPath!.isEmpty) &&
          fetched.logoUrl != null &&
          fetched.logoUrl!.isNotEmpty) {
        _logoUrl = fetched.logoUrl;
        _logoName = fetched.logoName;
      }
      if (_registrationData.email.isEmpty) {
        _registrationData.email = fetched.email;
      }
      if (_registrationData.fullAddress.isEmpty) {
        _registrationData.fullAddress = fetched.fullAddress;
      }
      if ((_registrationData.state ?? '').isEmpty) {
        _registrationData.state = fetched.state;
      }
      if ((_registrationData.district ?? '').isEmpty) {
        _registrationData.district = fetched.district;
      }
      if (_registrationData.city.isEmpty) {
        _registrationData.city = fetched.city;
      }
      if (_registrationData.pinCode.isEmpty) {
        _registrationData.pinCode = fetched.pinCode;
      }
      if (_registrationData.registrationNumber.isEmpty) {
        _registrationData.registrationNumber = fetched.registrationNumber;
      }
      if (_registrationData.panNumber.isEmpty) {
        _registrationData.panNumber = fetched.panNumber;
      }
      if (_registrationData.aadharNumber.isEmpty) {
        _registrationData.aadharNumber = fetched.aadharNumber;
      }
    } else if (_registrationData.mobileNumber.isEmpty &&
        sessionMobile.isNotEmpty) {
      _registrationData.mobileNumber = sessionMobile;
    }

    setState(() => _isLoadingInitial = false);
  }

  @override
  void dispose() {
    _authorizedPersonController.dispose();
    _companyNameController.dispose();
    super.dispose();
  }

  void _showImagePickerOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (BuildContext ctx) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TrText(
                      'Upload Company Logo',
                      style: GoogleFonts.inter(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF042247),
                      ),
                    ),
                    IconButton(
                      icon: Icon(
                        Icons.close,
                        size: 20.sp,
                        color: const Color(0xFF64748B),
                      ),
                      onPressed: () => Navigator.pop(ctx),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
                SizedBox(height: 6.h),
                TrText(
                  'Choose an option to upload the logo',
                  style: GoogleFonts.inter(
                    fontSize: 13.sp,
                    color: const Color(0xFF64748B),
                  ),
                ),
                SizedBox(height: 20.h),
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () {
                          Navigator.pop(ctx);
                          _pickImage(ImageSource.camera);
                        },
                        borderRadius: BorderRadius.circular(12.r),
                        child: Container(
                          padding: EdgeInsets.symmetric(vertical: 16.h),
                          decoration: BoxDecoration(
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          child: Column(
                            children: [
                              Container(
                                width: 44.w,
                                height: 44.w,
                                decoration: const BoxDecoration(
                                  color: Color(0xFFE3F4F6),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.camera_alt_outlined,
                                  color: const Color(0xFF006579),
                                  size: 22.sp,
                                ),
                              ),
                              SizedBox(height: 8.h),
                              TrText(
                                'Camera',
                                style: GoogleFonts.inter(
                                  fontSize: 13.sp,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF042247),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 14.w),
                    Expanded(
                      child: InkWell(
                        onTap: () {
                          Navigator.pop(ctx);
                          _pickImage(ImageSource.gallery);
                        },
                        borderRadius: BorderRadius.circular(12.r),
                        child: Container(
                          padding: EdgeInsets.symmetric(vertical: 16.h),
                          decoration: BoxDecoration(
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          child: Column(
                            children: [
                              Container(
                                width: 44.w,
                                height: 44.w,
                                decoration: const BoxDecoration(
                                  color: Color(0xFFE3F4F6),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.photo_library_outlined,
                                  color: const Color(0xFF006579),
                                  size: 22.sp,
                                ),
                              ),
                              SizedBox(height: 8.h),
                              TrText(
                                'Gallery',
                                style: GoogleFonts.inter(
                                  fontSize: 13.sp,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF042247),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 10.h),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: source,
        imageQuality: 85,
      );
      if (image == null || !mounted) return;
      final croppedPath = await ProfileImageCropHelper.cropCircleImage(
        image.path,
        toolbarTitle: context.tr('Crop Company Logo'),
      );
      if (croppedPath == null || !mounted) return;

      String resolvedLogoPath = croppedPath;
      String resolvedLogoName = CommonFormApi.extractFileName(
        croppedPath,
        fallback: image.name,
      );
      if (kIsWeb) {
        final bytes = await image.readAsBytes();
        if (bytes.isEmpty) return;
        final lowerName = image.name.toLowerCase();
        final mimeType = lowerName.endsWith('.png')
            ? 'image/png'
            : (lowerName.endsWith('.webp') ? 'image/webp' : 'image/jpeg');
        resolvedLogoPath = Uri.dataFromBytes(bytes, mimeType: mimeType).toString();
        resolvedLogoName = image.name.isNotEmpty ? image.name : 'logo.jpg';
      }

      if (!mounted) return;
      setState(() {
        _logoPath = resolvedLogoPath;
        _logoName = resolvedLogoName;
        _logoError = false;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: TrText('Failed to pick logo: $e')));
    }
  }

  void _onSaveAndContinue() {
    final isFormValid = _formKey.currentState?.validate() ?? false;
    final isLogoValid = (_logoPath != null && _logoPath!.isNotEmpty) ||
        (_logoUrl != null && _logoUrl!.isNotEmpty);

    setState(() {
      _logoError = !isLogoValid;
    });

    if (isFormValid && isLogoValid) {
      final data = _registrationData;
      data.authorizedPerson = _authorizedPersonController.text.trim();
      data.companyName = _companyNameController.text.trim();
      data.logoPath = _logoPath;
      data.logoUrl = _logoUrl;
      data.logoName = _logoName;

      Navigator.push(
        context,
        SmoothPageRoute(builder: (context) => Step2Screen(data: data)),
      );
    }
  }

  void _navigateToLogin() {
    Navigator.pushAndRemoveUntil(
      context,
      SmoothPageRoute(builder: (context) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _navigateToLogin();
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF7FAFC),
        resizeToAvoidBottomInset: false,
        body: SafeArea(
          child: GestureDetector(
            onTap: () => FocusScope.of(context).unfocus(),
            behavior: HitTestBehavior.opaque,
            child: Column(
              children: [
                // Shared Top Header & Stepper
                RegistrationHeaderStepper(
                  currentStep: 1,
                  onBack: _navigateToLogin,
                ),

              if (_isLoadingInitial)
                const LinearProgressIndicator(
                  minHeight: 2,
                  color: AppColors.teal,
                  backgroundColor: Color(0xFFE2E8F0),
                ),

              SizedBox(height: 20.h),

              // Scrollable Form Card Content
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
                          // Card Header with Icon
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
                                    'assets/company_reg/building.png',
                                  ),
                                ),
                              ),
                              SizedBox(width: 14.w),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    TrText(
                                      'Step 1 - Company Details',
                                      style: GoogleFonts.inter(
                                        fontSize: 16.sp,
                                        fontWeight: FontWeight.w700,
                                        color: const Color(0xFF042247),
                                      ),
                                    ),
                                    SizedBox(height: 3.h),
                                    TrText(
                                      'Enter your company basic information',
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
                          SizedBox(height: 10.h),
                          Divider(color: const Color(0xFFF1F5F9)),

                          SizedBox(height: 10.h),

                          // Field 1: Authorized Person Name
                          _buildLabel('Authorized Person Name'),
                          SizedBox(height: 8.h),
                          TextFormField(
                            controller: _authorizedPersonController,
                            style: GoogleFonts.inter(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w500,
                              color: const Color(0xFF0F172A),
                            ),
                            decoration: _buildInputDecoration(
                              hintText: 'Enter authorized person name',
                              prefixIcon: Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 14.w,
                                  vertical: 12.h,
                                ),
                                child: Image.asset(
                                  'assets/company_reg/person.png',
                                  width: 20.w,
                                  height: 20.w,
                                  color: const Color(0xFF94A3B8),
                                  fit: BoxFit.contain,
                                ),
                              ),
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Please enter authorized person name';
                              }
                              return null;
                            },
                          ),

                          SizedBox(height: 20.h),

                          // Field 2: Company Name
                          _buildLabel('Company Name'),
                          SizedBox(height: 8.h),
                          TextFormField(
                            controller: _companyNameController,
                            style: GoogleFonts.inter(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w500,
                              color: const Color(0xFF0F172A),
                            ),
                            decoration: _buildInputDecoration(
                              hintText: 'Enter company name',
                              prefixIcon: Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 14.w,
                                  vertical: 12.h,
                                ),
                                child: Image.asset(
                                  'assets/company_reg/building.png',
                                  width: 20.w,
                                  height: 20.w,
                                  color: Color(0xFF94A3B8),
                                  fit: BoxFit.contain,
                                ),
                              ),
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Please enter company name';
                              }
                              return null;
                            },
                          ),

                          SizedBox(height: 20.h),

                          // Field 3: Company Logo
                          _buildLabel('Company Logo'),
                          SizedBox(height: 15.h),
                          GestureDetector(
                            onTap: _showImagePickerOptions,
                            child: DottedBorder(
                              color: _logoError
                                  ? const Color(0xFFBE000C)
                                  : const Color(0xFF9BC5CB),
                              strokeWidth: 1,
                              dashPattern: const [6, 4],
                              radius: Radius.circular(16.r),
                              backgroundColor: const Color(0xFFFFFFFF),
                              child: Container(
                                width: double.infinity,
                                padding: EdgeInsets.symmetric(
                                  vertical: (_logoPath != null || _logoUrl != null)
                                      ? 14.h
                                      : 24.h,
                                  horizontal: 16.w,
                                ),
                                child: (_logoPath != null || _logoUrl != null)
                                    ? Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Stack(
                                            alignment: Alignment.topRight,
                                            children: [
                                              ClipRRect(
                                                borderRadius:
                                                    BorderRadius.circular(12.r),
                                                child: _logoPath != null
                                                    ? (kIsWeb
                                                        ? Image.network(
                                                            _logoPath!,
                                                            height: 130.h,
                                                            width:
                                                                double.infinity,
                                                            fit: BoxFit.contain,
                                                          )
                                                        : Image.file(
                                                            File(_logoPath!),
                                                            height: 130.h,
                                                            width:
                                                                double.infinity,
                                                            fit: BoxFit.contain,
                                                          ))
                                                    : Image.network(
                                                        _logoUrl!,
                                                        height: 130.h,
                                                        width: double.infinity,
                                                        fit: BoxFit.contain,
                                                        errorBuilder: (
                                                          context,
                                                          error,
                                                          stackTrace,
                                                        ) =>
                                                            Container(
                                                          height: 100.h,
                                                          width:
                                                              double.infinity,
                                                          alignment:
                                                              Alignment.center,
                                                          child: Icon(
                                                            Icons
                                                                .image_outlined,
                                                            size: 42.sp,
                                                            color: const Color(
                                                              0xFF006579,
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                              ),
                                              Positioned(
                                                top: 6.h,
                                                right: 6.w,
                                                child: Container(
                                                  padding: EdgeInsets.all(6.w),
                                                  decoration: BoxDecoration(
                                                    color: const Color(
                                                      0xFF006579,
                                                    ),
                                                    shape: BoxShape.circle,
                                                    boxShadow: [
                                                      BoxShadow(
                                                        color: Colors.black
                                                            .withValues(
                                                              alpha: 0.15,
                                                            ),
                                                        blurRadius: 4,
                                                      ),
                                                    ],
                                                  ),
                                                  child: Icon(
                                                    Icons.edit,
                                                    color: Colors.white,
                                                    size: 14.sp,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          SizedBox(height: 10.h),
                                          TrText(
                                            _logoName ?? 'Selected Logo',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            textAlign: TextAlign.center,
                                            style: GoogleFonts.inter(
                                              fontSize: 13.sp,
                                              fontWeight: FontWeight.w600,
                                              color: const Color(0xFF006579),
                                            ),
                                          ),
                                          SizedBox(height: 2.h),
                                          TrText(
                                            'Tap to change image',
                                            style: GoogleFonts.inter(
                                              fontSize: 11.sp,
                                              color: const Color(0xFF94A3B8),
                                            ),
                                          ),
                                        ],
                                      )
                                    : Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Container(
                                            width: 52.w,
                                            height: 52.w,
                                            decoration: const BoxDecoration(
                                              color: Color(0xFFE3F4F6),
                                              shape: BoxShape.circle,
                                            ),
                                            child: Center(
                                              child: Image.asset(
                                                'assets/company_reg/cloud.png',
                                                width: 26.w,
                                                height: 26.w,
                                                fit: BoxFit.contain,
                                              ),
                                            ),
                                          ),
                                          SizedBox(height: 12.h),
                                          TrText(
                                            'Upload Company Logo',
                                            textAlign: TextAlign.center,
                                            style: GoogleFonts.inter(
                                              fontSize: 14.sp,
                                              fontWeight: FontWeight.w600,
                                              color: const Color(0xFF0F172A),
                                            ),
                                          ),
                                          SizedBox(height: 4.h),
                                          TrText(
                                            'JPG, PNG or SVG (Max. 2MB)',
                                            style: GoogleFonts.inter(
                                              fontSize: 12.sp,
                                              color: const Color(0xFF94A3B8),
                                            ),
                                          ),
                                        ],
                                      ),
                              ),
                            ),
                          ),
                          if (_logoError)
                            Padding(
                              padding: EdgeInsets.only(top: 6.h, left: 4.w),
                              child: TrText(
                                'Please upload company logo',
                                style: GoogleFonts.inter(
                                  fontSize: 12.sp,
                                  color: const Color(0xFFBE000C),
                                ),
                              ),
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
                    top: BorderSide(
                      color: Color(0xFFEDF2F7),
                      width: 1,
                    ),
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
      ),
    );
  }

  Widget _buildLabel(String text) {
    return RichText(
      text: TextSpan(
        text: context.tr(text),
        style: GoogleFonts.inter(
          fontSize: 14.sp,
          fontWeight: FontWeight.w600,
          color: const Color(0xFF042247),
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
    required Widget prefixIcon,
  }) {
    return InputDecoration(
      hintText: context.tr(hintText),
      hintStyle: GoogleFonts.inter(
        fontSize: 14.sp,
        color: const Color(0xFF94A3B8),
      ),
      prefixIcon: prefixIcon,
      prefixIconConstraints: BoxConstraints(
        minWidth: 44.w,
        minHeight: 44.h,
      ),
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
