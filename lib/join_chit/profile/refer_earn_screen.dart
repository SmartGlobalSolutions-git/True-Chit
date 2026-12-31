import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:share_plus/share_plus.dart';
import 'package:true_chit/services/app_session_service.dart';
import 'package:true_chit/services/app_translation_service.dart';
import 'package:true_chit/services/common_form_api.dart';
import 'package:true_chit/services/login_api.dart';
import 'package:true_chit/widgets/tr_text.dart';

class ReferEarnScreen extends StatefulWidget {
  const ReferEarnScreen({super.key});

  @override
  State<ReferEarnScreen> createState() => _ReferEarnScreenState();
}

class _ReferEarnScreenState extends State<ReferEarnScreen> {
  static const int _rewardTarget = 1000;
  static final RegExp _referralCodePattern = RegExp(r'^[A-Z]{4}[0-9]{2}$');

  bool _isHowToEarnExpanded = false;
  bool _isLoadingCode = true;
  bool _isLoadingReferrals = true;
  String _referralCode = '';
  int _totalRefers = 0;
  int _totalEarned = 0;
  List<Map<String, dynamic>> _referrals = const [];

  @override
  void initState() {
    super.initState();
    _loadAllReferralData();
  }

  Future<void> _loadAllReferralData() async {
    await Future.wait([
      _loadReferralCode(),
      _loadReferrals(),
    ]);
  }

  Future<void> _loadReferralCode() async {
    var code = await AppSessionService.getReferCode();
    if (code.isNotEmpty && mounted) {
      setState(() {
        _referralCode = code;
        _isLoadingCode = false;
      });
    }

    final res = await CommonFormApi.selectCurrentUser();
    final record = res['record'];
    if (record is Map<String, dynamic>) {
      final remoteCode = (record['refer_code'] ?? '').toString().trim();
      if (remoteCode.isNotEmpty && remoteCode.toLowerCase() != 'null') {
        code = remoteCode;
        await AppSessionService.setReferCode(code);
      }
    }

    if (!mounted) return;
    setState(() {
      _referralCode = code;
      _isLoadingCode = false;
    });
  }

