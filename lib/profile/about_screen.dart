import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';
import '../services/terms_api.dart';
import '../widgets/tr_text.dart';

class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  bool _isLoading = true;
  String? _errorMessage;

  String _screenTitle = '';
  String _headerTitle = '';
  String _headerDescription = '';
  String _appVersion = '';
  String _footerText = '';
  List<Map<String, dynamic>> _sections = [];

  @override
  void initState() {
    super.initState();
    _loadAboutUs();
  }

  Future<void> _loadAboutUs() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final result = await TermsApi.fetchAboutUs();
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
                'Unable to load About True Chit.')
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

    final resolvedVersion = (metadata['app_version'] ??
            data['Version'] ??
            data['version'] ??
            '')
        .toString()
        .trim();

    setState(() {
      _screenTitle = (metadata['screen_title'] ?? '').toString().trim();
      _headerTitle = (metadata['header_title'] ?? '').toString().trim();
      _headerDescription =
          (metadata['header_description'] ?? '').toString().trim();
      _appVersion = resolvedVersion;
      _footerText = (metadata['footer_text'] ?? '').toString().trim();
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
          _screenTitle.isNotEmpty ? _screenTitle : 'About True Chit',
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
                onPressed: _loadAboutUs,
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
                'No about content available.',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 14.sp,
                  color: const Color(0xFF475569),
                ),
              ),
              SizedBox(height: 14.h),
              ElevatedButton(
                onPressed: _loadAboutUs,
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
      onRefresh: _loadAboutUs,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Logo & Version
            Center(
              child: Column(
                children: [
                  Image.asset(
                    'assets/login_images/logo_with_name.png',
                    height: 38.h,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) => Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.change_circle_rounded,
                          size: 28.sp,
                          color: const Color(0xFF00897B),
                        ),
                        SizedBox(width: 8.w),
                        Text(
                          'TRUECHIT',
                          style: GoogleFonts.inter(
                            fontSize: 20.sp,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.6,
                            color: AppColors.primaryBlue,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (_appVersion.isNotEmpty) ...[
                    SizedBox(height: 6.h),
                    TrText(
                      'Version $_appVersion',
                      style: GoogleFonts.inter(
                        fontSize: 12.sp,
                        color: const Color(0xFF94A3B8),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ],
              ),
            ),

            SizedBox(height: 20.h),

            // Header Card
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

            // Dynamic Sections (Heading + Content layout)
            ..._sections.map((section) {
              final sectionKey =
                  (section['section_key'] ?? '').toString().trim();
              final title = (section['title'] ?? '').toString().trim();
              final content = (section['content'] ?? '').toString().trim();
              if (title.isEmpty && content.isEmpty) {
                return const SizedBox.shrink();
              }
              if (content.isEmpty) {
                return Padding(
                  padding: EdgeInsets.only(top: 4.h, bottom: 14.h),
                  child: TrText(
                    title,
                    style: GoogleFonts.inter(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primaryBlue,
                    ),
                  ),
                );
              }
              if (sectionKey == 'disclaimer') {
                return Container(
                  width: double.infinity,
                  margin: EdgeInsets.only(bottom: 20.h),
                  padding: EdgeInsets.all(16.r),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF7EA),
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(color: const Color(0xFFFFEDD5)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (title.isNotEmpty)
                        TrText(
                          title,
                          style: GoogleFonts.inter(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF92400E),
                          ),
                        ),
                      if (title.isNotEmpty) SizedBox(height: 6.h),
                      TrText(
                        content,
                        style: GoogleFonts.inter(
                          fontSize: 13.sp,
                          color: const Color(0xFF78350F),
                          height: 1.45,
                        ),
                      ),
                    ],
                  ),
                );
              }
              return _buildAboutItem(
                title: title,
                description: content,
              );
            }),

            if (_footerText.isNotEmpty) ...[
              SizedBox(height: 8.h),
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(16.r),
                decoration: BoxDecoration(
                  color: const Color(0xFFE0F2FE),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: TrText(
                  _footerText,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.inter(
                    fontSize: 12.5.sp,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF0369A1),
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

  Widget _buildAboutItem({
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
