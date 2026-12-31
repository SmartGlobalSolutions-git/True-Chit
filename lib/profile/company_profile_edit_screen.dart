import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import '../company_registration/register_steps/registration_model.dart';
import '../constants/app_colors.dart';
import '../services/app_session_service.dart';
import '../services/common_form_api.dart';
import '../services/profile_image_crop_helper.dart';
import '../widgets/area_cascade_dropdowns.dart';
import '../widgets/gradient_wave_profile_header.dart';
import '../widgets/tr_text.dart';
import '../widgets/uploaded_files_wrap.dart';

class CompanyProfileEditScreen extends StatefulWidget {
  final CompanyRegistrationData? initialData;

  const CompanyProfileEditScreen({super.key, this.initialData});

  @override
  State<CompanyProfileEditScreen> createState() =>
      _CompanyProfileEditScreenState();
}

class _CompanyProfileEditScreenState extends State<CompanyProfileEditScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  late final AnimationController _waveController;

  late final TextEditingController _nameController;
  late final TextEditingController _regNoController;
  late final TextEditingController _panNoController;
  late final TextEditingController _aadharNoController;
  late final TextEditingController _ownerNameController;
  late final TextEditingController _mobileController;
  late final TextEditingController _emailController;
  late final TextEditingController _addressController;
  late final TextEditingController _stateController;
  late final TextEditingController _districtController;
  late final TextEditingController _cityController;
  late final TextEditingController _pincodeController;

  String? _recordId;

  String? _logoPath;
  String? _logoUrl;
  String? _logoName;

  List<String> _certPaths = [];
  List<String> _certUrls = [];
  List<String> _certNames = [];

  List<String> _panPaths = [];
  List<String> _panUrls = [];
  List<String> _panNames = [];

  List<String> _aadharProofPaths = [];
  List<String> _aadharProofUrls = [];
  List<String> _aadharProofNames = [];

  List<String> _addressProofPaths = [];
  List<String> _addressProofUrls = [];
  List<String> _addressProofNames = [];

  bool _isLoading = false;
  bool _isSaving = false;

  final ImagePicker _imagePicker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _regNoController = TextEditingController();
    _panNoController = TextEditingController();
    _aadharNoController = TextEditingController();
    _ownerNameController = TextEditingController();
    _mobileController = TextEditingController();
    _emailController = TextEditingController();
    _addressController = TextEditingController();
    _stateController = TextEditingController();
    _districtController = TextEditingController();
    _cityController = TextEditingController();
    _pincodeController = TextEditingController();
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();

    if (widget.initialData != null) {
      _applyData(widget.initialData!);
    }
    _fetchCompanyRecord();
  }

  void _applyData(CompanyRegistrationData data) {
    _recordId = data.recordId;
    _nameController.text = data.companyName;
    _regNoController.text = data.registrationNumber;
    _panNoController.text = data.panNumber;
    _aadharNoController.text = data.aadharNumber;
    _ownerNameController.text = data.authorizedPerson;
    _mobileController.text = data.mobileNumber;
    _emailController.text = data.email;
    _addressController.text = data.fullAddress;
    _stateController.text = data.state ?? '';
    _districtController.text = data.district ?? '';
    _cityController.text = data.city;
    _pincodeController.text = data.pinCode;
    _logoPath = data.logoPath;
    _logoUrl = data.logoUrl;
    _logoName = data.logoName;
    _certPaths = List<String>.from(data.certPaths);
    _certUrls = List<String>.from(data.certUrls);
    _certNames = List<String>.from(data.certNames);
    _panPaths = List<String>.from(data.panPaths);
    _panUrls = List<String>.from(data.panUrls);
    _panNames = List<String>.from(data.panNames);
    _aadharProofPaths = List<String>.from(data.aadharProofPaths);
    _aadharProofUrls = List<String>.from(data.aadharProofUrls);
    _aadharProofNames = List<String>.from(data.aadharProofNames);
    _addressProofPaths = List<String>.from(data.addressProofPaths);
    _addressProofUrls = List<String>.from(data.addressProofUrls);
    _addressProofNames = List<String>.from(data.addressProofNames);
  }

  Future<void> _fetchCompanyRecord() async {
    setState(() => _isLoading = true);
    final res = await CommonFormApi.selectCurrentUser();
    final sessionMobile = await AppSessionService.getMobile();
    if (!mounted) return;

    final record = res['record'];
    if (record is Map<String, dynamic>) {
      final parsed = CompanyRegistrationData.fromApiMap(record);
      if (parsed.mobileNumber.isEmpty) {
        parsed.mobileNumber = sessionMobile;
      }
      _applyData(parsed);
    } else if (_mobileController.text.trim().isEmpty &&
        sessionMobile.isNotEmpty) {
      _mobileController.text = sessionMobile;
    }

    setState(() => _isLoading = false);
  }

  @override
  void dispose() {
    _waveController.dispose();
    _nameController.dispose();
    _regNoController.dispose();
    _panNoController.dispose();
    _aadharNoController.dispose();
    _ownerNameController.dispose();
    _mobileController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    _stateController.dispose();
    _districtController.dispose();
    _cityController.dispose();
    _pincodeController.dispose();
    super.dispose();
  }

  Future<void> _pickLogo() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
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
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to pick logo: $e')),
      );
    }
  }

  String _mimeTypeForExtension(String fileName) {
    final lower = fileName.toLowerCase();
    if (lower.endsWith('.pdf')) return 'application/pdf';
    if (lower.endsWith('.png')) return 'image/png';
    return 'image/jpeg';
  }

  Future<void> _pickDocuments(
    void Function(List<String> paths, List<String> names) onPicked,
  ) async {
    try {
      final files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf'],
      );
      if (files.isEmpty || !mounted) return;

      final pickedPaths = <String>[];
      final pickedNames = <String>[];
      for (final file in files) {
        if (!kIsWeb && file.path != null && file.path!.trim().isNotEmpty) {
          pickedPaths.add(file.path!.trim());
          pickedNames.add(file.name);
        } else {
          final bytes = await file.readAsBytes();
          if (bytes.isNotEmpty) {
            final dataUri = Uri.dataFromBytes(
              bytes,
              mimeType: _mimeTypeForExtension(file.name),
            ).toString();
            pickedPaths.add(dataUri);
            pickedNames.add(file.name);
          }
        }
      }

      if (pickedPaths.isNotEmpty && mounted) {
        setState(() {
          onPicked(pickedPaths, pickedNames);
        });
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to pick files: $e')),
      );
    }
  }

  void _appendFiles({
    required List<String> targetPaths,
    required List<String> targetUrls,
    required List<String> targetNames,
    required List<String> newPaths,
    required List<String> newNames,
  }) {
    if (targetPaths.isEmpty && targetUrls.isNotEmpty) {
      targetNames.clear();
    }
    for (int i = 0; i < newPaths.length; i++) {
      final path = newPaths[i];
      final name = i < newNames.length
          ? newNames[i]
          : CommonFormApi.extractFileName(path);
      if (!targetPaths.contains(path)) {
        targetPaths.add(path);
        targetNames.add(name);
      }
    }
  }

  void _removeLocalFile({
    required List<String> targetPaths,
    required List<String> targetUrls,
    required List<String> targetNames,
    required int index,
  }) {
    if (index < 0 || index >= targetPaths.length) return;
    targetPaths.removeAt(index);
    if (index < targetNames.length) {
      targetNames.removeAt(index);
    }
    if (targetPaths.isEmpty && targetUrls.isNotEmpty) {
      targetNames
        ..clear()
        ..addAll(targetUrls.map((u) => CommonFormApi.extractFileName(u)));
    }
  }

  Future<void> _onSave() async {
    if (_isSaving) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    FocusScope.of(context).unfocus();
    setState(() => _isSaving = true);

    final updated = CompanyRegistrationData(
      recordId: _recordId,
      companyName: _nameController.text.trim(),
      registrationNumber: _regNoController.text.trim(),
      panNumber: _panNoController.text.trim().toUpperCase(),
      aadharNumber: _aadharNoController.text.trim(),
      logoPath: _logoPath,
      logoUrl: _logoUrl,
      logoName: _logoName,
      mobileNumber: _mobileController.text.trim(),
      email: _emailController.text.trim(),
      fullAddress: _addressController.text.trim(),
      state: _stateController.text.trim(),
      district: _districtController.text.trim(),
      city: _cityController.text.trim(),
      pinCode: _pincodeController.text.trim(),
      authorizedPerson: _ownerNameController.text.trim(),
      certPaths: List<String>.from(_certPaths),
      certUrls: List<String>.from(_certUrls),
      certNames: List<String>.from(_certNames),
      panPaths: List<String>.from(_panPaths),
      panUrls: List<String>.from(_panUrls),
      panNames: List<String>.from(_panNames),
      aadharProofPaths: List<String>.from(_aadharProofPaths),
      aadharProofUrls: List<String>.from(_aadharProofUrls),
      aadharProofNames: List<String>.from(_aadharProofNames),
      addressProofPaths: List<String>.from(_addressProofPaths),
      addressProofUrls: List<String>.from(_addressProofUrls),
      addressProofNames: List<String>.from(_addressProofNames),
    );

    final result = await CommonFormApi.saveUserForm(
      recordId: updated.recordId,
      fields: updated.toApiFields(),
      files: updated.toApiFiles(),
      multiFiles: updated.toApiMultiFiles(),
    );

    if (!mounted) return;
    setState(() => _isSaving = false);

    final hasError = result['error'] == true ||
        result['error'] == 'true' ||
        result['status'] == false ||
        result['status'] == 'false';
    if (hasError) {
      final errorMsg = (result['message'] ??
              result['error_msg'] ??
              'Unable to update company profile. Please try again.')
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

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          (result['message'] ?? 'Company profile updated successfully!')
              .toString(),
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
        titleSpacing: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 20.sp,
            color: const Color(0xFF172B4D),
          ),
        ),
        title: TrText(
          'Company Profile',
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
                color: AppColors.teal,
                backgroundColor: Color(0xFFE2E8F0),
              ),
            Expanded(
              child: SingleChildScrollView(
                physics: const ClampingScrollPhysics(),
                child: Column(
                  children: [
                    GradientWaveProfileHeader(
                      animation: _waveController,
                      title: 'Company Profile',
                      subtitle: 'Keep your company details up to date',
                      fallbackInitial: _nameController.text.trim().isNotEmpty
                          ? _nameController.text.trim()[0].toUpperCase()
                          : 'C',
                      selectedImageFile:
                          !kIsWeb && _logoPath != null ? File(_logoPath!) : null,
                      networkImageUrl:
                          kIsWeb && _logoPath != null ? _logoPath : _logoUrl,
                      onPickImage: _pickLogo,
                    ),
                    Padding(
                      padding: EdgeInsets.all(16.w),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          children: [
                            _buildCard(
                              title: 'Company Details',
                              icon: Icons.business_outlined,
                              children: [
                                _buildLabel('Company Name', isRequired: true),
                                SizedBox(height: 6.h),
                                _buildTextField(
                                  controller: _nameController,
                                  hint: 'Enter company name',
                                  icon: Icons.business_outlined,
                                  validator: (v) =>
                                      (v == null || v.trim().isEmpty)
                                          ? 'Please enter company name'
                                          : null,
                                ),
                                SizedBox(height: 14.h),
                                _buildLabel('Authorized Person',
                                    isRequired: true),
                                SizedBox(height: 6.h),
                                _buildTextField(
                                  controller: _ownerNameController,
                                  hint: 'Enter authorized person name',
                                  icon: Icons.person_outline_rounded,
                                  validator: (v) =>
                                      (v == null || v.trim().isEmpty)
                                          ? 'Please enter authorized person name'
                                          : null,
                                ),
                              ],
                            ),
                            SizedBox(height: 16.h),
                            _buildCard(
                              title: 'Contact & Address',
                              icon: Icons.location_on_outlined,
                              children: [
                                _buildLabel('Mobile Number', isRequired: true),
                                SizedBox(height: 6.h),
                                _buildTextField(
                                  controller: _mobileController,
                                  hint: '10-digit mobile number',
                                  icon: Icons.phone_outlined,
                                  keyboardType: TextInputType.phone,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly,
                                    LengthLimitingTextInputFormatter(10),
                                  ],
                                  validator: (v) =>
                                      (v == null || v.trim().length != 10)
                                          ? 'Enter valid 10-digit mobile number'
                                          : null,
                                ),
                                SizedBox(height: 14.h),
                                _buildLabel('Email Address', isRequired: true),
                                SizedBox(height: 6.h),
                                _buildTextField(
                                  controller: _emailController,
                                  hint: 'Enter email address',
                                  icon: Icons.mail_outline_rounded,
                                  keyboardType: TextInputType.emailAddress,
                                  validator: (v) {
                                    if (v == null || v.trim().isEmpty) {
                                      return 'Please enter email address';
                                    }
                                    return null;
                                  },
                                ),
                                SizedBox(height: 14.h),
                                _buildLabel('Full Address', isRequired: true),
                                SizedBox(height: 6.h),
                                _buildTextField(
                                  controller: _addressController,
                                  hint: 'Enter full registered address',
                                  icon: Icons.home_outlined,
                                  maxLines: 2,
                                  validator: (v) =>
                                      (v == null || v.trim().isEmpty)
                                          ? 'Please enter full address'
                                          : null,
                                ),
                                SizedBox(height: 14.h),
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
                                  borderColor: const Color(0xFFCBD5E1),
                                ),
                                SizedBox(height: 14.h),
                                _buildLabel('PIN Code'),
                                SizedBox(height: 6.h),
                                _buildTextField(
                                  controller: _pincodeController,
                                  hint: 'Enter 6-digit PIN code',
                                  icon: Icons.pin_drop_outlined,
                                  keyboardType: TextInputType.number,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly,
                                    LengthLimitingTextInputFormatter(6),
                                  ],
                                ),
                              ],
                            ),
                            SizedBox(height: 16.h),
                            _buildCard(
                              title: 'Company Documents',
                              icon: Icons.description_outlined,
                              children: [
                                _buildLabel('Registration Number',
                                    isRequired: true),
                                SizedBox(height: 6.h),
                                _buildTextField(
                                  controller: _regNoController,
                                  hint: 'Enter registration number (max 20 digits)',
                                  icon: Icons.badge_outlined,
                                  keyboardType: TextInputType.number,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly,
                                    LengthLimitingTextInputFormatter(20),
                                  ],
                                  validator: CompanyKycValidators.validateRegNumber,
                                ),
                                SizedBox(height: 14.h),
                                _buildDocumentRow(
                                  label: 'Registration Certificate',
                                  localPaths: _certPaths,
                                  remoteUrls: _certUrls,
                                  fileNames: _certNames,
                                  onTap: () => _pickDocuments((paths, names) {
                                    _appendFiles(
                                      targetPaths: _certPaths,
                                      targetUrls: _certUrls,
                                      targetNames: _certNames,
                                      newPaths: paths,
                                      newNames: names,
                                    );
                                  }),
                                  onRemoveLocalFile: (index) {
                                    setState(() {
                                      _removeLocalFile(
                                        targetPaths: _certPaths,
                                        targetUrls: _certUrls,
                                        targetNames: _certNames,
                                        index: index,
                                      );
                                    });
                                  },
                                ),
                                SizedBox(height: 14.h),
                                _buildLabel('PAN Number', isRequired: true),
                                SizedBox(height: 6.h),
                                _buildTextField(
                                  controller: _panNoController,
                                  hint: 'Enter PAN number (e.g. ABCDE1234F)',
                                  icon: Icons.credit_card_outlined,
                                  textCapitalization:
                                      TextCapitalization.characters,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.allow(
                                      RegExp(r'[A-Za-z0-9]'),
                                    ),
                                    LengthLimitingTextInputFormatter(10),
                                    UpperCaseTextFormatter(),
                                  ],
                                  validator: CompanyKycValidators.validatePanNumber,
                                ),
                                SizedBox(height: 14.h),
                                _buildDocumentRow(
                                  label: 'Company PAN Card',
                                  localPaths: _panPaths,
                                  remoteUrls: _panUrls,
                                  fileNames: _panNames,
                                  onTap: () => _pickDocuments((paths, names) {
                                    _appendFiles(
                                      targetPaths: _panPaths,
                                      targetUrls: _panUrls,
                                      targetNames: _panNames,
                                      newPaths: paths,
                                      newNames: names,
                                    );
                                  }),
                                  onRemoveLocalFile: (index) {
                                    setState(() {
                                      _removeLocalFile(
                                        targetPaths: _panPaths,
                                        targetUrls: _panUrls,
                                        targetNames: _panNames,
                                        index: index,
                                      );
                                    });
                                  },
                                ),
                                SizedBox(height: 14.h),
                                _buildLabel('Aadhaar Number', isRequired: true),
                                SizedBox(height: 6.h),
                                _buildTextField(
                                  controller: _aadharNoController,
                                  hint: 'Enter 12-digit Aadhaar number',
                                  icon: Icons.perm_identity_rounded,
                                  keyboardType: TextInputType.number,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly,
                                    LengthLimitingTextInputFormatter(12),
                                  ],
                                  validator:
                                      CompanyKycValidators.validateAadharNumber,
                                ),
                                SizedBox(height: 14.h),
                                _buildDocumentRow(
                                  label: 'Aadhaar Proof',
                                  localPaths: _aadharProofPaths,
                                  remoteUrls: _aadharProofUrls,
                                  fileNames: _aadharProofNames,
                                  onTap: () => _pickDocuments((paths, names) {
                                    _appendFiles(
                                      targetPaths: _aadharProofPaths,
                                      targetUrls: _aadharProofUrls,
                                      targetNames: _aadharProofNames,
                                      newPaths: paths,
                                      newNames: names,
                                    );
                                  }),
                                  onRemoveLocalFile: (index) {
                                    setState(() {
                                      _removeLocalFile(
                                        targetPaths: _aadharProofPaths,
                                        targetUrls: _aadharProofUrls,
                                        targetNames: _aadharProofNames,
                                        index: index,
                                      );
                                    });
                                  },
                                ),
                                SizedBox(height: 14.h),
                                _buildDocumentRow(
                                  label: 'Address Proof',
                                  localPaths: _addressProofPaths,
                                  remoteUrls: _addressProofUrls,
                                  fileNames: _addressProofNames,
                                  onTap: () => _pickDocuments((paths, names) {
                                    _appendFiles(
                                      targetPaths: _addressProofPaths,
                                      targetUrls: _addressProofUrls,
                                      targetNames: _addressProofNames,
                                      newPaths: paths,
                                      newNames: names,
                                    );
                                  }),
                                  onRemoveLocalFile: (index) {
                                    setState(() {
                                      _removeLocalFile(
                                        targetPaths: _addressProofPaths,
                                        targetUrls: _addressProofUrls,
                                        targetNames: _addressProofNames,
                                        index: index,
                                      );
                                    });
                                  },
                                ),
                              ],
                            ),
                            SizedBox(height: 20.h),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Container(
              width: double.infinity,
              padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 16.h),
              color: Colors.white,
              child: SizedBox(
                width: double.infinity,
                height: 48.h,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _onSave,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryBlue,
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

  Widget _buildDocumentRow({
    required String label,
    required List<String> localPaths,
    required List<String> remoteUrls,
    required List<String> fileNames,
    required VoidCallback onTap,
    required void Function(int index) onRemoveLocalFile,
  }) {
    final hasLocalFiles = localPaths.isNotEmpty;
    final hasFile = hasLocalFiles || remoteUrls.isNotEmpty;
    final fileCount = hasLocalFiles ? localPaths.length : remoteUrls.length;
    final displaySummary = hasFile
        ? '$fileCount ${fileCount == 1 ? 'file' : 'files'} attached'
        : 'Tap to upload multiple files (JPG, PNG, PDF)';

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: hasFile ? const Color(0xFF86EFAC) : const Color(0xFFCBD5E1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(8.r),
            child: Row(
              children: [
                Icon(
                  hasFile
                      ? Icons.check_circle_rounded
                      : Icons.upload_file_rounded,
                  size: 20.sp,
                  color: hasFile
                      ? const Color(0xFF16A34A)
                      : AppColors.primaryBlue,
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TrText(
                        hasFile ? '$label ($fileCount)' : label,
                        style: GoogleFonts.inter(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF0F172A),
                        ),
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        displaySummary,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.inter(
                          fontSize: 11.5.sp,
                          color: const Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 8.w),
                TrText(
                  hasFile ? 'Add More' : 'Upload',
                  style: GoogleFonts.inter(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryBlue,
                  ),
                ),
              ],
            ),
          ),
          UploadedFilesWrap(
            localPaths: localPaths,
            remoteUrls: remoteUrls,
            fileNames: fileNames,
            onRemoveLocalFile: onRemoveLocalFile,
          ),
        ],
      ),
    );
  }

  Widget _buildCard({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 16.sp, color: AppColors.primaryBlue),
                SizedBox(width: 6.w),
                TrText(
                  title,
                  style: GoogleFonts.inter(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryBlue,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 16.h),
          ...children,
        ],
      ),
    );
  }

  Widget _buildLabel(String text, {bool isRequired = false}) {
    return RichText(
      text: TextSpan(
        text: context.tr(text),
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
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    TextCapitalization textCapitalization = TextCapitalization.none,
    List<TextInputFormatter>? inputFormatters,
    String? Function(String?)? validator,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      textCapitalization: textCapitalization,
      inputFormatters: inputFormatters,
      validator: validator,
      maxLines: maxLines,
      style: GoogleFonts.inter(
        fontSize: 14.sp,
        fontWeight: FontWeight.w500,
        color: const Color(0xFF0F172A),
      ),
      decoration: InputDecoration(
        hintText: context.tr(hint),
        hintStyle: GoogleFonts.inter(
          fontSize: 13.5.sp,
          color: const Color(0xFF94A3B8),
        ),
        prefixIcon: Icon(icon, size: 19.sp, color: const Color(0xFF64748B)),
        contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
        filled: true,
        fillColor: const Color(0xFFF8FAFC),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: const BorderSide(color: AppColors.primaryBlue, width: 1),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: const BorderSide(color: Color(0xFFDC2626)),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: const BorderSide(color: Color(0xFFDC2626)),
        ),
      ),
    );
  }
}
