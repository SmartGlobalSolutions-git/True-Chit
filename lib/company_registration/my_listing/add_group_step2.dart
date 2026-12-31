import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../constants/app_colors.dart';
import 'add_group_step3.dart';
import 'add_group_stepper.dart';
import 'chit_group_model.dart';
import 'package:true_chit/widgets/smooth_page_route.dart';
import 'package:true_chit/widgets/tr_text.dart';

class AddGroupStep2Screen extends StatefulWidget {
  final ChitGroupModel model;

  const AddGroupStep2Screen({super.key, required this.model});

  @override
  State<AddGroupStep2Screen> createState() => _AddGroupStep2ScreenState();
}

class _AddGroupStep2ScreenState extends State<AddGroupStep2Screen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _totalMembersController;
  late TextEditingController _vacanciesController;
  late TextEditingController _durationController;
  late TextEditingController _descriptionController;
  late TextEditingController _termsController;
  late TextEditingController _contactInfoController;

  String _selectedFrequency = 'Monthly';
  final List<String> _frequencies = [
    'Monthly',
    'Weekly',
    'Bi-Weekly',
    'Daily',
  ];

  DateTime? _selectedStartDate;
  String? _tariffFileName;
  String? _tariffFilePath;

  @override
  void initState() {
    super.initState();
    final m = widget.model;
    _totalMembersController = TextEditingController(text: m.totalMembers);
    _vacanciesController = TextEditingController(text: m.availableVacancies);
    _durationController = TextEditingController(text: m.durationDigits);
    _descriptionController = TextEditingController(text: m.description);
    _termsController = TextEditingController(text: m.termsAndConditions);
    _contactInfoController = TextEditingController(text: m.contactInfo);

    if (m.frequency.isNotEmpty && _frequencies.contains(m.frequency)) {
      _selectedFrequency = m.frequency;
    }
    if (m.startDate.isNotEmpty) {
      _selectedStartDate = DateTime.tryParse(m.startDate);
    }
    _tariffFileName =
        (m.tariffChartName != null && m.tariffChartName!.trim().isNotEmpty)
            ? m.tariffChartName
            : null;
    _tariffFilePath =
        (m.tariffChartPath != null && m.tariffChartPath!.trim().isNotEmpty)
            ? m.tariffChartPath
            : null;
  }

  @override
  void dispose() {
    _totalMembersController.dispose();
    _vacanciesController.dispose();
    _durationController.dispose();
    _descriptionController.dispose();
    _termsController.dispose();
    _contactInfoController.dispose();
    super.dispose();
  }

  Future<void> _pickStartDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedStartDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2040),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF15468D),
              onPrimary: Colors.white,
              onSurface: Color(0xFF0F172A),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _selectedStartDate = picked;
      });
    }
  }

  Future<void> _pickTariffFile() async {
    try {
      final List<PlatformFile> files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['jpg', 'jpeg', 'png'],
      );
      if (files.isNotEmpty && files.first.name.isNotEmpty) {
        setState(() {
          _tariffFileName = files.first.name;
          _tariffFilePath = files.first.path;
        });
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: TrText('File picker error: $e'),
          backgroundColor: const Color(0xFFEF4444),
        ),
      );
    }
  }

  String _formatDate(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  void _onNext() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_selectedStartDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: TrText('Please select start date'),
          backgroundColor: Color(0xFFEF4444),
        ),
      );
      return;
    }

    final updatedModel = widget.model.copyWith(
      totalMembers: _totalMembersController.text.trim(),
      availableVacancies: _vacanciesController.text.trim(),
      duration: _durationController.text.trim(),
      frequency: _selectedFrequency,
      startDate: _formatDate(_selectedStartDate!),
      description: _descriptionController.text.trim(),
      termsAndConditions: _termsController.text.trim(),
      contactInfo: _contactInfoController.text.trim(),
      tariffChartName: _tariffFileName,
      tariffChartPath: _tariffFilePath,
    );

    Navigator.push(
      context,
      SmoothPageRoute(
        builder: (context) => AddGroupStep3Screen(model: updatedModel),
      ),
    );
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
                        currentStep: 2,
                        title: 'Group & Schedule',
                        subtitle:
                            'Add group information, schedule and other details.',
                      ),

                      SizedBox(height: 16.h),

                      // Card 1: Group Information
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.w),
                        child: _buildCardContainer(
                          icon: Icons.groups_outlined,
                          title: 'Group Information',
                          children: [
                            Row(
                              children: [
                                // Total Members
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      _buildLabel('Total Members',
                                          isRequired: true),
                                      SizedBox(height: 6.h),
                                      _buildTextField(
                                        controller: _totalMembersController,
                                        hintText: 'e.g., 40',
                                        prefixIcon: Icons.groups_outlined,
                                        keyboardType: TextInputType.number,
                                        validator: (v) =>
                                            (v == null || v.trim().isEmpty)
                                                ? 'Required'
                                                : null,
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(width: 12.w),
                                // Available Vacancies
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      _buildLabel('Available Vacancies',
                                          isRequired: true),
                                      SizedBox(height: 6.h),
                                      _buildTextField(
                                        controller: _vacanciesController,
                                        hintText: 'e.g., 10',
                                        prefixIcon: Icons.person_outline,
                                        keyboardType: TextInputType.number,
                                        validator: (v) =>
                                            (v == null || v.trim().isEmpty)
                                                ? 'Required'
                                                : null,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 16.h),
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      _buildLabel('Duration (Months)',
                                          isRequired: true),
                                      SizedBox(height: 6.h),
                                      _buildTextField(
                                        controller: _durationController,
                                        hintText: 'e.g., 50',
                                        prefixIcon: Icons.schedule_outlined,
                                        keyboardType: TextInputType.number,
                                        validator: (v) {
                                          if (v == null || v.trim().isEmpty) {
                                            return 'Required';
                                          }
                                          final numVal =
                                              int.tryParse(v.trim());
                                          if (numVal == null || numVal <= 0) {
                                            return 'Enter valid months';
                                          }
                                          return null;
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(width: 12.w),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      _buildLabel('Installment Type',
                                          isRequired: true),
                                      SizedBox(height: 6.h),
                                      _buildInstallmentTypeDropdown(),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: 16.h),

                      // Card 2: Schedule & Details
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.w),
                        child: _buildCardContainer(
                          icon: Icons.calendar_month_outlined,
                          title: 'Schedule & Details',
                          children: [
                            _buildLabel('Start Date', isRequired: true),
                            SizedBox(height: 6.h),
                            InkWell(
                              onTap: _pickStartDate,
                              borderRadius: BorderRadius.circular(10.r),
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 14.w,
                                  vertical: 14.h,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(10.r),
                                  border: Border.all(
                                    color: const Color(0xFFCBD5E1),
                                    width: 1.2,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.calendar_today_outlined,
                                      size: 18.sp,
                                      color: const Color(0xFF64748B),
                                    ),
                                    SizedBox(width: 10.w),
                                    TrText(
                                      _selectedStartDate != null
                                          ? _formatDate(_selectedStartDate!)
                                          : 'Select Start Date',
                                      style: GoogleFonts.inter(
                                        fontSize: 14.sp,
                                        fontWeight: FontWeight.w500,
                                        color: _selectedStartDate != null
                                            ? const Color(0xFF0F172A)
                                            : const Color(0xFF94A3B8),
                                      ),
                                    ),
                                    const Spacer(),
                                    Icon(
                                      Icons.calendar_month_outlined,
                                      size: 18.sp,
                                      color: const Color(0xFF64748B),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            SizedBox(height: 16.h),
                            _buildLabel('Description', isRequired: true),
                            SizedBox(height: 6.h),
                            _buildTextField(
                              controller: _descriptionController,
                              hintText:
                                  'e.g., A monthly chit scheme for our branch members...',
                              maxLines: 3,
                              maxLength: 500,
                              validator: (v) => (v == null || v.trim().isEmpty)
                                  ? 'Please enter description'
                                  : null,
                            ),
                            SizedBox(height: 8.h),
                            _buildLabel('Terms & Conditions', isRequired: true),
                            SizedBox(height: 6.h),
                            _buildTextField(
                              controller: _termsController,
                              hintText:
                                  'e.g., Membership is subject to approval, bid rules, etc...',
                              maxLines: 3,
                              maxLength: 500,
                              validator: (v) => (v == null || v.trim().isEmpty)
                                  ? 'Please enter terms & conditions'
                                  : null,
                            ),
                            SizedBox(height: 8.h),
                            _buildLabel('Contact Information', isRequired: true),
                            SizedBox(height: 6.h),
                            _buildTextField(
                              controller: _contactInfoController,
                              hintText: 'e.g., Phone, email or contact name',
                              prefixIcon: Icons.contact_phone_outlined,
                              keyboardType: TextInputType.text,
                              validator: (v) => (v == null || v.trim().isEmpty)
                                  ? 'Please enter contact information'
                                  : null,
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: 16.h),

                      // Card 3: Tariff
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.w),
                        child: _buildCardContainer(
                          icon: Icons.image_outlined,
                          title: 'Tariff Image',
                          children: [
                            InkWell(
                              onTap: _pickTariffFile,
                              borderRadius: BorderRadius.circular(10.r),
                              child: Container(
                                width: double.infinity,
                                padding: EdgeInsets.all(16.r),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF8FAFC),
                                  borderRadius: BorderRadius.circular(10.r),
                                  border: Border.all(
                                    color: const Color(0xFFCBD5E1),
                                    width: 1.2,
                                    style: BorderStyle.solid,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 44.w,
                                      height: 44.w,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFE2E8F0),
                                        borderRadius:
                                            BorderRadius.circular(8.r),
                                      ),
                                      clipBehavior: Clip.antiAlias,
                                      child: _tariffFilePath != null &&
                                              _tariffFilePath!.isNotEmpty &&
                                              (kIsWeb ||
                                                  File(_tariffFilePath!)
                                                      .existsSync())
                                          ? (kIsWeb
                                              ? Image.network(
                                                  _tariffFilePath!,
                                                  fit: BoxFit.cover,
                                                )
                                              : Image.file(
                                                  File(_tariffFilePath!),
                                                  fit: BoxFit.cover,
                                                ))
                                          : Icon(
                                              Icons.image_outlined,
                                              size: 22.sp,
                                              color: const Color(0xFF15468D),
                                            ),
                                    ),
                                    SizedBox(width: 12.w),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          TrText(
                                            _tariffFileName ??
                                                'Upload Tariff Image',
                                            style: GoogleFonts.inter(
                                              fontSize: 13.5.sp,
                                              fontWeight: FontWeight.w600,
                                              color: const Color(0xFF0F172A),
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          SizedBox(height: 2.h),
                                          TrText(
                                            'JPG or PNG (Max. 5MB)',
                                            style: GoogleFonts.inter(
                                              fontSize: 11.5.sp,
                                              color: const Color(0xFF64748B),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (_tariffFilePath != null)
                                      IconButton(
                                        onPressed: () {
                                          setState(() {
                                            _tariffFileName = null;
                                            _tariffFilePath = null;
                                          });
                                        },
                                        icon: Icon(
                                          Icons.close_rounded,
                                          size: 20.sp,
                                          color: const Color(0xFF64748B),
                                        ),
                                        padding: EdgeInsets.zero,
                                        constraints: const BoxConstraints(),
                                      )
                                    else
                                      Icon(
                                        Icons.upload_file_rounded,
                                        size: 22.sp,
                                        color: const Color(0xFF15468D),
                                      ),
                                  ],
                                ),
                              ),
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
        text: text,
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
    IconData? prefixIcon,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    int? maxLength,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      maxLength: maxLength,
      style: GoogleFonts.inter(
        fontSize: 14.sp,
        fontWeight: FontWeight.w500,
        color: const Color(0xFF0F172A),
      ),
      validator: validator,
      buildCounter: maxLength != null
          ? (context,
              {required currentLength, required isFocused, maxLength}) {
              return TrText(
                '$currentLength/$maxLength',
                style: GoogleFonts.inter(
                  fontSize: 11.sp,
                  color: const Color(0xFF94A3B8),
                ),
              );
            }
          : null,
      decoration: InputDecoration(
        hintText: hintText,
        prefixIcon: prefixIcon != null
            ? Icon(prefixIcon, size: 18.sp, color: const Color(0xFF64748B))
            : null,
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

  Widget _buildInstallmentTypeDropdown() {
    return DropdownButtonFormField<String>(
      isExpanded: true,
      initialValue: _selectedFrequency,
      decoration: InputDecoration(
        hintText: 'Select Type',
        hintStyle: GoogleFonts.inter(
          fontSize: 13.5.sp,
          color: const Color(0xFF94A3B8),
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 14.h),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10.r),
          borderSide: const BorderSide(color: Color(0xFFCBD5E1), width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10.r),
          borderSide: const BorderSide(color: Color(0xFF15468D), width: 1),
        ),
      ),
      items: _frequencies
          .map((d) => DropdownMenuItem(
                value: d,
                child: TrText(
                  d,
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
            _selectedFrequency = val;
          });
        }
      },
    );
  }
}
