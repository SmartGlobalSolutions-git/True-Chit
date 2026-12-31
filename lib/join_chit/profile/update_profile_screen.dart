import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import '../../services/app_session_service.dart';
import '../../services/common_form_api.dart';
import '../../services/profile_image_crop_helper.dart';
import '../../widgets/area_cascade_dropdowns.dart';
import '../../widgets/gradient_wave_profile_header.dart';
import 'package:true_chit/widgets/tr_text.dart';

class UpdateProfileScreen extends StatefulWidget {
  final String initialName;
  final String initialPhone;
  final Map<String, dynamic>? initialRecord;

  const UpdateProfileScreen({
    super.key,
    this.initialName = '',
    this.initialPhone = '',
    this.initialRecord,
  });

  @override
  State<UpdateProfileScreen> createState() => _UpdateProfileScreenState();
}

class _UpdateProfileScreenState extends State<UpdateProfileScreen>
    with SingleTickerProviderStateMixin {
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _emailController;
  late final TextEditingController _addressController;
  late final TextEditingController _districtController;
  late final TextEditingController _cityController;
  late final TextEditingController _stateController;
  late final TextEditingController _pincodeController;
  late final AnimationController _waveController;
  File? _selectedImage;
  String? _existingLogoUrl;
  String? _recordId;
  String _existingOwnerName = '';
  String _existingRegNo = '';
  String _existingPanNo = '';
  String _existingAadharNo = '';
  bool _isLoading = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName);
    _phoneController = TextEditingController(text: widget.initialPhone);
    _emailController = TextEditingController();
    _addressController = TextEditingController();
    _districtController = TextEditingController();
    _cityController = TextEditingController();
    _stateController = TextEditingController();
    _pincodeController = TextEditingController();
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();

    if (widget.initialRecord != null) {
      _applyRecord(widget.initialRecord!);
    } else {
      _fetchProfileRecord();
    }
  }

  String _cleanStr(dynamic val) {
    if (val == null) return '';
    final s = '$val'.trim();
    return s.toLowerCase() == 'null' ? '' : s;
  }

  void _applyRecord(Map<String, dynamic> record) {
    final id = _cleanStr(record['id']);
    if (id.isNotEmpty) _recordId = id;
    final name = _cleanStr(record['name']);
    if (name.isNotEmpty) _nameController.text = name;
    final phone = _cleanStr(record['mobile_no']);
    if (phone.isNotEmpty) _phoneController.text = phone;
    final email = _cleanStr(record['email']);
    if (email.isNotEmpty) _emailController.text = email;
    final address = _cleanStr(record['address']);
    if (address.isNotEmpty) _addressController.text = address;
    final district = _cleanStr(record['district']);
    if (district.isNotEmpty) _districtController.text = district;
    final city = _cleanStr(record['city']);
    if (city.isNotEmpty) _cityController.text = city;
    final state = _cleanStr(record['state']);
    if (state.isNotEmpty) _stateController.text = state;
    final pincode = _cleanStr(record['pincode']);
    if (pincode.isNotEmpty) _pincodeController.text = pincode;
    _existingOwnerName = _cleanStr(record['owner_name']);
    _existingRegNo = _cleanStr(record['reg_no']);
    _existingPanNo = _cleanStr(record['pan_no']);
    _existingAadharNo = _cleanStr(record['aadhar_no']);
    _existingLogoUrl = CommonFormApi.resolveMediaUrl(_cleanStr(record['logo']));
  }

  Future<void> _fetchProfileRecord() async {
    setState(() => _isLoading = true);
    final sessionMobile = (await AppSessionService.getMobile()).trim();
    final res = await CommonFormApi.selectCurrentUser();
    if (!mounted) return;

    final record = res['record'];
    if (record is Map<String, dynamic>) {
      _applyRecord(record);
    }
    if (_phoneController.text.trim().isEmpty && sessionMobile.isNotEmpty) {
      _phoneController.text = sessionMobile;
    }
    setState(() => _isLoading = false);
  }

  @override
  void dispose() {
    _waveController.dispose();
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    _districtController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _pincodeController.dispose();
    super.dispose();
  }

  Future<void> _pickProfileImage() async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );
      if (picked == null || !mounted) return;
      final croppedPath = await ProfileImageCropHelper.cropCircleImage(
        picked.path,
        toolbarTitle: context.tr('Crop Profile Photo'),
      );
      if (croppedPath != null && mounted) {
        setState(() {
          _selectedImage = File(croppedPath);
        });
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: TrText('Failed to pick profile photo: $e')),
      );
    }
  }

  Future<void> _onSave() async {
    if (_isSaving) return;
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: TrText(
            'Please enter your full name.',
            style: GoogleFonts.inter(fontSize: 13.sp),
          ),
          backgroundColor: const Color(0xFFDC2626),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() => _isSaving = true);

    final fields = <String, String>{
      'name': name,
      'mobile_no': _phoneController.text.trim(),
      'email': _emailController.text.trim(),
      'address': _addressController.text.trim(),
      'district': _districtController.text.trim(),
      'city': _cityController.text.trim(),
      'state': _stateController.text.trim(),
      'pincode': _pincodeController.text.trim(),
      'owner_name': _existingOwnerName,
      'reg_no': _existingRegNo,
      'pan_no': _existingPanNo,
      'aadhar_no': _existingAadharNo,
    };

    final result = await CommonFormApi.saveUserForm(
      recordId: _recordId,
      fields: fields,
      files: <String, String?>{
        'logo': _selectedImage?.path,
      },
    );

    if (!mounted) return;
    setState(() => _isSaving = false);

    final hasError = result['error'] == true || result['error'] == 'true';
    if (hasError) {
      final errorMsg = (result['message'] ??
              result['error_msg'] ??
              'Unable to update profile. Please try again.')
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

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: TrText(
          (result['message'] ?? 'Profile updated successfully!').toString(),
          style: GoogleFonts.inter(fontSize: 13.sp),
        ),
        backgroundColor: const Color(0xFF16A34A),
        behavior: SnackBarBehavior.floating,
      ),
    );
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 20.sp,
            color: const Color(0xFF172B4D),
          ),
        ),
        titleSpacing: 0,
        surfaceTintColor: Colors.transparent,
        title: TrText(
          'Update Profile',
          style: GoogleFonts.inter(
            fontSize: 18.sp,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF172B4D),
          ),
        ),
        centerTitle: false,
      ),
      body: SafeArea(
        child: Column(
          children: [
            if (_isLoading)
              const LinearProgressIndicator(
                minHeight: 2,
                color: Color(0xFF089197),
                backgroundColor: Color(0xFFE2E8F0),
              ),
            Expanded(
              child: SingleChildScrollView(
                physics: const ClampingScrollPhysics(),
                child: Column(
                  children: [
                    // Top Hero Banner with Avatar
                    _buildHeroHeader(),

                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
                      child: Column(
                        children: [
                          // Card 1: Basic Details
                          _buildBasicDetailsCard(),

                          SizedBox(height: 16.h),

                          // Card 2: Location Details
                          _buildLocationDetailsCard(),

                          SizedBox(height: 24.h),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Bottom Save Changes Button
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 16.h),
              child: SizedBox(
                width: double.infinity,
                height: 48.h,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _onSave,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF15468D),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24.r),
                    ),
                  ),
                  child: _isSaving
                      ? SizedBox(
                          width: 22.w,
                          height: 22.w,
                          child: const CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2.5,
                          ),
                        )
                      : TrText(
                          'Save Changes',
                          style: GoogleFonts.inter(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w700,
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

  Widget _buildHeroHeader() {
    final trimmedName = _nameController.text.trim();
    return GradientWaveProfileHeader(
      animation: _waveController,
      title: 'Update Profile',
      subtitle: 'Keep your profile details up to date',
      fallbackInitial: trimmedName.isNotEmpty ? trimmedName[0].toUpperCase() : 'A',
      selectedImageFile: _selectedImage,
      networkImageUrl: _existingLogoUrl,
      onPickImage: _pickProfileImage,
    );
  }

  Widget _buildBasicDetailsCard() {
    return Container(
      margin: EdgeInsets.only(top: 10.h),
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
          // Section Title
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.person_outline_rounded,
                  size: 16.sp,
                  color: const Color(0xFF15468D),
                ),
                SizedBox(width: 6.w),
                TrText(
                  'Basic Details',
                  style: GoogleFonts.inter(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF15468D),
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: 16.h),

          // Full Name *
          _buildFieldLabel('Full Name', isRequired: true),
          SizedBox(height: 6.h),
          _buildTextField(
            controller: _nameController,
            prefixIcon: Icons.person_outline_rounded,
            hintText: 'Enter your name',
          ),

          SizedBox(height: 14.h),

          // Mobile Number
          _buildFieldLabel('Mobile Number'),
          SizedBox(height: 6.h),
          _buildTextField(
            controller: _phoneController,
            prefixIcon: Icons.phone_outlined,
            hintText: 'Mobile number',
            keyboardType: TextInputType.phone,
          ),

          SizedBox(height: 14.h),

          // Email Address
          _buildFieldLabel('Email Address'),
          SizedBox(height: 6.h),
          _buildTextField(
            controller: _emailController,
            prefixIcon: Icons.mail_outline_rounded,
            hintText: 'Enter your email address',
            keyboardType: TextInputType.emailAddress,
          ),
        ],
      ),
    );
  }

  Widget _buildLocationDetailsCard() {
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
          // Section Title
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.location_on_outlined,
                  size: 16.sp,
                  color: const Color(0xFF15468D),
                ),
                SizedBox(width: 6.w),
                TrText(
                  'Location Details',
                  style: GoogleFonts.inter(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF15468D),
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: 16.h),

          // Address
          _buildFieldLabel('Address'),
          SizedBox(height: 6.h),
          _buildTextField(
            controller: _addressController,
            prefixIcon: Icons.home_outlined,
            hintText: 'Enter your address',
          ),

          SizedBox(height: 14.h),

          // State -> District -> Area Dropdowns
          AreaCascadeDropdowns(
            stateController: _stateController,
            districtController: _districtController,
            areaController: _cityController,
            pincodeController: _pincodeController,
            validateRequired: false,
            showPrefixIcons: true,
            areaLabel: 'Area',
            fieldSpacing: 14,
            fillColor: const Color(0xFFF8FAFC),
            borderColor: const Color(0xFFE2E8F0),
          ),

          SizedBox(height: 14.h),

          // Pincode
          _buildFieldLabel('Pincode'),
          SizedBox(height: 6.h),
          _buildTextField(
            controller: _pincodeController,
            prefixIcon: Icons.badge_outlined,
            hintText: 'Pincode',
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(6),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFieldLabel(String label, {bool isRequired = false}) {
    return RichText(
      text: TextSpan(
        text: context.tr(label),
        style: GoogleFonts.inter(
          fontSize: 13.sp,
          fontWeight: FontWeight.w600,
          color: const Color(0xFF334155),
        ),
        children: isRequired
            ? const [
                TextSpan(
                  text: ' *',
                  style: TextStyle(color: Color(0xFFEF4444)),
                ),
              ]
            : null,
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required IconData prefixIcon,
    required String hintText,
    TextInputType keyboardType = TextInputType.text,
    List<TextInputFormatter>? inputFormatters,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      style: GoogleFonts.inter(
        fontSize: 14.sp,
        fontWeight: FontWeight.w500,
        color: const Color(0xFF0F172A),
      ),
      decoration: InputDecoration(
        hintText: context.tr(hintText),
        hintStyle: GoogleFonts.inter(
          fontSize: 13.5.sp,
          color: const Color(0xFF94A3B8),
        ),
        prefixIcon: Icon(
          prefixIcon,
          size: 19.sp,
          color: const Color(0xFF64748B),
        ),
        contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
        filled: true,
        fillColor: const Color(0xFFF8FAFC),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: const BorderSide(color: Color(0xFF15468D), width: 1),
        ),
      ),
    );
  }
}
