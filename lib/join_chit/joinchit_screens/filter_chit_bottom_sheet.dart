import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:true_chit/widgets/tr_text.dart';

void showFilterChitGroupsBottomSheet(
  BuildContext context, {
  ValueChanged<Map<String, dynamic>>? onApply,
}) {
  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (BuildContext ctx) {
      return _FilterChitGroupsContent(onApply: onApply);
    },
  );
}

class _FilterChitGroupsContent extends StatefulWidget {
  final ValueChanged<Map<String, dynamic>>? onApply;

  const _FilterChitGroupsContent({this.onApply});

  @override
  State<_FilterChitGroupsContent> createState() =>
      _FilterChitGroupsContentState();
}

class _FilterChitGroupsContentState extends State<_FilterChitGroupsContent> {
  String? _selectedAmount;
  final List<String> _amounts = [
    '25,000 - 50,000',
    '50,000 - 1,00,000',
    '1,00,000 - 2,00,000',
    '2,00,000 + ',
  ];

  String? _selectedDuration;
  final List<String> _durations = ['Weekly', 'Monthly', 'Bi-Monthly'];

  String? _selectedAvailability;
  final List<String> _availabilities = ['Available groups', 'All groups'];

  final TextEditingController _locationController = TextEditingController();

  @override
  void dispose() {
    _locationController.dispose();
    super.dispose();
  }

  void _clearAll() {
    setState(() {
      _selectedAmount = null;
      _selectedDuration = null;
      _selectedAvailability = null;
      _locationController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(24.r),
            topRight: Radius.circular(24.r),
          ),
        ),
        padding: EdgeInsets.fromLTRB(20.w, 18.h, 20.w, 24.h),
        child: SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Row
              Row(
                children: [
                  Container(
                    width: 38.w,
                    height: 38.w,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE1EDFC),
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                    padding: EdgeInsets.all(8.r),
                    child: Image.asset(
                      'assets/joinchit/sortby.png',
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
                      'Filter Chit Groups',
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

              // 1. Chit Amount
              TrText(
                'Chit Amount',
                style: GoogleFonts.inter(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF092147),
                  height: 1.0,
                  letterSpacing: 0,
                ),
              ),
              SizedBox(height: 8.h),
              DropdownButtonFormField<String>(
                isExpanded: true,
                value: _selectedAmount,
                hint: TrText(
                  'Select the chit amount',
                  style: GoogleFonts.inter(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w400,
                    color: const Color(0xFF94A3B8),
                  ),
                ),
                decoration: InputDecoration(
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 14.w,
                    vertical: 12.h,
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.r),
                    borderSide: const BorderSide(
                      color: Color(0xFFCAD8EA),
                      width: 1,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.r),
                    borderSide: const BorderSide(
                      color: Color(0xFF15468D),
                      width: 1,
                    ),
                  ),
                ),
                items: _amounts.map((am) {
                  return DropdownMenuItem(
                    value: am,
                    child: TrText(
                      am,
                      style: GoogleFonts.inter(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF0F172A),
                      ),
                    ),
                  );
                }).toList(),
                onChanged: (val) {
                  setState(() => _selectedAmount = val);
                },
              ),

              SizedBox(height: 18.h),

