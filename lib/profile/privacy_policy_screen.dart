import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';
import '../services/terms_api.dart';
import 'logout_bottom_sheet.dart';
import '../widgets/tr_text.dart';

class PrivacyPolicyScreen extends StatefulWidget {
  final bool showDataDeletion;

  const PrivacyPolicyScreen({super.key, this.showDataDeletion = true});

  @override
  State<PrivacyPolicyScreen> createState() => _PrivacyPolicyScreenState();
}

class _PrivacyPolicyScreenState extends State<PrivacyPolicyScreen> {
  bool _isLoading = true;
  String? _errorMessage;

  String _screenTitle = '';
  String _headerTitle = '';
  String _headerDescription = '';
  String _lastUpdated = '';
  List<Map<String, dynamic>> _sections = [];

  @override
  void initState() {
    super.initState();
    _loadPrivacyPolicy();
  }

  Future<void> _loadPrivacyPolicy() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final result = await TermsApi.fetchPrivacyPolicy();
    if (!mounted) return;

    final status = result['status']?.toString().trim().toLowerCase() ?? '';
    final hasError = result['error'] == true ||
        result['error'] == 'true' ||
        (status.isNotEmpty && status != 'success');

    dynamic rawData = result['data'];
    if (rawData is String && rawData.trim().isNotEmpty) {
      try {
        rawData = jsonDecode(rawData);
      } catch (_) {}
    }

    if (hasError || rawData is! Map) {
      setState(() {
        _isLoading = false;
        _errorMessage = (result['message'] ??
                result['error_msg'] ??
                'Unable to load Privacy Policy.')
            .toString();
      });
      return;
    }

    final data = Map<String, dynamic>.from(rawData);
    final rawMeta = data['metadata'];
    final metadata = rawMeta is Map
        ? Map<String, dynamic>.from(rawMeta)
        : const <String, dynamic>{};

    final rawSections = data['sections'] ?? result['sections'];
    final parsedSections = <Map<String, dynamic>>[];
    if (rawSections is List) {
      for (final item in rawSections) {
        if (item is Map) {
          parsedSections.add(Map<String, dynamic>.from(item));
        }
      }
      parsedSections.sort((a, b) {
        final orderA = int.tryParse('${a['order'] ?? 0}') ?? 0;
        final orderB = int.tryParse('${b['order'] ?? 0}') ?? 0;
        return orderA.compareTo(orderB);
      });
    }

    setState(() {
      _lastUpdated =
          (data['Last Updated'] ?? data['last_updated'] ?? '')
              .toString()
              .trim();
      _screenTitle = (metadata['screen_title'] ?? '').toString().trim();
      _headerTitle = (metadata['header_title'] ?? '').toString().trim();
      _headerDescription =
          (metadata['header_description'] ?? '').toString().trim();
      _sections = parsedSections;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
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
          _screenTitle.isNotEmpty ? _screenTitle : 'Privacy Policy',
          style: GoogleFonts.inter(
            fontSize: 18.sp,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF172B4D),
          ),
        ),
        centerTitle: false,
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primaryBlue),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.error_outline_rounded,
                size: 44.sp,
                color: const Color(0xFF64748B),
              ),
              SizedBox(height: 12.h),
              TrText(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 14.sp,
                  color: const Color(0xFF475569),
                  height: 1.4,
                ),
              ),
              SizedBox(height: 16.h),
              ElevatedButton(
                onPressed: _loadPrivacyPolicy,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryBlue,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24.r),
                  ),
                ),
                child: TrText(
                  'Retry',
                  style: GoogleFonts.inter(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (_headerTitle.isEmpty &&
        _headerDescription.isEmpty &&
        _sections.isEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TrText(
                'No privacy policy content available.',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 14.sp,
                  color: const Color(0xFF475569),
                ),
              ),
              SizedBox(height: 14.h),
              ElevatedButton(
                onPressed: _loadPrivacyPolicy,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryBlue,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24.r),
                  ),
                ),
                child: TrText(
                  'Retry',
                  style: GoogleFonts.inter(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadPrivacyPolicy,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_headerTitle.isNotEmpty || _headerDescription.isNotEmpty) ...[
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(16.r),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(14.r),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_headerTitle.isNotEmpty)
                      TrText(
                        _headerTitle,
                        style: GoogleFonts.inter(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primaryBlue,
                        ),
                      ),
                    if (_headerTitle.isNotEmpty &&
                        _headerDescription.isNotEmpty)
                      SizedBox(height: 6.h),
                    if (_headerDescription.isNotEmpty)
                      TrText(
                        _headerDescription,
                        style: GoogleFonts.inter(
                          fontSize: 13.sp,
                          color: const Color(0xFF475569),
                          height: 1.45,
                        ),
                      ),
                  ],
                ),
              ),
              SizedBox(height: 20.h),
            ],

            ..._sections.map((section) {
              final title = (section['title'] ?? '').toString().trim();
              final content = (section['content'] ?? '').toString().trim();
              if (title.isEmpty && content.isEmpty) {
                return const SizedBox.shrink();
              }
              return _buildPolicyItem(
                title: title,
                description: content,
              );
            }),

            if (_lastUpdated.isNotEmpty) ...[
              SizedBox(height: 8.h),
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(16.r),
                decoration: BoxDecoration(
                  color: const Color(0xFFE0F2FE),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: TrText(
                  'Last Updated: $_lastUpdated',
                  style: GoogleFonts.inter(
                    fontSize: 13.5.sp,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF0369A1),
                  ),
                ),
              ),
            ],

            if (widget.showDataDeletion) ...[
              SizedBox(height: 24.h),

              // Red outlined: Request data deletion
              SizedBox(
                width: double.infinity,
                height: 48.h,
                child: OutlinedButton(
                  onPressed: () {
                    showDeleteAccountBottomSheet(context);
                  },
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(
                      color: Color(0xFFEF4444),
                      width: 1.2,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                  child: TrText(
                    'Request data deletion',
                    style: GoogleFonts.inter(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFFEF4444),
                    ),
                  ),
                ),
              ),
            ],

            SizedBox(height: 24.h),
          ],
        ),
      ),
    );
  }

  Widget _buildPolicyItem({
    required String title,
    required String description,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: 22.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title.isNotEmpty)
            TrText(
              title,
              style: GoogleFonts.inter(
                fontSize: 15.sp,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF0F172A),
              ),
            ),
          if (title.isNotEmpty && description.isNotEmpty) SizedBox(height: 6.h),
          if (description.isNotEmpty)
            TrText(
              description,
              style: GoogleFonts.inter(
                fontSize: 13.5.sp,
                color: const Color(0xFF475569),
                height: 1.45,
              ),
            ),
        ],
      ),
    );
  }
}
