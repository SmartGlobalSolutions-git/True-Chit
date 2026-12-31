import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:true_chit/widgets/smooth_page_route.dart';
import '../../services/common_form_api.dart';
import '../../services/version_api.dart';
import '../../widgets/chit_owner_logo.dart';
import 'enquiry_coin_flow_sheets.dart';
import 'notifications_screen.dart';
import 'package:true_chit/widgets/tr_text.dart';

class ChitGroupDetailsScreen extends StatefulWidget {
  final Map<String, dynamic>? chitData;

  const ChitGroupDetailsScreen({super.key, this.chitData});

  @override
  State<ChitGroupDetailsScreen> createState() => _ChitGroupDetailsScreenState();
}

class _ChitGroupDetailsScreenState extends State<ChitGroupDetailsScreen> {
  int _selectedTab = 0; // 0: Tariff, 1: Group Info
  String? _resolvedPhone;
  bool _isResolvingCall = false;

  @override
  void initState() {
    super.initState();
    _preloadOwnerPhone();
  }

  Future<void> _preloadOwnerPhone() async {
    final phone = await _resolveOwnerPhone();
    if (mounted && phone.isNotEmpty) {
      setState(() {
        _resolvedPhone = phone;
      });
    }
  }

  Future<String> _resolveOwnerPhone() async {
    final chit = widget.chitData ?? const <String, dynamic>{};

    final directOwnerMobile = '${chit['ownerMobile'] ?? ''}'.trim();
    if (RegExp(r'\d{6,}').hasMatch(directOwnerMobile)) {
      return directOwnerMobile;
    }

    final ledId = '${chit['ledId'] ?? ''}'.trim();
    if (ledId.isNotEmpty) {
      final profileMobile = await CommonFormApi.fetchUserMobileById(ledId);
      if (profileMobile.isNotEmpty) {
        return profileMobile;
      }
    }

    final contactInfo = '${chit['contactInfo'] ?? ''}'.trim();
    if (RegExp(r'\d{6,}').hasMatch(contactInfo)) {
      return contactInfo;
    }

    return '';
  }