              // 2. Duration
              TrText(
                'Duration',
                style: GoogleFonts.inter(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF092147),
                  height: 1.0,
                  letterSpacing: 0,
                ),
              ),
              SizedBox(height: 10.h),
              Row(
                children: _durations.map((d) {
                  final isSelected = _selectedDuration == d;
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 4.w),
                      child: InkWell(
                        onTap: () => setState(
                          () => _selectedDuration = (isSelected ? null : d),
                        ),
                        borderRadius: BorderRadius.circular(20.r),
                        child: Container(
                          padding: EdgeInsets.symmetric(vertical: 10.h),
                          decoration: BoxDecoration(
                            gradient: isSelected
                                ? const LinearGradient(
                                    begin: Alignment.centerLeft,
                                    end: Alignment.centerRight,
                                    colors: [
                                      Color(0xFF1E64C8),
                                      Color(0xFF184C9A),
                                    ],
                                  )
                                : null,
                            color: isSelected ? null : Colors.white,
                            borderRadius: BorderRadius.circular(20.r),
                            border: isSelected
                                ? null
                                : Border.all(
                                    color: const Color(0xFFCAD8EA),
                                    width: 1,
                                  ),
                          ),
                          child: Center(
                            child: TrText(
                              d,
                              style: GoogleFonts.inter(
                                fontSize: 13.sp,
                                fontWeight: isSelected
                                    ? FontWeight.w600
                                    : FontWeight.w500,
                                color: isSelected
                                    ? Colors.white
                                    : const Color(0xFF092147),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),

              SizedBox(height: 18.h),

              // 3. Location
              TrText(
                'Location',
                style: GoogleFonts.inter(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF092147),
                  height: 1.0,
                  letterSpacing: 0,
                ),
              ),
              SizedBox(height: 8.h),
              TextField(
                controller: _locationController,
                style: GoogleFonts.inter(
                  fontSize: 14.sp,
                  color: const Color(0xFF0F172A),
                ),
                decoration: InputDecoration(
                  hintText: context.tr('Search city / area'),
                  hintStyle: GoogleFonts.inter(
                    fontSize: 13.5.sp,
                    color: const Color(0xFF94A3B8),
                  ),
                  prefixIcon: Padding(
                    padding: EdgeInsets.all(15.r),
                    child: Image.asset(
                      'assets/profile_images/location.png',
                      color: Color(0xFF092147),
                      height: 15.h,
                      width: 15.w,
                    ),
                  ),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 14.w,
                    vertical: 12.h,
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.r),
                    borderSide: const BorderSide(
                      color: Color(0xFFCAD8EA),
                      width: 1,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.r),
                    borderSide: const BorderSide(
                      color: Color(0xFF15468D),
                      width: 1,
                    ),
                  ),
                ),
              ),

              SizedBox(height: 18.h),

              // 4. Availability
              TrText(
                'Availability',
                style: GoogleFonts.inter(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF092147),
                  height: 1.0,
                  letterSpacing: 0,
                ),
              ),
              SizedBox(height: 10.h),
              Row(
                children: _availabilities.map((av) {
                  final isSelected = _selectedAvailability == av;
                  return Padding(
                    padding: EdgeInsets.only(right: 10.w),
                    child: InkWell(
                      onTap: () => setState(
                        () => _selectedAvailability = (isSelected ? null : av),
                      ),
                      borderRadius: BorderRadius.circular(20.r),
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 18.w,
                          vertical: 10.h,
                        ),
                        decoration: BoxDecoration(
                          gradient: isSelected
                              ? const LinearGradient(
                                  begin: Alignment.centerLeft,
                                  end: Alignment.centerRight,
                                  colors: [
                                    Color(0xFF1E64C8),
                                    Color(0xFF184C9A),
                                  ],
                                )
                              : null,
                          color: isSelected ? null : Colors.white,
                          borderRadius: BorderRadius.circular(20.r),
                          border: isSelected
                              ? null
                              : Border.all(
                                  color: const Color(0xFFCAD8EA),
                                  width: 1,
                                ),
                        ),
                        child: TrText(
                          av,
                          style: GoogleFonts.inter(
                            fontSize: 13.sp,
                            fontWeight: isSelected
                                ? FontWeight.w600
                                : FontWeight.w500,
                            color: isSelected
                                ? Colors.white
                                : const Color(0xFF092147),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),

              SizedBox(height: 24.h),

              // Action Buttons: Clear All & Apply Filters
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 40.h,
                      child: OutlinedButton(
                        onPressed: _clearAll,
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(
                            color: Color(0xFF15468D),
                            width: 1,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24.r),
                          ),
                        ),
                        child: TrText(
                          'Clear All',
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
                        onPressed: () {
                          widget.onApply?.call({
                            'amount': _selectedAmount,
                            'duration': _selectedDuration,
                            'location': _locationController.text.trim(),
                            'availability': _selectedAvailability,
                          });
                          Navigator.pop(context);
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
                          'Apply Filters',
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

              SizedBox(height: 8.h),
            ],
          ),
        ),
      ),
    );
  }
}
