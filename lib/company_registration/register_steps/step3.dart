import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../constants/app_colors.dart';
import '../../services/common_form_api.dart';
import '../../widgets/uploaded_files_wrap.dart';
import 'registration_model.dart';
import 'registration_stepper.dart';
import 'step4.dart';
import 'package:true_chit/widgets/smooth_page_route.dart';
import 'package:true_chit/widgets/tr_text.dart';

class Step3Screen extends StatefulWidget {
  final CompanyRegistrationData data;

  const Step3Screen({super.key, required this.data});

  @override
  State<Step3Screen> createState() => _Step3ScreenState();
}

class _Step3ScreenState extends State<Step3Screen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _regNumberController;
  late final TextEditingController _panNumberController;
  late final TextEditingController _aadharNumberController;

  late List<String> _certPaths;
  late List<String> _certUrls;
  late List<String> _certNames;
  bool _certError = false;

  late List<String> _panPaths;
  late List<String> _panUrls;
  late List<String> _panNames;
  bool _panError = false;

  late List<String> _aadharProofPaths;
  late List<String> _aadharProofUrls;
  late List<String> _aadharProofNames;
  bool _aadharProofError = false;

  late List<String> _addressProofPaths;
  late List<String> _addressProofUrls;
  late List<String> _addressProofNames;
  bool _addressProofError = false;

  @override
  void initState() {
    super.initState();
    _regNumberController =
        TextEditingController(text: widget.data.registrationNumber);
    _panNumberController = TextEditingController(text: widget.data.panNumber);
    _aadharNumberController =
        TextEditingController(text: widget.data.aadharNumber);

    _certPaths = List<String>.from(widget.data.certPaths);
    _certUrls = List<String>.from(widget.data.certUrls);
    _certNames = List<String>.from(widget.data.certNames);

    _panPaths = List<String>.from(widget.data.panPaths);
    _panUrls = List<String>.from(widget.data.panUrls);
    _panNames = List<String>.from(widget.data.panNames);

    _aadharProofPaths = List<String>.from(widget.data.aadharProofPaths);
    _aadharProofUrls = List<String>.from(widget.data.aadharProofUrls);
    _aadharProofNames = List<String>.from(widget.data.aadharProofNames);

    _addressProofPaths = List<String>.from(widget.data.addressProofPaths);
    _addressProofUrls = List<String>.from(widget.data.addressProofUrls);
    _addressProofNames = List<String>.from(widget.data.addressProofNames);
  }

  @override
  void dispose() {
    _regNumberController.dispose();
    _panNumberController.dispose();
    _aadharNumberController.dispose();
    super.dispose();
  }

  String _mimeTypeForExtension(String fileName) {
    final lower = fileName.toLowerCase();
    if (lower.endsWith('.pdf')) return 'application/pdf';
    if (lower.endsWith('.png')) return 'image/png';
    return 'image/jpeg';
  }

  Future<void> _pickDocuments({
    required void Function(List<String> paths, List<String> names) onPicked,
  }) async {
    try {
      final List<PlatformFile> files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf'],
      );

      if (files.isEmpty) return;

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

      if (pickedPaths.isNotEmpty) {
        onPicked(pickedPaths, pickedNames);
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: TrText('Failed to pick documents: $e')),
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
      // Switching from pre-existing server URLs to newly selected files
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

  void _onSaveAndContinue() {
    final isFormValid = _formKey.currentState?.validate() ?? false;
    final isCertValid = _certPaths.isNotEmpty || _certUrls.isNotEmpty;
    final isPanValid = _panPaths.isNotEmpty || _panUrls.isNotEmpty;
    final isAadharProofValid =
        _aadharProofPaths.isNotEmpty || _aadharProofUrls.isNotEmpty;
    final isProofValid =
        _addressProofPaths.isNotEmpty || _addressProofUrls.isNotEmpty;

    setState(() {
      _certError = !isCertValid;
      _panError = !isPanValid;
      _aadharProofError = !isAadharProofValid;
      _addressProofError = !isProofValid;
    });

    if (isFormValid &&
        isCertValid &&
        isPanValid &&
        isAadharProofValid &&
        isProofValid) {
      widget.data.registrationNumber = _regNumberController.text.trim();
      widget.data.certPaths = List<String>.from(_certPaths);
      widget.data.certUrls = List<String>.from(_certUrls);
      widget.data.certNames = List<String>.from(_certNames);

      widget.data.panNumber = _panNumberController.text.trim().toUpperCase();
      widget.data.panPaths = List<String>.from(_panPaths);
      widget.data.panUrls = List<String>.from(_panUrls);
      widget.data.panNames = List<String>.from(_panNames);

      widget.data.aadharNumber = _aadharNumberController.text.trim();
      widget.data.aadharProofPaths = List<String>.from(_aadharProofPaths);
      widget.data.aadharProofUrls = List<String>.from(_aadharProofUrls);
      widget.data.aadharProofNames = List<String>.from(_aadharProofNames);

      widget.data.addressProofPaths = List<String>.from(_addressProofPaths);
      widget.data.addressProofUrls = List<String>.from(_addressProofUrls);
      widget.data.addressProofNames = List<String>.from(_addressProofNames);

      Navigator.push(
        context,
        SmoothPageRoute(
          builder: (context) => Step4Screen(data: widget.data),
        ),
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
              const RegistrationHeaderStepper(currentStep: 3),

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
                                    'Step 3 - Owner & Documents',
                                    style: GoogleFonts.inter(
                                      fontSize: 16.sp,
                                      fontWeight: FontWeight.w700,
                                      color: const Color(0xFF0F172A),
                                    ),
                                  ),
                                  SizedBox(height: 3.h),
                                  TrText(
                                    'Provide owner details and upload required documents.',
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

                        // Field 1: Registration Number (up to 20 digits)
                        _buildLabel('Registration Number'),
                        SizedBox(height: 10.h),
                        TextFormField(
                          controller: _regNumberController,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(20),
                          ],
                          style: GoogleFonts.inter(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFF0F172A),
                          ),
                          decoration: _buildInputDecoration(
                            hint: 'Enter registration number (max 20 digits)',
                            assetIcon: 'assets/company_reg/grey_note.png',
                          ),
                          validator: CompanyKycValidators.validateRegNumber,
                        ),

                        SizedBox(height: 20.h),

                        // Field 2: Chit Registration Certificate (Multiple files)
                        _buildLabel('Chit Registration Certificate'),
                        SizedBox(height: 10.h),
                        _buildUploadTile(
                          imagePath: 'assets/company_reg/green_note.png',
                          title: 'Upload Certificate',
                          subtitle: 'JPG, PNG or PDF (Multiple files allowed)',
                          uploadedFilePaths: _certPaths,
                          uploadedFileUrls: _certUrls,
                          uploadedFileNames: _certNames,
                          hasError: _certError,
                          onUpload: () {
                            _pickDocuments(
                              onPicked: (paths, names) {
                                setState(() {
                                  _appendFiles(
                                    targetPaths: _certPaths,
                                    targetUrls: _certUrls,
                                    targetNames: _certNames,
                                    newPaths: paths,
                                    newNames: names,
                                  );
                                  _certError = false;
                                });
                              },
                            );
                          },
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

                        SizedBox(height: 20.h),

                        // Field 3: PAN Number
                        _buildLabel('PAN Number'),
                        SizedBox(height: 10.h),
                        TextFormField(
                          controller: _panNumberController,
                          keyboardType: TextInputType.text,
                          textCapitalization: TextCapitalization.characters,
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                              RegExp(r'[A-Za-z0-9]'),
                            ),
                            LengthLimitingTextInputFormatter(10),
                            UpperCaseTextFormatter(),
                          ],
                          style: GoogleFonts.inter(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFF0F172A),
                          ),
                          decoration: _buildInputDecoration(
                            hint: 'Enter PAN number (e.g. ABCDE1234F)',
                            assetIcon: 'assets/company_reg/pan_card.png',
                          ),
                          validator: CompanyKycValidators.validatePanNumber,
                        ),

                        SizedBox(height: 20.h),

                        // Field 4: Company PAN Card (Multiple files)
                        _buildLabel('PAN Card Proof'),
                        SizedBox(height: 10.h),
                        _buildUploadTile(
                          imagePath: 'assets/company_reg/pan_card.png',
                          title: 'Upload PAN Card',
                          subtitle: 'JPG, PNG or PDF (Multiple files allowed)',
                          uploadedFilePaths: _panPaths,
                          uploadedFileUrls: _panUrls,
                          uploadedFileNames: _panNames,
                          hasError: _panError,
                          onUpload: () {
                            _pickDocuments(
                              onPicked: (paths, names) {
                                setState(() {
                                  _appendFiles(
                                    targetPaths: _panPaths,
                                    targetUrls: _panUrls,
                                    targetNames: _panNames,
                                    newPaths: paths,
                                    newNames: names,
                                  );
                                  _panError = false;
                                });
                              },
                            );
                          },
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

                        SizedBox(height: 20.h),

                        // Field 5: Aadhaar Number
                        _buildLabel('Aadhaar Number'),
                        SizedBox(height: 10.h),
                        TextFormField(
                          controller: _aadharNumberController,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(12),
                          ],
                          style: GoogleFonts.inter(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFF0F172A),
                          ),
                          decoration: _buildInputDecoration(
                            hint: 'Enter 12-digit Aadhaar number',
                            fallbackIcon: Icons.credit_card_outlined,
                          ),
                          validator: CompanyKycValidators.validateAadharNumber,
                        ),

                        SizedBox(height: 20.h),

                        // Field 6: Aadhaar Proof (Multiple files)
                        _buildLabel('Aadhaar Proof'),
                        SizedBox(height: 10.h),
                        _buildUploadTile(
                          imagePath: 'assets/company_reg/green_note.png',
                          title: 'Upload Aadhaar Proof',
                          subtitle: 'JPG, PNG or PDF (Multiple files allowed)',
                          uploadedFilePaths: _aadharProofPaths,
                          uploadedFileUrls: _aadharProofUrls,
                          uploadedFileNames: _aadharProofNames,
                          hasError: _aadharProofError,
                          onUpload: () {
                            _pickDocuments(
                              onPicked: (paths, names) {
                                setState(() {
                                  _appendFiles(
                                    targetPaths: _aadharProofPaths,
                                    targetUrls: _aadharProofUrls,
                                    targetNames: _aadharProofNames,
                                    newPaths: paths,
                                    newNames: names,
                                  );
                                  _aadharProofError = false;
                                });
                              },
                            );
                          },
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

                        SizedBox(height: 20.h),

                        // Field 7: Address Proof (Multiple files)
                        _buildLabel('Address Proof'),
                        SizedBox(height: 10.h),
                        _buildUploadTile(
                          imagePath: 'assets/company_reg/home.png',
                          title: 'Upload Address Proof',
                          subtitle: 'JPG, PNG or PDF (Multiple files allowed)',
                          uploadedFilePaths: _addressProofPaths,
                          uploadedFileUrls: _addressProofUrls,
                          uploadedFileNames: _addressProofNames,
                          hasError: _addressProofError,
                          onUpload: () {
                            _pickDocuments(
                              onPicked: (paths, names) {
                                setState(() {
                                  _appendFiles(
                                    targetPaths: _addressProofPaths,
                                    targetUrls: _addressProofUrls,
                                    targetNames: _addressProofNames,
                                    newPaths: paths,
                                    newNames: names,
                                  );
                                  _addressProofError = false;
                                });
                              },
                            );
                          },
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

                        SizedBox(height: 22.h),

                        // Warning/Info Banner
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 14.w,
                            vertical: 12.h,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFBF5E8),
                            borderRadius: BorderRadius.circular(10.r),
                            border: Border.all(
                              color: const Color(0x80FDE68A),
                              width: 0.8
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.info_outline,
                                color: const Color(0xFFB97918),
                                size: 20.sp,
                              ),
                              SizedBox(width: 10.w),
                              Expanded(
                                child: TrText(
                                  'Ensure all documents are clear and valid.',
                                  style: GoogleFonts.inter(
                                    fontSize: 12.5.sp,
                                    color: const Color(0xFF7D5213),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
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
  );
  }

  InputDecoration _buildInputDecoration({
    required String hint,
    String? assetIcon,
    IconData? fallbackIcon,
  }) {
    return InputDecoration(
      hintText: context.tr(hint),
      hintStyle: GoogleFonts.inter(
        fontSize: 14.sp,
        color: const Color(0xFF94A3B8),
      ),
      prefixIcon: assetIcon != null
          ? Padding(
              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
              child: Image.asset(
                assetIcon,
                width: 20.w,
                height: 20.w,
                fit: BoxFit.contain,
              ),
            )
          : (fallbackIcon != null
              ? Icon(fallbackIcon, size: 20.sp, color: const Color(0xFF64748B))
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
          TextSpan(text: '*', style: TextStyle(color: Colors.red)),
        ],
      ),
    );
  }

  Widget _buildUploadTile({
    required String imagePath,
    required String title,
    required String subtitle,
    required List<String> uploadedFilePaths,
    required List<String> uploadedFileUrls,
    required List<String> uploadedFileNames,
    required bool hasError,
    required VoidCallback onUpload,
    required void Function(int index) onRemoveLocalFile,
  }) {
    final hasLocalFiles = uploadedFilePaths.isNotEmpty;
    final isUploaded = hasLocalFiles || uploadedFileUrls.isNotEmpty;
    final totalCount =
        hasLocalFiles ? uploadedFilePaths.length : uploadedFileUrls.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(
              color: hasError
                  ? const Color(0xFFBE000C)
                  : (isUploaded
                      ? const Color(0xFF006579)
                      : const Color(0xFFE2E8F0)),
              width: 1.2,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  // Left icon square in mint green
                  Container(
                    width: 44.w,
                    height: 44.w,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE6F8EE),
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(10.w),
                      child: Image.asset(imagePath),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  // Document Name / Instructions
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TrText(
                          isUploaded
                              ? '$title ($totalCount ${totalCount == 1 ? 'file' : 'files'})'
                              : title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.inter(
                            fontSize: 13.5.sp,
                            fontWeight: FontWeight.w600,
                            color: isUploaded
                                ? const Color(0xFF006579)
                                : const Color(0xFF0F172A),
                          ),
                        ),
                        SizedBox(height: 3.h),
                        TrText(
                          subtitle,
                          style: GoogleFonts.inter(
                            fontSize: 11.5.sp,
                            color: const Color(0xFF94A3B8),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 8.w),
                  // Upload Button
                  OutlinedButton.icon(
                    onPressed: onUpload,
                    icon: Icon(
                      isUploaded ? Icons.add : Icons.file_upload_outlined,
                      size: 16.sp,
                      color: const Color(0xFF006579),
                    ),
                    label: TrText(
                      isUploaded ? 'Add More' : 'Upload',
                      style: GoogleFonts.inter(
                        fontSize: 12.5.sp,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF006579),
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Color(0xFF006579)),
                      padding:
                          EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                    ),
                  ),
                ],
              ),
              UploadedFilesWrap(
                localPaths: uploadedFilePaths,
                remoteUrls: uploadedFileUrls,
                fileNames: uploadedFileNames,
                onRemoveLocalFile: onRemoveLocalFile,
              ),
            ],
          ),
        ),
        if (hasError)
          Padding(
            padding: EdgeInsets.only(top: 4.h, left: 4.w),
            child: TrText(
              'Please upload at least one document',
              style: GoogleFonts.inter(
                fontSize: 11.5.sp,
                color: const Color(0xFFBE000C),
              ),
            ),
          ),
      ],
    );
  }
}
