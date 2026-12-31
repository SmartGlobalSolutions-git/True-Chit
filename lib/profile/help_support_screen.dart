import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';
import '../services/terms_api.dart';
import '../services/version_api.dart';
import '../widgets/tr_text.dart';
import 'logout_bottom_sheet.dart';

class HelpSupportScreen extends StatefulWidget {
  const HelpSupportScreen({super.key});

  @override
  State<HelpSupportScreen> createState() => _HelpSupportScreenState();
}

class _HelpSupportScreenState extends State<HelpSupportScreen> {
  bool _isLoading = true;
  String? _errorMessage;

  String _screenTitle = '';
  String _headerTitle = '';
  String _headerDescription = '';
  List<Map<String, dynamic>> _contacts = [];
  List<Map<String, dynamic>> _sections = [];

  @override
  void initState() {
    super.initState();
    _loadHelpSupport();
  }

  Future<void> _loadHelpSupport() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final result = await TermsApi.fetchHelpSupport();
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
                'Unable to load Help & Support.')
            .toString();
      });
      return;
    }

    final data = Map<String, dynamic>.from(rawData);
    final rawMeta = data['metadata'];
    final metadata = rawMeta is Map
        ? Map<String, dynamic>.from(rawMeta)
        : const <String, dynamic>{};

    final parsedContacts = _parseSortedList(data['contacts'] ?? result['contacts']);
    final parsedSections = _parseSortedList(data['sections'] ?? result['sections']);

    setState(() {
      _screenTitle = (metadata['screen_title'] ?? '').toString().trim();
      _headerTitle = (metadata['header_title'] ?? '').toString().trim();
      _headerDescription =
          (metadata['header_description'] ?? '').toString().trim();
      _contacts = parsedContacts;
      _sections = parsedSections;
      _isLoading = false;
    });
  }

  List<Map<String, dynamic>> _parseSortedList(dynamic rawList) {
    final items = <Map<String, dynamic>>[];
    if (rawList is List) {
      for (final item in rawList) {
        if (item is Map) {
          items.add(Map<String, dynamic>.from(item));
        }
      }
      items.sort((a, b) {
        final orderA = int.tryParse('${a['order'] ?? 0}') ?? 0;
        final orderB = int.tryParse('${b['order'] ?? 0}') ?? 0;
        return orderA.compareTo(orderB);
      });
    }
    return items;
  }

  IconData _iconForContact(String contactKey, String actionType) {
    final key = contactKey.toLowerCase();
    final type = actionType.toLowerCase();
    if (key == 'phone' || type == 'tel') return Icons.phone_outlined;
    if (key == 'email' || type == 'mailto') return Icons.mail_outline_rounded;
    if (key == 'whatsapp') return Icons.chat_bubble_outline_rounded;
    if (key == 'website' || type == 'url') return Icons.language_rounded;
    return Icons.support_agent_rounded;
  }

  Future<void> _handleContactTap(Map<String, dynamic> contact) async {
    final actionType =
        (contact['action_type'] ?? '').toString().trim().toLowerCase();
    final contactKey =
        (contact['contact_key'] ?? '').toString().trim().toLowerCase();
    final value = (contact['value'] ?? '').toString().trim();
    var actionUrl = (contact['action_url'] ?? '').toString().trim();

    if (actionUrl.isEmpty && value.isNotEmpty) {
      if (actionType == 'tel' || contactKey == 'phone') {
        actionUrl = 'tel:$value';
      } else if (actionType == 'mailto' || contactKey == 'email') {
        actionUrl = 'mailto:$value';
      } else if (actionType == 'url' || contactKey == 'website') {
        actionUrl = value.startsWith('http') ? value : 'https://$value';
      }
    }

    if (actionUrl.isNotEmpty) {
      final opened = await VersionApi.openDownloadUrl(actionUrl);
      if (opened) return;
    }

    final textToCopy = value.isNotEmpty ? value : actionUrl;
    if (textToCopy.isEmpty) return;

    await Clipboard.setData(ClipboardData(text: textToCopy));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Copied: $textToCopy',
          style: GoogleFonts.inter(fontSize: 13.sp),
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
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
          _screenTitle.isNotEmpty ? _screenTitle : 'Help & Support',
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
            Expanded(child: _buildBody()),
            Padding(
              padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 16.h),
              child: SessionActionOutlinedButton(
                label: 'Delete Account',
                iconAsset: 'assets/profile_images/delete.png',
                onPressed: () => showDeleteAccountBottomSheet(context),
              ),
            ),
          ],
        ),
      ),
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
                onPressed: _loadHelpSupport,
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
        _contacts.isEmpty &&
        _sections.isEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TrText(
                'No support information available.',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 14.sp,
                  color: const Color(0xFF475569),
                ),
              ),
              SizedBox(height: 14.h),
              ElevatedButton(
                onPressed: _loadHelpSupport,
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
      onRefresh: _loadHelpSupport,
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

            // Dynamic Contact Options from API
            if (_contacts.isNotEmpty) ...[
              ..._contacts.map((contact) => _buildContactTile(contact)),
              SizedBox(height: 12.h),
            ],

            // Dynamic Sections from API
            ..._sections.map((section) {
              final title = (section['title'] ?? '').toString().trim();
              final content = (section['content'] ?? '').toString().trim();
              if (title.isEmpty && content.isEmpty) {
                return const SizedBox.shrink();
              }
              return _buildSectionItem(
                title: title,
                description: content,
              );
            }),

            SizedBox(height: 20.h),
          ],
        ),
      ),
    );
  }

  Widget _buildContactTile(Map<String, dynamic> contact) {
    final label = (contact['label'] ?? '').toString().trim();
    final value = (contact['value'] ?? '').toString().trim();
    final contactKey = (contact['contact_key'] ?? '').toString().trim();
    final actionType = (contact['action_type'] ?? '').toString().trim();

    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: InkWell(
        onTap: () => _handleContactTap(contact),
        borderRadius: BorderRadius.circular(14.r),
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.all(14.r),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Row(
            children: [
              Container(
                width: 42.w,
                height: 42.w,
                decoration: BoxDecoration(
                  color: const Color(0xFFE0F2FE),
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Icon(
                  _iconForContact(contactKey, actionType),
                  size: 20.sp,
                  color: AppColors.primaryBlue,
                ),
              ),
              SizedBox(width: 14.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (label.isNotEmpty)
                      TrText(
                        label,
                        style: GoogleFonts.inter(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF0F172A),
                        ),
                      ),
                    if (label.isNotEmpty && value.isNotEmpty)
                      SizedBox(height: 3.h),
                    if (value.isNotEmpty)
                      Text(
                        value,
                        style: GoogleFonts.inter(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF475569),
                        ),
                      ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                size: 20.sp,
                color: const Color(0xFF64748B),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionItem({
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
