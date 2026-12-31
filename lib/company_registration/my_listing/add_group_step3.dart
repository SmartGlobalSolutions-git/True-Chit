import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:true_chit/widgets/smooth_page_route.dart';
import '../../constants/app_colors.dart';
import 'add_group_step4.dart';
import 'add_group_stepper.dart';
import 'chit_group_model.dart';
import 'package:true_chit/widgets/tr_text.dart';

class AddGroupStep3Screen extends StatefulWidget {
  final ChitGroupModel model;

  const AddGroupStep3Screen({super.key, required this.model});

  @override
  State<AddGroupStep3Screen> createState() => _AddGroupStep3ScreenState();
}

class _AddGroupStep3ScreenState extends State<AddGroupStep3Screen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _psoNoController;
  late TextEditingController _agrNumController;
  late TextEditingController _fdNoController;
  late TextEditingController _fdAmountController;

  DateTime? _selectedPsoDate;
  DateTime? _selectedAgrDate;
  DateTime? _selectedFdDate;
  DateTime? _selectedFdMaturity;

  @override
  void initState() {
    super.initState();
    final m = widget.model;
    _psoNoController = TextEditingController(text: m.psoNo);
    _agrNumController = TextEditingController(text: m.agrNum);
    _fdNoController = TextEditingController(text: m.fdNo);
    _fdAmountController = TextEditingController(text: m.fdAmount);

    if (m.psoDate.isNotEmpty) {
      _selectedPsoDate = DateTime.tryParse(m.psoDate);
    }
    if (m.agrDate.isNotEmpty) {
      _selectedAgrDate = DateTime.tryParse(m.agrDate);
    }
    if (m.fdDate.isNotEmpty) {
      _selectedFdDate = DateTime.tryParse(m.fdDate);
    }
    if (m.fdMaturity.isNotEmpty) {
      _selectedFdMaturity = DateTime.tryParse(m.fdMaturity);
    }
  }

  @override
  void dispose() {
    _psoNoController.dispose();
    _agrNumController.dispose();
    _fdNoController.dispose();
    _fdAmountController.dispose();
    super.dispose();
  }

  Future<void> _pickDate({
    required DateTime? current,
    required ValueChanged<DateTime> onPicked,
  }) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: current ?? DateTime.now(),
      firstDate: DateTime(2015),
      lastDate: DateTime(2045),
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
      setState(() => onPicked(picked));
    }
  }

  String _formatDate(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: TrText(message),
        backgroundColor: const Color(0xFFEF4444),
      ),
    );
  }

  void _onNext() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_selectedPsoDate == null) {
      _showError('Please select PSO date');
      return;
    }
    if (_selectedAgrDate == null) {
      _showError('Please select Agreement date');
      return;
    }

    final updatedModel = widget.model.copyWith(
      psoDate: _formatDate(_selectedPsoDate!),
      psoNo: _psoNoController.text.trim(),
      agrDate: _formatDate(_selectedAgrDate!),
      agrNum: _agrNumController.text.trim(),
      fdDate: _selectedFdDate != null ? _formatDate(_selectedFdDate!) : '',
      fdNo: _fdNoController.text.trim(),
      fdMaturity: _selectedFdMaturity != null
          ? _formatDate(_selectedFdMaturity!)
          : '',
      fdAmount: _fdAmountController.text.trim(),
    );

    Navigator.push(
      context,
      SmoothPageRoute(
        builder: (context) => AddGroupStep4Screen(model: updatedModel),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  physics: const ClampingScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const AddGroupHeaderStepper(
                        currentStep: 3,
                        title: 'PSO, Agreement & FD',
                        subtitle:
                            'Enter PSO and Agreement details along with optional FD information.',
                      ),
                      SizedBox(height: 16.h),

                      // Card 1: PSO & Agreement Details (Required)
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.w),
                        child: _buildCardContainer(
                          icon: Icons.gavel_outlined,
                          title: 'PSO & Agreement Details',
                          children: [
                            _buildLabel('PSO Date', isRequired: true),
                            SizedBox(height: 6.h),
                            _buildDatePickerField(
                              selectedDate: _selectedPsoDate,
                              hintText: 'Select PSO Date (YYYY-MM-DD)',
                              onTap: () => _pickDate(
                                current: _selectedPsoDate,
                                onPicked: (d) => _selectedPsoDate = d,
                              ),
                            ),
                            SizedBox(height: 16.h),
                            _buildLabel('PSO Number', isRequired: true),
                            SizedBox(height: 6.h),
                            _buildTextField(
                              controller: _psoNoController,
                              hintText: 'e.g., 2',
                              prefixIcon: Icons.numbers_outlined,
                              validator: (v) => (v == null || v.trim().isEmpty)
                                  ? 'Please enter PSO number'
                                  : null,
                            ),
                            SizedBox(height: 16.h),
                            _buildLabel('Agreement Date', isRequired: true),
                            SizedBox(height: 6.h),
                            _buildDatePickerField(
                              selectedDate: _selectedAgrDate,
                              hintText: 'Select Agreement Date (YYYY-MM-DD)',
                              onTap: () => _pickDate(
                                current: _selectedAgrDate,
                                onPicked: (d) => _selectedAgrDate = d,
                              ),
                            ),
                            SizedBox(height: 16.h),
                            _buildLabel('Agreement Number', isRequired: true),
                            SizedBox(height: 6.h),
                            _buildTextField(
                              controller: _agrNumController,
                              hintText: 'e.g., 123',
                              prefixIcon: Icons.receipt_long_outlined,
                              validator: (v) => (v == null || v.trim().isEmpty)
                                  ? 'Please enter agreement number'
                                  : null,
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: 16.h),

                      // Card 2: FD Details (Optional)
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.w),
                        child: _buildCardContainer(
                          icon: Icons.account_balance_outlined,
                          title: 'FD Details (Optional)',
                          children: [
                            _buildLabel('FD Date', isRequired: false),
                            SizedBox(height: 6.h),
                            _buildDatePickerField(
                              selectedDate: _selectedFdDate,
                              hintText: 'Select FD Date (Optional)',
                              onTap: () => _pickDate(
                                current: _selectedFdDate,
                                onPicked: (d) => _selectedFdDate = d,
                              ),
                              onClear: _selectedFdDate != null
                                  ? () => setState(() => _selectedFdDate = null)
                                  : null,
                            ),
                            SizedBox(height: 16.h),
                            _buildLabel('FD Number', isRequired: false),
                            SizedBox(height: 6.h),
                            _buildTextField(
                              controller: _fdNoController,
                              hintText: 'e.g., 12',
                              prefixIcon: Icons.confirmation_number_outlined,
                            ),
                            SizedBox(height: 16.h),
                            _buildLabel('FD Maturity Date', isRequired: false),
                            SizedBox(height: 6.h),
                            _buildDatePickerField(
                              selectedDate: _selectedFdMaturity,
                              hintText: 'Select FD Maturity Date (Optional)',
                              onTap: () => _pickDate(
                                current: _selectedFdMaturity,
                                onPicked: (d) => _selectedFdMaturity = d,
                              ),
                              onClear: _selectedFdMaturity != null
                                  ? () => setState(
                                      () => _selectedFdMaturity = null)
                                  : null,
                            ),
                            SizedBox(height: 16.h),
                            _buildLabel('FD Amount', isRequired: false),
                            SizedBox(height: 6.h),
                            _buildTextField(
                              controller: _fdAmountController,
                              hintText: 'e.g., 45000',
                              prefixText: '',
                              keyboardType: TextInputType.number,
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: 24.h),
                    ],
                  ),
                ),
              ),

              // Bottom Navigation Buttons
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
                child: Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 48.h,
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(context),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(
                                color: Color(0xFF15468D), width: 1.2),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24.r),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.arrow_back_ios_new_rounded,
                                size: 15.sp,
                                color: const Color(0xFF15468D),
                              ),
                              SizedBox(width: 6.w),
                              TrText(
                                'Previous',
                                style: GoogleFonts.inter(
                                  fontSize: 14.5.sp,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF15468D),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 14.w),
                    Expanded(
                      child: SizedBox(
                        height: 48.h,
                        child: ElevatedButton(
                          onPressed: _onNext,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryBlue,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24.r),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              TrText(
                                'Next',
                                style: GoogleFonts.inter(
                                  fontSize: 14.5.sp,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              SizedBox(width: 6.w),
                              Icon(
                                Icons.arrow_forward_ios_rounded,
                                size: 15.sp,
                                color: Colors.white,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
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

  Widget _buildLabel(String text, {bool isRequired = false}) {
    return RichText(
      text: TextSpan(
        text: text,
        style: GoogleFonts.inter(
          fontSize: 13.sp,
          fontWeight: FontWeight.w600,
          color: const Color(0xFF334155),
        ),
        children: isRequired
            ? [
                TextSpan(
                  text: ' *',
                  style: GoogleFonts.inter(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFFEF4444),
                  ),
                ),
              ]
            : null,
      ),
    );
  }

  Widget _buildDatePickerField({
    required DateTime? selectedDate,
    required String hintText,
    required VoidCallback onTap,
    VoidCallback? onClear,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10.r),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10.r),
          border: Border.all(
            color: const Color(0xFFCBD5E1),
            width: 1,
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
            Expanded(
              child: TrText(
                selectedDate != null ? _formatDate(selectedDate) : hintText,
                style: GoogleFonts.inter(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w500,
                  color: selectedDate != null
                      ? const Color(0xFF0F172A)
                      : const Color(0xFF94A3B8),
                ),
              ),
            ),
            if (onClear != null)
              GestureDetector(
                onTap: onClear,
                child: Padding(
                  padding: EdgeInsets.only(right: 6.w),
                  child: Icon(
                    Icons.close_rounded,
                    size: 18.sp,
                    color: const Color(0xFF64748B),
                  ),
                ),
              ),
            Icon(
              Icons.calendar_month_outlined,
              size: 18.sp,
              color: const Color(0xFF64748B),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    IconData? prefixIcon,
    String? prefixText,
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
        prefixIcon: prefixIcon != null
            ? Icon(
                prefixIcon,
                size: 18.sp,
                color: const Color(0xFF64748B),
              )
            : null,
        prefixText: prefixText,
        prefixStyle: GoogleFonts.inter(
          fontSize: 14.sp,
          fontWeight: FontWeight.w600,
          color: const Color(0xFF64748B),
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
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10.r),
          borderSide: const BorderSide(color: Color(0xFFEF4444), width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10.r),
          borderSide: const BorderSide(color: Color(0xFFEF4444), width: 1),
        ),
      ),
    );
  }
}