  Future<void> _onCallPressed() async {
    if (_isResolvingCall) return;

    var phone = _resolvedPhone ?? '';
    if (phone.isEmpty) {
      setState(() => _isResolvingCall = true);
      phone = await _resolveOwnerPhone();
      if (!mounted) return;
      setState(() {
        _isResolvingCall = false;
        if (phone.isNotEmpty) _resolvedPhone = phone;
      });
    }

    if (phone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: TrText('Phone number not available for this company'),
          backgroundColor: Color(0xFFEF4444),
        ),
      );
      return;
    }

    await VersionApi.openDownloadUrl('tel:$phone');
  }

  @override
  Widget build(BuildContext context) {
    final chit = widget.chitData ?? const <String, dynamic>{};
    final companyName = '${chit['companyName'] ?? '-'}';
    final location = '${chit['location'] ?? '-'}';
    final amount = '${chit['amount'] ?? '-'}';
    final tickets = '${chit['tickets'] ?? '-'}';
    final tariffImageUrl = '${chit['tariffImageUrl'] ?? ''}'.trim();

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
          'Chit Group Details',
          style: GoogleFonts.inter(
            fontSize: 18.sp,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF172B4D),
          ),
        ),
        centerTitle: false,
        actions: [
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                SmoothPageRoute(
                  builder: (context) => const NotificationsScreen(),
                ),
              );
            },
            icon: Image.asset(
              'assets/joinchit/notification_button.png',
              width: 24.w,
              height: 24.w,
              fit: BoxFit.contain,
            ),
            splashRadius: 22.r,
          ),
          SizedBox(width: 8.w),
        ],
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: Color(0xFFD0D3D7)),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                physics: const ClampingScrollPhysics(),
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
                child: Column(
                  children: [
                    // Header Overview Card
                    _buildHeaderOverviewCard(
                      companyName: companyName,
                      location: location,
                      amount: amount,
                      tickets: tickets,
                    ),

                    SizedBox(height: 16.h),

                    // Tab Selector: Tariff vs Group Info
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(4.r),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(28.r),
                        border: Border.all(
                          color: const Color(0xFFDCE5F0),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: InkWell(
                              onTap: () => setState(() => _selectedTab = 0),
                              borderRadius: BorderRadius.circular(24.r),
                              child: Container(
                                padding: EdgeInsets.symmetric(vertical: 10.h),
                                decoration: BoxDecoration(
                                  gradient: _selectedTab == 0
                                      ? const LinearGradient(
                                          begin: Alignment.centerLeft,
                                          end: Alignment.centerRight,
                                          colors: [
                                            Color(0xFF1E64C8),
                                            Color(0xFF174B97),
                                          ], // 92.97deg
                                        )
                                      : null,
                                  color: _selectedTab == 0
                                      ? null
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(24.r),
                                  boxShadow: _selectedTab == 0
                                      ? const [
                                          BoxShadow(
                                            offset: Offset(0, 1),
                                            blurRadius: 2,
                                            spreadRadius: 0,
                                            color: Color(
                                              0x0D000000,
                                            ), // 0px 1px 2px 0px #0000000D
                                          ),
                                        ]
                                      : null,
                                ),
                                child: Center(
                                  child: TrText(
                                    'Tariff',
                                    style: GoogleFonts.inter(
                                      fontSize: 14.sp,
                                      fontWeight: FontWeight.w700,
                                      color: _selectedTab == 0
                                          ? Colors.white
                                          : const Color(0xFF142C50),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            child: InkWell(
                              onTap: () => setState(() => _selectedTab = 1),
                              borderRadius: BorderRadius.circular(24.r),
                              child: Container(
                                padding: EdgeInsets.symmetric(vertical: 10.h),
                                decoration: BoxDecoration(
                                  gradient: _selectedTab == 1
                                      ? const LinearGradient(
                                          begin: Alignment.centerLeft,
                                          end: Alignment.centerRight,
                                          colors: [
                                            Color(0xFF1E64C8),
                                            Color(0xFF174B97),
                                          ], // 92.97deg
                                        )
                                      : null,
                                  color: _selectedTab == 1
                                      ? null
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(24.r),
                                  boxShadow: _selectedTab == 1
                                      ? const [
                                          BoxShadow(
                                            offset: Offset(0, 1),
                                            blurRadius: 2,
                                            spreadRadius: 0,
                                            color: Color(
                                              0x0D000000,
                                            ), // 0px 1px 2px 0px #0000000D
                                          ),
                                        ]
                                      : null,
                                ),
                                child: Center(
                                  child: TrText(
                                    'Group Info',
                                    style: GoogleFonts.inter(
                                      fontSize: 14.sp,
                                      fontWeight: FontWeight.w700,
                                      color: _selectedTab == 1
                                          ? Colors.white
                                          : const Color(0xFF142C50),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 16.h),

                    // Content based on tab: Tariff or Group Info
                    if (_selectedTab == 0)
                      _buildTariffImageCard(tariffImageUrl)
                    else
                      _buildGroupInfoCard(),

                    SizedBox(height: 16.h),

                    // Note Card
                    _buildNoteCard(),

                    SizedBox(height: 20.h),
                  ],
                ),
              ),
            ),

            // Bottom Action Buttons: Call and Send Enquiry ->
            Container(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(
                  top: BorderSide(
                    color: Color(0xCCD0D3D7), // 1px solid #D0D3D7CC
                    width: 1,
                  ),
                ),
              ),
              child: Row(
                children: [
                  // Call button
                  SizedBox(
                    height: 40.h,
                    width: 110.w,
                    child: OutlinedButton.icon(
                      onPressed: _isResolvingCall ? null : _onCallPressed,
                      icon: _isResolvingCall
                          ? SizedBox(
                              width: 16.w,
                              height: 16.w,
                              child: const CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Color(0xFF15468D),
                              ),
                            )
                          : Image.asset(
                              'assets/joinchit/phone.png',
                              height: 20.h,
                              width: 20.w,
                            ),
                      label: TrText(
                        'Call',
                        style: GoogleFonts.inter(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF15468D),
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(
                          color: Color(0xFF15468D), // 1.3px solid #15468D
                          width: 1.3,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24.r),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  // Send Enquiry button
                  Expanded(
                    child: SizedBox(
                      height: 44.h,
                      child: ElevatedButton(
                        onPressed: () {
                          startEnquiryCoinFlow(
                            context,
                            chitId: '${chit['id'] ?? ''}',
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF15468D),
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
                              'Send Enquiry',
                              style: GoogleFonts.inter(
                                fontSize: 14.5.sp,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            SizedBox(width: 6.w),
                            Icon(
                              Icons.arrow_forward_rounded,
                              size: 16.sp,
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
    );
  }

  Widget _buildHeaderOverviewCard({
    required String companyName,
    required String location,
    required String amount,
    required String tickets,
  }) {
    final chit = widget.chitData ?? const <String, dynamic>{};
    final logoUrl = '${chit['ownerLogo'] ?? ''}';
    final schemeName = '${chit['schemeName'] ?? ''}'.trim();
    final chitType = '${chit['chitType'] ?? chit['category'] ?? 'Monthly'}';
    final duration = '${chit['duration'] ?? '-'}';
    final startDate = '${chit['startDate'] ?? '-'}';
    final dueAmount = '${chit['dueAmount'] ?? chit['endDate'] ?? '-'}';

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFFEEEEEE), width: 1),
        boxShadow: const [
          BoxShadow(
            offset: Offset(0, 2),
            blurRadius: 12,
            spreadRadius: 0,
            color: Color(0x0F000000), // 0px 2px 12px 0px #0000000F
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16.r),
        child: Stack(
          children: [
            // Top-left curved blue corner accent
            Positioned(
              top: 0,
              left: 0,
              child: Container(
                width: 48.w,
                height: 58.h,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFF1E64C8), Color(0xFF174A96)], // 172.34deg
                  ),
                  borderRadius: BorderRadius.only(
                    bottomRight: Radius.circular(28.r),
                  ),
                ),
              ),
            ),

            Padding(
              padding: EdgeInsets.all(12.r),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Upper Row: Logo + Info + (Popular pill & tickets)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Round container (Logo)
                      ChitOwnerLogo(logoUrl: logoUrl, size: 54),

                      SizedBox(width: 10.w),

                      // Company name + Location
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Image.asset(
                                  'assets/joinchit/building.png',
                                  width: 14.w,
                                  height: 14.w,
                                  fit: BoxFit.contain,
                                ),
                                SizedBox(width: 4.w),
                                Expanded(
                                  child: TrText(
                                    companyName,
                                    style: GoogleFonts.inter(
                                      fontSize: 11.sp,
                                      fontWeight: FontWeight.w700,
                                      color: const Color(0xFF102B50),
                                      height: 21.25 / 11,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                SizedBox(width: 4.w),
                                Image.asset(
                                  'assets/joinchit/verified.png',
                                  width: 14.w,
                                  height: 14.w,
                                  fit: BoxFit.contain,
                                ),
                              ],
                            ),
                            SizedBox(height: 2.h),
                            Row(
                              children: [
                                Icon(
                                  Icons.location_on,
                                  size: 13.sp,
                                  color: const Color(0xFF174B98),
                                ),
                                SizedBox(width: 3.w),
                                Expanded(
                                  child: TrText(
                                    location,
                                    style: GoogleFonts.inter(
                                      fontSize: 10.sp,
                                      fontWeight: FontWeight.w500,
                                      color: const Color(0xFF102B50),
                                      height: 13.5 / 10,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      SizedBox(width: 6.w),

                      // Right tags: Popular + Tickets left
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 8.w,
                              vertical: 3.h,
                            ),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF5186D1), Color(0xFF47BCBA)],
                              ),
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Image.asset(
                                  'assets/joinchit/premium.png',
                                  width: 12.w,
                                  height: 12.w,
                                  fit: BoxFit.contain,
                                ),
                                SizedBox(width: 4.w),
                                TrText(
                                  chitType,
                                  style: GoogleFonts.inter(
                                    fontSize: 10.sp,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 4.h),
                          TrText(
                            tickets,
                            style: GoogleFonts.inter(
                              fontSize: 10.sp,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFFF04438),
                              height: 15 / 10,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),

                  // Amount
                  Padding(
                    padding: EdgeInsets.only(left: 64.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (schemeName.isNotEmpty)
                          Padding(
                            padding: EdgeInsets.only(bottom: 2.h),
                            child: TrText(
                              schemeName,
                              style: GoogleFonts.inter(
                                fontSize: 12.sp,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF475569),
                              ),
                            ),
                          ),
                        TrText(
                          amount,
                          style: GoogleFonts.inter(
                            fontSize: 17.sp,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF102B50),
                            height: 21.25 / 17,
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 15.h),

                  // 3 Columns: Duration, Start Date, Due Amount
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildSubCol(label: 'Duration', value: duration),
                      Container(
                        height: 28.h,
                        width: 1.w,
                        color: const Color(0xFFE2E8F0),
                      ),
                      _buildSubCol(label: 'Start Date', value: startDate),
                      Container(
                        height: 28.h,
                        width: 1.w,
                        color: const Color(0xFFE2E8F0),
                      ),
                      _buildSubCol(label: 'Due Amount', value: dueAmount),
                    ],
                  ),
                  SizedBox(height: 8.h)
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubCol({required String label, required String value}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TrText(
          label,
          style: GoogleFonts.inter(
            fontSize: 11.sp,
            color: const Color(0xFF64748B),
          ),
        ),
        SizedBox(height: 2.h),
        TrText(
          value,
          style: GoogleFonts.inter(
            fontSize: 12.5.sp,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF102B50),
          ),
        ),
      ],
    );
  }

  Widget _buildTariffImageCard(String imageUrl) {
    final trimmed = imageUrl.trim();
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: const [
          BoxShadow(
            offset: Offset(0, 4),
            blurRadius: 20,
            spreadRadius: -2,
            color: Color(0x0D142C50),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TrText(
            'Tariff Chart',
            style: GoogleFonts.inter(
              fontSize: 15.sp,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF142C50),
            ),
          ),
          SizedBox(height: 12.h),
          if (trimmed.isEmpty)
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 28.h),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.image_not_supported_outlined,
                    size: 36.sp,
                    color: const Color(0xFF94A3B8),
                  ),
                  SizedBox(height: 8.h),
                  TrText(
                    'No tariff chart image uploaded for this scheme.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      fontSize: 13.sp,
                      color: const Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
            )
          else
            ClipRRect(
              borderRadius: BorderRadius.circular(12.r),
              child: Image.network(
                trimmed,
                width: double.infinity,
                fit: BoxFit.contain,
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return SizedBox(
                    height: 180.h,
                    child: const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF15468D),
                      ),
                    ),
                  );
                },
                errorBuilder: (_, __, ___) => Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(16.r),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: TrText(
                    'Unable to load tariff chart image.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      fontSize: 13.sp,
                      color: const Color(0xFF64748B),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // Group Info Tab
  Widget _buildGroupInfoCard() {
    final chit = widget.chitData ?? const <String, dynamic>{};
    String val(String key) {
      final raw = '${chit[key] ?? ''}'.trim();
      return raw.isNotEmpty ? raw : '-';
    }

    final rawAmount = '${chit['chitValue'] ?? chit['amount'] ?? '-'}';
    final cleanAmount = rawAmount.replaceAll(' Chit', '').trim();

    final infoItems = <Map<String, String>>[
      {'label': 'Company Name', 'value': val('companyName')},
      if ('${chit['schemeName'] ?? ''}'.trim().isNotEmpty)
        {'label': 'Scheme Name', 'value': val('schemeName')},
      {'label': 'Group Name / ID', 'value': val('groupId')},
      if ('${chit['branch'] ?? ''}'.trim().isNotEmpty)
        {'label': 'Branch', 'value': val('branch')},
      {'label': 'Chit Value', 'value': cleanAmount},
      if ('${chit['dueAmount'] ?? ''}'.trim().isNotEmpty)
        {'label': 'Due Amount', 'value': val('dueAmount')},
      if ('${chit['maxBid'] ?? ''}'.trim().isNotEmpty)
        {'label': 'Maximum Bid', 'value': val('maxBid')},
      {'label': 'Total Subscribers', 'value': val('totalMembers')},
      if ('${chit['vacancy'] ?? ''}'.trim().isNotEmpty)
        {'label': 'Vacancies', 'value': val('vacancy')},
      if ('${chit['duration'] ?? ''}'.trim().isNotEmpty)
        {'label': 'Duration', 'value': val('duration')},
      {'label': 'Chit Type', 'value': val('chitType')},
      {'label': 'Installment Type', 'value': val('frequency')},
      if ('${chit['startDate'] ?? ''}'.trim().isNotEmpty)
        {'label': 'Start Date', 'value': val('startDate')},
      if ('${chit['description'] ?? ''}'.trim().isNotEmpty)
        {'label': 'Description', 'value': val('description')},
      if ('${chit['termsAndConditions'] ?? ''}'.trim().isNotEmpty)
        {'label': 'Terms & Conditions', 'value': val('termsAndConditions')},
      if ('${chit['contactInfo'] ?? ''}'.trim().isNotEmpty)
        {'label': 'Contact Info', 'value': val('contactInfo')},
      if ('${chit['psoNo'] ?? ''}'.trim().isNotEmpty)
        {
          'label': 'PSO No / Date',
          'value': '${val('psoNo')} (${val('psoDate')})',
        },
      if ('${chit['agrNum'] ?? ''}'.trim().isNotEmpty)
        {
          'label': 'Agreement No / Date',
          'value': '${val('agrNum')} (${val('agrDate')})',
        },
    ];

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: const [
          BoxShadow(
            offset: Offset(0, 4),
            blurRadius: 20,
            spreadRadius: -2,
            color: Color(0x0D142C50), // 0px 4px 20px -2px #142C500D
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Image.asset(
                'assets/profile_images/subscription.png',
                width: 20.w,
                height: 20.w,
                fit: BoxFit.contain,
              ),
              SizedBox(width: 8.w),
              TrText(
                'Group Details',
                style: GoogleFonts.inter(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF142C50),
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          ...infoItems.asMap().entries.map((entry) {
            final idx = entry.key;
            final item = entry.value;
            final isHighlighted = idx % 2 == 0;

            return Container(
              margin: EdgeInsets.symmetric(vertical: 2.h),
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 10.h),
              decoration: BoxDecoration(
                color: isHighlighted
                    ? const Color(0xFFEFF6FC) // alternative background #EFF6FC
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TrText(
                    item['label']!,
                    style: GoogleFonts.inter(
                      fontSize: 12.5.sp,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF142C50),
                      height: 18.75 / 12.5,
                      letterSpacing: 0,
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Flexible(
                    child: TrText(
                      item['value']!,
                      textAlign: TextAlign.right,
                      style: GoogleFonts.inter(
                        fontSize: 12.5.sp,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF142C50),
                        height: 18.75 / 12.5,
                        letterSpacing: 0,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  // Note Card
  Widget _buildNoteCard() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: const Color(0xFFE9F3FC),
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(
          color: const Color(0xFFD5E6F7), // 1px solid #D5E6F7
          width: 1,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 22.w,
            height: 22.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: const Color(0xFF1953A5), // 1.67px solid #1953A5
                width: 1.67,
              ),
            ),
            alignment: Alignment.center,
            child: TrText(
              'i',
              style: GoogleFonts.inter(
                fontSize: 13.sp,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF1953A5),
              ),
            ),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TrText(
                  'Note',
                  style: GoogleFonts.inter(
                    fontSize: 13.5.sp,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF142C50),
                  ),
                ),
                SizedBox(height: 2.h),
                TrText(
                  'Send an enquiry to get complete details, availability, and joining information from the company.',
                  style: GoogleFonts.inter(
                    fontSize: 12.sp,
                    color: const Color(0xE5142C50), // text background #142C50E5
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