  Future<void> _showEditReferralCodeDialog() async {
    final controller = TextEditingController(text: _referralCode.toUpperCase());
    String? errorText;
    bool isSaving = false;

    try {
      final updatedCode = await showDialog<String>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) {
          return StatefulBuilder(
            builder: (context, setDialogState) {
              Future<void> submit() async {
                if (isSaving) return;
                final newCode = controller.text.trim().toUpperCase();
                if (newCode.isEmpty) {
                  setDialogState(() {
                    errorText = 'Please enter a referral code.';
                  });
                  return;
                }
                if (!_referralCodePattern.hasMatch(newCode)) {
                  setDialogState(() {
                    errorText =
                        'Referral code must be 4 letters followed by 2 numbers (e.g. ABCD12)';
                  });
                  return;
                }
                if (newCode == _referralCode.trim().toUpperCase()) {
                  setDialogState(() {
                    errorText = 'Please enter a different referral code.';
                  });
                  return;
                }

                setDialogState(() {
                  isSaving = true;
                  errorText = null;
                });

                final res = await LoginApi.updateReferralCode(
                  referralCode: newCode,
                );
                if (!dialogContext.mounted) return;

                final hasError = res['error'] == true ||
                    res['error'] == 'true' ||
                    res['status'] == false ||
                    res['status'] == 'false';
                if (hasError) {
                  final msg = (res['message'] ??
                          res['error_msg'] ??
                          'Unable to update referral code. Please try again.')
                      .toString()
                      .trim();
                  setDialogState(() {
                    isSaving = false;
                    errorText = msg.isNotEmpty
                        ? msg
                        : 'Unable to update referral code. Please try again.';
                  });
                  return;
                }

                final resolvedCode =
                    (res['refer_code'] ?? newCode).toString().trim();
                final successMsg =
                    (res['message'] ?? 'Referral code updated successfully')
                        .toString()
                        .trim();
                Navigator.pop(dialogContext, '$resolvedCode||$successMsg');
              }

              return Dialog(
                backgroundColor: Colors.white,
                surfaceTintColor: Colors.transparent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18.r),
                ),
                insetPadding: EdgeInsets.symmetric(horizontal: 24.w),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(20.w, 22.h, 20.w, 18.h),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TrText(
                        'Update Referral Code',
                        style: GoogleFonts.inter(
                          fontSize: 17.sp,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF172B4D),
                        ),
                      ),
                      SizedBox(height: 6.h),
                      TrText(
                        'Enter 4 letters followed by 2 numbers (e.g. ABCD12).',
                        style: GoogleFonts.inter(
                          fontSize: 12.5.sp,
                          color: const Color(0xFF64748B),
                          height: 1.35,
                        ),
                      ),
                      SizedBox(height: 14.h),
                      TextField(
                        controller: controller,
                        enabled: !isSaving,
                        autofocus: true,
                        maxLength: 6,
                        textCapitalization: TextCapitalization.characters,
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(
                            RegExp(r'[A-Za-z0-9]'),
                          ),
                          LengthLimitingTextInputFormatter(6),
                          _UpperCaseTextFormatter(),
                        ],
                        onChanged: (_) {
                          if (errorText != null) {
                            setDialogState(() => errorText = null);
                          }
                        },
                        onSubmitted: (_) => submit(),
                        style: GoogleFonts.inter(
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF0F172A),
                          letterSpacing: 1.5,
                        ),
                        decoration: InputDecoration(
                          counterText: '',
                          hintText: context.tr('e.g. ABCD12'),
                          hintStyle: GoogleFonts.inter(
                            fontSize: 13.5.sp,
                            fontWeight: FontWeight.w400,
                            color: const Color(0xFF94A3B8),
                            letterSpacing: 0,
                          ),
                          filled: true,
                          fillColor: const Color(0xFFF8FAFC),
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 14.w,
                            vertical: 12.h,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12.r),
                            borderSide: const BorderSide(
                              color: Color(0xFFD5E4F7),
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12.r),
                            borderSide: const BorderSide(
                              color: Color(0xFFD5E4F7),
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12.r),
                            borderSide: const BorderSide(
                              color: Color(0xFF15468D),
                              width: 1.4,
                            ),
                          ),
                        ),
                      ),
                      if (errorText != null) ...[
                        SizedBox(height: 8.h),
                        TrText(
                          errorText!,
                          style: GoogleFonts.inter(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFFDC2626),
                          ),
                        ),
                      ],
                      SizedBox(height: 18.h),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton(
                            onPressed: isSaving
                                ? null
                                : () => Navigator.pop(dialogContext),
                            child: TrText(
                              'Cancel',
                              style: GoogleFonts.inter(
                                fontSize: 13.5.sp,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF64748B),
                              ),
                            ),
                          ),
                          SizedBox(width: 8.w),
                          ElevatedButton(
                            onPressed: isSaving ? null : submit,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF15468D),
                              foregroundColor: Colors.white,
                              elevation: 0,
                              padding: EdgeInsets.symmetric(
                                horizontal: 18.w,
                                vertical: 10.h,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20.r),
                              ),
                            ),
                            child: isSaving
                                ? SizedBox(
                                    width: 16.w,
                                    height: 16.w,
                                    child: const CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2,
                                    ),
                                  )
                                : TrText(
                                    'Update',
                                    style: GoogleFonts.inter(
                                      fontSize: 13.5.sp,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      );

      if (updatedCode == null || !mounted) return;
      final parts = updatedCode.split('||');
      final newCode = parts.first.trim();
      final message = parts.length > 1 && parts[1].trim().isNotEmpty
          ? parts[1].trim()
          : 'Referral code updated successfully';

      if (newCode.isNotEmpty) {
        setState(() {
          _referralCode = newCode;
        });
      }

      final translatedMsg =
          await AppTranslationService.instance.translateNow(message);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            translatedMsg,
            style: GoogleFonts.inter(fontSize: 13.sp),
          ),
          backgroundColor: const Color(0xFF16A34A),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      controller.dispose();
    }
  }

  Future<void> _loadReferrals() async {
    if (mounted) {
      setState(() => _isLoadingReferrals = true);
    }

    final res = await LoginApi.fetchReferrals();
    if (!mounted) return;

    final hasError = res['error'] == true || res['error'] == 'true';
    if (!hasError) {
      final rawList = res['data'];
      final parsedList = <Map<String, dynamic>>[];
      if (rawList is List) {
        for (final item in rawList) {
          if (item is Map) {
            parsedList.add(Map<String, dynamic>.from(item));
          }
        }
      }

      final userNamesById = await CommonFormApi.fetchUserNamesByIds(
        parsedList.map((item) => '${item['referred_user_id'] ?? ''}'),
      );
      if (!mounted) return;

      for (final item in parsedList) {
        final userId = '${item['referred_user_id'] ?? ''}'.trim();
        final resolvedName = userNamesById[userId] ?? '';
        if (resolvedName.isNotEmpty) {
          item['resolved_profile_name'] = resolvedName;
        }
      }

      final parsedRefers =
          int.tryParse('${res['total_refers'] ?? ''}') ?? parsedList.length;
      final parsedEarned = int.tryParse('${res['total_earned'] ?? ''}') ?? 0;

      setState(() {
        _referrals = parsedList;
        _totalRefers = parsedRefers;
        _totalEarned = parsedEarned;
        _isLoadingReferrals = false;
      });
    } else {
      setState(() {
        _isLoadingReferrals = false;
      });
    }
  }

  Future<void> _onWithdrawTap() async {
    if (_totalEarned < _rewardTarget) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
        ),
        title: TrText(
          'Withdraw Coins',
          style: GoogleFonts.inter(
            fontSize: 17.sp,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF172B4D),
          ),
        ),
        content: TrText(
          'Do you want to withdraw $_totalEarned coins?',
          style: GoogleFonts.inter(
            fontSize: 14.sp,
            color: const Color(0xFF475569),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: TrText(
              'Cancel',
              style: GoogleFonts.inter(color: const Color(0xFF64748B)),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0D7D5E),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20.r),
              ),
            ),
            child: TrText(
              'Withdraw',
              style: GoogleFonts.inter(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;
    final msg = await AppTranslationService.instance.translateNow(
      'Withdrawal request submitted for $_totalEarned coins.',
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: GoogleFonts.inter(fontSize: 13.sp)),
        backgroundColor: const Color(0xFF16A34A),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _shareReferralCode(BuildContext buttonContext) async {
    if (_referralCode.isEmpty) {
      final msg = await AppTranslationService.instance.translateNow(
        'Referral code is not available yet.',
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(msg, style: GoogleFonts.inter(fontSize: 13.sp)),
          backgroundColor: const Color(0xFFDC2626),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final box = buttonContext.findRenderObject() as RenderBox?;
    final origin =
        box != null ? (box.localToGlobal(Offset.zero) & box.size) : null;
    final prefix = await AppTranslationService.instance.translateNow(
      'Join TrueChit and earn rewards! Use my referral code:',
    );
    final shareText = '$prefix $_referralCode';

    try {
      final result = await SharePlus.instance.share(
        ShareParams(
          text: shareText,
          subject: 'TrueChit Refer & Earn',
          title: 'Share Referral Code',
          sharePositionOrigin: origin,
        ),
      );
      if (result.status == ShareResultStatus.unavailable) {
        await _copyShareFallback(shareText);
      }
    } catch (_) {
      await _copyShareFallback(shareText);
    }
  }

  Future<void> _copyShareFallback(String shareText) async {
    await Clipboard.setData(ClipboardData(text: shareText));
    if (!mounted) return;
    final copiedMsg = await AppTranslationService.instance.translateNow(
      'Referral link copied to share!',
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          copiedMsg,
          style: GoogleFonts.inter(fontSize: 13.sp),
        ),
        backgroundColor: const Color(0xFF15468D),
        behavior: SnackBarBehavior.floating,
      ),
    );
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
          'Refer & Earn',
          style: GoogleFonts.inter(
            fontSize: 18.sp,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF172B4D),
          ),
        ),
        centerTitle: false,
        actions: [
          Container(
            margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
            decoration: BoxDecoration(
              color: const Color(0xFF15468D),
              border: Border.all(color: const Color(0xFFE1D35C), width: 0.8),
              borderRadius: BorderRadius.circular(20.r),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(
                  'assets/subscription_images/double_coin.png',
                  width: 18.w,
                  height: 18.w,
                  fit: BoxFit.contain,
                ),
                SizedBox(width: 6.w),
                Text(
                  '$_totalEarned',
                  style: GoogleFonts.inter(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            color: const Color(0xFFD0D3D7),
            height: 1,
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            if (_isLoadingReferrals)
              const LinearProgressIndicator(
                minHeight: 2,
                color: Color(0xFF079E9B),
                backgroundColor: Color(0xFFE2E8F0),
              ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: _loadAllReferralData,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: ClampingScrollPhysics(),
                  ),
                  padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
                  child: Column(
                    children: [
                      // 1. Top Banner Card (Total Earned Coins & Target Progress)
                      _buildTopBannerCard(),

                      SizedBox(height: 14.h),

                      // 2. Note Box
                      _buildNoteCard(),

                      SizedBox(height: 14.h),

                      // 3. Referral Code Card
                      _buildReferralCodeCard(),

                      SizedBox(height: 16.h),

                      // 4. Share and Earn Button
                      SizedBox(
                        width: double.infinity,
                        height: 48.h,
                        child: Builder(
                          builder: (buttonContext) => ElevatedButton.icon(
                            onPressed: () => _shareReferralCode(buttonContext),
                            icon: Icon(
                              Icons.share_outlined,
                              size: 18.sp,
                              color: Colors.white,
                            ),
                            label: TrText(
                              'Share and Earn',
                              style: GoogleFonts.inter(
                                fontSize: 15.sp,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF15468D),
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(24.r),
                              ),
                            ),
                          ),
                        ),
                      ),

                      if (_totalEarned >= _rewardTarget) ...[
                        SizedBox(height: 12.h),
                        SizedBox(
                          width: double.infinity,
                          height: 48.h,
                          child: ElevatedButton.icon(
                            onPressed: _onWithdrawTap,
                            icon: Icon(
                              Icons.account_balance_wallet_outlined,
                              size: 18.sp,
                              color: Colors.white,
                            ),
                            label: TrText(
                              'Withdraw',
                              style: GoogleFonts.inter(
                                fontSize: 15.sp,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF0D7D5E),
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(24.r),
                              ),
                            ),
                          ),
                        ),
                      ],

                      SizedBox(height: 16.h),

                      // 5. Total Referred Card
                      _buildTotalReferredCard(),

                      SizedBox(height: 14.h),

                      // 6. How to earn Accordion
                      _buildHowToEarnAccordion(),

                      SizedBox(height: 20.h),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBannerCard() {
    final remaining = (_rewardTarget - _totalEarned).clamp(0, _rewardTarget);
    final progress = (_totalEarned / _rewardTarget).clamp(0.0, 1.0);

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16.r),
        gradient: const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            Color(0xFF9FE382),
            Color(0xFF2DD4BF),
            Color(0xFFFACC15),
          ],
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D000000),
            offset: Offset(0, 0.92),
            blurRadius: 1.83,
          ),
        ],
      ),
      padding: const EdgeInsets.all(0.92),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15.r),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF06265B),
              Color(0xFF053F66),
              Color(0xFF016874),
            ],
          ),
        ),
        child: Row(
          children: [
            // Left: Total Earned Coins
            Expanded(
              flex: 4,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TrText(
                    'Total Earned Coins',
                    style: GoogleFonts.inter(
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Row(
                    children: [
                      Image.asset(
                        'assets/subscription_images/star_coin.png',
                        width: 34.w,
                        height: 34.w,
                        fit: BoxFit.contain,
                      ),
                      SizedBox(width: 8.w),
                      Text(
                        '$_totalEarned',
                        style: GoogleFonts.inter(
                          fontSize: 24.sp,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Vertical divider line: border-left: 0.92px solid #FFFFFF33
            Container(
              height: 48.h,
              width: 0.92.w,
              color: const Color(0x33FFFFFF),
            ),

            SizedBox(width: 12.w),

            // Right: Target Progress
            Expanded(
              flex: 5,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TrText(
                    remaining > 0
                        ? '$remaining more coins to unlock\nyour reward'
                        : 'Reward unlocked! Ready to withdraw',
                    style: GoogleFonts.inter(
                      fontSize: 10.5.sp,
                      fontWeight: FontWeight.w500,
                      color: Colors.white,
                      height: 1.25,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  // Horizontal bar: unfilled #FFFFFF4D, filled #22D3EE
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6.r),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 5.h,
                      backgroundColor: const Color(0x4DFFFFFF),
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        Color(0xFF22D3EE),
                      ),
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Image.asset(
                        'assets/subscription_images/star_coin.png',
                        width: 14.w,
                        height: 14.w,
                        fit: BoxFit.contain,
                      ),
                      SizedBox(width: 4.w),
                      RichText(
                        text: TextSpan(
                          text: '$_totalEarned ',
                          style: GoogleFonts.inter(
                            fontSize: 10.5.sp,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFFFACC15),
                          ),
                          children: [
                            TextSpan(
                              text: '/ $_rewardTarget',
                              style: GoogleFonts.inter(
                                fontSize: 10.5.sp,
                                fontWeight: FontWeight.w500,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoteCard() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: const Color(0xCCE8F1FC),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: const Color(0xFFD5E4F7),
          width: 0.92,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0814325A),
            offset: Offset(0, 1.83),
            blurRadius: 5.5,
          ),
        ],
      ),
      child: RichText(
        text: TextSpan(
          text: '${context.tr('Please Note:')} ',
          style: GoogleFonts.inter(
            fontSize: context.scaledFontSize(11.5.sp),
            fontWeight: FontWeight.w700,
            color: const Color(0xFF14325C),
          ),
          children: [
            TextSpan(
              text: context.tr(
                'Coins expire if not withdrawn within 30 days. Minimum withdrawal is 1000 coins.',
              ),
              style: GoogleFonts.inter(
                fontSize: context.scaledFontSize(11.5.sp),
                fontWeight: FontWeight.w400,
                color: const Color(0xFF23456F),
                height: 1.35,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReferralCodeCard() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: const Color(0xFFE2ECF8),
          width: 0.92,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A123264),
            offset: Offset(0, 2.75),
            blurRadius: 10.99,
          ),
        ],
      ),
      child: Row(
        children: [
          // Infinity image container
          Container(
            width: 44.w,
            height: 44.w,
            decoration: BoxDecoration(
              color: const Color(0xFFE0F8EE),
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(
                color: const Color(0xFFCEF1E2),
                width: 0.92,
              ),
            ),
            alignment: Alignment.center,
            child: Image.asset(
              'assets/subscription_images/infinity.png',
              width: 24.w,
              height: 24.w,
              fit: BoxFit.contain,
            ),
          ),

          SizedBox(width: 12.w),

          // Code
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TrText(
                  'Your Referral Code',
                  style: GoogleFonts.inter(
                    fontSize: 11.5.sp,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF14325C),
                  ),
                ),
                SizedBox(height: 5.h),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 6.h),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0F4FA),
                    borderRadius: BorderRadius.circular(8.r),
                    border: Border.all(
                      color: const Color(0xFFE4ECF7),
                      width: 0.92,
                    ),
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      _referralCode.isNotEmpty
                          ? _referralCode.split('').join(' ')
                          : (_isLoadingCode ? '...' : '--'),
                      style: GoogleFonts.inter(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF0F172A),
                        letterSpacing: 2,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          SizedBox(width: 8.w),

          // Edit Button
          InkWell(
            onTap: _isLoadingCode ? null : _showEditReferralCodeDialog,
            borderRadius: BorderRadius.circular(10.r),
            child: Container(
              padding: EdgeInsets.all(10.r),
              decoration: BoxDecoration(
                color: const Color(0xFFE8F1FC),
                borderRadius: BorderRadius.circular(10.r),
                border: Border.all(
                  color: const Color(0xFFD5E5FA),
                  width: 0.92,
                ),
              ),
              child: Icon(
                Icons.edit_outlined,
                size: 18.w,
                color: const Color(0xFF15468D),
              ),
            ),
          ),

          SizedBox(width: 8.w),

          // Copy Button
          InkWell(
            onTap: _referralCode.isEmpty
                ? null
                : () {
                    Clipboard.setData(ClipboardData(text: _referralCode));
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: TrText(
                          'Referral code copied!',
                          style: GoogleFonts.inter(fontSize: 13.sp),
                        ),
                        duration: const Duration(seconds: 1),
                        backgroundColor: const Color(0xFF15468D),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
            borderRadius: BorderRadius.circular(10.r),
            child: Container(
              padding: EdgeInsets.all(10.r),
              decoration: BoxDecoration(
                color: const Color(0xFFE8F1FC),
                borderRadius: BorderRadius.circular(10.r),
                border: Border.all(
                  color: const Color(0xFFD5E5FA),
                  width: 0.92,
                ),
              ),
              child: Image.asset(
                'assets/subscription_images/copy_link.png',
                width: 18.w,
                height: 18.w,
                fit: BoxFit.contain,
              ),
            ),
          ),
        ],
      ),
    );
  }

  bool _isPhoneNumberLike(String value) {
    final digitsOnly = value.replaceAll(RegExp(r'[\s+\-()]'), '');
    return digitsOnly.isNotEmpty && RegExp(r'^\d+$').hasMatch(digitsOnly);
  }

  String _formatDateOnly(String rawDateTime) {
    final trimmed = rawDateTime.trim();
    if (trimmed.isEmpty || trimmed.toLowerCase() == 'null') return '';
    return trimmed.split(RegExp(r'[\sT]+')).first;
  }

  String _firstLetter(String value, {String fallback = 'U'}) {
    final cleaned = value.trim();
    if (cleaned.isEmpty) return fallback;
    return cleaned[0].toUpperCase();
  }

  Widget _buildTotalReferredCard() {
    const avatarPalettes = [
      (
        bg: Color(0xFFDCEBFC),
        border: Color(0xFFBFDBFE),
        text: Color(0xFF1E54B7),
      ),
      (
        bg: Color(0xFFF4EEFA),
        border: Color(0xFFEEE0FE),
        text: Color(0xFF6B1EB7),
      ),
      (
        bg: Color(0xFFD7F7EB),
        border: Color(0xFFB3EBD5),
        text: Color(0xFF0D7D5E),
      ),
    ];

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: const Color(0xFFE2ECF8),
          width: 0.92,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A123264),
            offset: Offset(0, 2.75),
            blurRadius: 10.99,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Flexible(
                      child: TrText(
                        'Total referred',
                        style: GoogleFonts.inter(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF0F172A),
                        ),
                      ),
                    ),
                    SizedBox(width: 5.w),
                    Icon(
                      Icons.info_outline_rounded,
                      size: 15.sp,
                      color: const Color(0xFF94A3B8),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 8.w),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TrText(
                    '$_totalRefers ${_totalRefers == 1 ? 'friend' : 'friends'}',
                    style: GoogleFonts.inter(
                      fontSize: 12.5.sp,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF0F172A),
                    ),
                  ),
                  SizedBox(width: 4.w),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 18.sp,
                    color: const Color(0xFF64748B),
                  ),
                ],
              ),
            ],
          ),

          SizedBox(height: 14.h),

          if (_referrals.isEmpty)
            TrText(
              _isLoadingReferrals
                  ? 'Loading referrals...'
                  : 'No referrals yet. Share your code to earn coins!',
              style: GoogleFonts.inter(
                fontSize: 12.5.sp,
                color: const Color(0xFF64748B),
              ),
            )
          else ...[
            ...List.generate(_referrals.length, (index) {
              final item = _referrals[index];
              final palette = avatarPalettes[index % avatarPalettes.length];
              final resolvedProfileName =
                  (item['resolved_profile_name'] ?? '').toString().trim();
              final rawReferredName =
                  (item['referred_name'] ?? '').toString().trim();
              final code = (item['referred_code'] ?? '').toString().trim();
              final bonus = int.tryParse('${item['referral_bonus'] ?? 0}') ?? 0;
              final dateOnly = _formatDateOnly('${item['dtime'] ?? ''}');

              final profileName = resolvedProfileName.isNotEmpty &&
                      !_isPhoneNumberLike(resolvedProfileName)
                  ? resolvedProfileName
                  : (rawReferredName.isNotEmpty &&
                          !_isPhoneNumberLike(rawReferredName)
                      ? rawReferredName
                      : '');
              final hasProfileName = profileName.isNotEmpty;
              final displayName = hasProfileName
                  ? profileName
                  : (rawReferredName.isNotEmpty
                      ? rawReferredName
                      : 'User #${item['referred_user_id'] ?? item['id'] ?? ''}');
              final avatarLetter = hasProfileName
                  ? _firstLetter(profileName)
                  : _firstLetter(
                      code,
                      fallback: _firstLetter(displayName),
                    );

              return Container(
                margin: EdgeInsets.only(
                  bottom: index == _referrals.length - 1 ? 0 : 10.h,
                ),
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(color: const Color(0xFFE2ECF8)),
                ),
                child: Row(
                  children: [
                    _buildAvatarBadge(
                      avatarLetter,
                      palette.bg,
                      palette.border,
                      palette.text,
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            displayName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.inter(
                              fontSize: 13.5.sp,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF0F172A),
                            ),
                          ),
                          if (code.isNotEmpty || dateOnly.isNotEmpty) ...[
                            SizedBox(height: 2.h),
                            Text(
                              [
                                if (code.isNotEmpty) code,
                                if (dateOnly.isNotEmpty) dateOnly,
                              ].join(' • '),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.inter(
                                fontSize: 11.sp,
                                color: const Color(0xFF64748B),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 8.w,
                        vertical: 4.h,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFD7F7EB),
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Image.asset(
                            'assets/subscription_images/star_coin.png',
                            width: 13.w,
                            height: 13.w,
                            fit: BoxFit.contain,
                          ),
                          SizedBox(width: 4.w),
                          Text(
                            '+$bonus',
                            style: GoogleFonts.inter(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF0D7D5E),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ],
      ),
    );
  }

  Widget _buildAvatarBadge(String initials, Color bg, Color borderColor, Color textColor) {
    return Container(
      width: 42.w,
      height: 42.w,
      decoration: BoxDecoration(
        color: bg,
        shape: BoxShape.circle,
        border: Border.all(color: borderColor, width: 0.92),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D000000),
            offset: Offset(0, 0.92),
            blurRadius: 1.83,
          ),
        ],
      ),
      alignment: Alignment.center,
      child: Text(
        initials,
        style: GoogleFonts.inter(
          fontSize: 14.sp,
          fontWeight: FontWeight.w800,
          color: textColor,
        ),
      ),
    );
  }

  Widget _buildHowToEarnAccordion() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: const Color(0xFFE2ECF8),
          width: 0.92,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A123264),
            offset: Offset(0, 2.75),
            blurRadius: 10.99,
          ),
        ],
      ),
      child: Column(
        children: [
          InkWell(
            onTap: () {
              setState(() {
                _isHowToEarnExpanded = !_isHowToEarnExpanded;
              });
            },
            borderRadius: BorderRadius.circular(16.r),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TrText(
                    'How to earn:',
                    style: GoogleFonts.inter(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF082352),
                    ),
                  ),
                  Icon(
                    _isHowToEarnExpanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    size: 22.sp,
                    color: const Color(0xFF082352),
                  ),
                ],
              ),
            ),
          ),
          if (_isHowToEarnExpanded)
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 16.h),
              child: Column(
                children: [
                  _buildStepRow(
                    1,
                    'Share your referral code',
                    'Share your unique referral code with friends and family.',
                  ),
                  SizedBox(height: 14.h),
                  _buildStepRow(
                    2,
                    'Friend signs up',
                    'Your friend downloads the app and enters your referral code during sign up.',
                  ),
                  SizedBox(height: 14.h),
                  _buildStepRow(
                    3,
                    'Earn rewards',
                    'Both you and your friend earn coin rewards once they complete registration.',
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildStepRow(int number, String title, String description) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 26.w,
          height: 26.w,
          decoration: const BoxDecoration(
            color: Color(0xFFD7F7EB),
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: TrText(
            '$number',
            style: GoogleFonts.inter(
              fontSize: 12.5.sp,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF0D7D5E),
            ),
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TrText(
                title,
                style: GoogleFonts.inter(
                  fontSize: 13.5.sp,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF082352),
                ),
              ),
              SizedBox(height: 3.h),
              TrText(
                description,
                style: GoogleFonts.inter(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w400,
                  color: const Color(0xFF475C7E),
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _UpperCaseTextFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    return newValue.copyWith(text: newValue.text.toUpperCase());
  }
}
