import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:true_chit/services/login_api.dart';
import 'package:true_chit/widgets/tr_text.dart';

class CoinsWalletScreen extends StatefulWidget {
  const CoinsWalletScreen({super.key});

  @override
  State<CoinsWalletScreen> createState() => _CoinsWalletScreenState();
}

class _CoinsWalletScreenState extends State<CoinsWalletScreen> {
  String _selectedTab = 'Free Coins'; // 'Free Coins', 'Purchased Coins'
  bool _isLoading = true;
  int _freeCoins = 0;
  int _availableCoins = 0;
  String _freeCoinsExpiry = '';
  bool _isExpired = false;

  @override
  void initState() {
    super.initState();
    _loadMyCoins();
  }

  Future<void> _loadMyCoins() async {
    if (mounted) {
      setState(() => _isLoading = true);
    }

    final res = await LoginApi.fetchMyCoins();
    if (!mounted) return;

    final hasError = res['error'] == true || res['error'] == 'true';
    if (!hasError) {
      final freeCoins = int.tryParse('${res['free_coins'] ?? 0}') ?? 0;
      final availableCoins =
          int.tryParse('${res['available_coins'] ?? freeCoins}') ?? freeCoins;
      final rawExpiry = (res['free_coins_expiry'] ?? '').toString().trim();
      final expiry =
          rawExpiry.toLowerCase() == 'null' ? '' : rawExpiry;
      final isExpired =
          res['is_expired'] == true || res['is_expired'] == 'true';

      setState(() {
        _freeCoins = freeCoins;
        _availableCoins = availableCoins;
        _freeCoinsExpiry = expiry;
        _isExpired = isExpired;
        _isLoading = false;
      });
    } else {
      setState(() => _isLoading = false);
    }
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
          'My Coins',
          style: GoogleFonts.inter(
            fontSize: 18.sp,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF172B4D),
          ),
        ),
        centerTitle: false,
        actions: [
          Container(
            margin: EdgeInsets.symmetric(horizontal: 16.w),
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
            decoration: BoxDecoration(
              color: const Color(0xFF15468D),
              border: Border.all(color: const Color(0xFFE1D35C), width: 0.5),
              borderRadius: BorderRadius.circular(20.r),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(
                  'assets/subscription_images/double_coin.png',
                  width: 25.w,
                  height: 18.w,
                  fit: BoxFit.cover,
                ),
                SizedBox(width: 6.w),
                Text(
                  '$_availableCoins',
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
          child: Container(color: const Color(0xFFD0D3D7), height: 1),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            if (_isLoading)
              const LinearProgressIndicator(
                minHeight: 2,
                color: Color(0xFF079E9B),
                backgroundColor: Color(0xFFE2E8F0),
              ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: _loadMyCoins,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: ClampingScrollPhysics(),
                  ),
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 14.h,
                  ),
                  child: Column(
                    children: [
                      // 1. Top Balance Card (Available Coins & Free Coins)
                      _buildTopBalanceCard(),

                      SizedBox(height: 14.h),

                      // 2. Stat Cards Row (Purchased Coins & Free Coins)
                      _buildStatCardsRow(),

                      SizedBox(height: 18.h),

                      // 3. Tab Selector: Free Coins, Purchased Coins
                      _buildFilterTabs(),

                      SizedBox(height: 16.h),

                      // 4. Tab Content
                      if (_selectedTab == 'Free Coins')
                        _buildFreeCoinsSection()
                      else
                        _buildPurchasedCoinsZeroSection(),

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

  Widget _buildTopBalanceCard() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16.r),
        gradient: const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [Color(0xFF9FE382), Color(0xFF2DD4BF), Color(0xFFFACC15)],
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x38071F4D),
            offset: Offset(0, 10),
            blurRadius: 25,
          ),
        ],
      ),
      padding: const EdgeInsets.all(1),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15.r),
          gradient: const LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [Color(0xFF051F4C), Color(0xFF064263), Color(0xFF07587C)],
          ),
        ),
        child: Row(
          children: [
            // Available Coins column
            Expanded(
              child: Row(
                children: [
                  Container(
                    width: 44.w,
                    height: 44.w,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0x332DD4BF),
                        width: 1,
                      ),
                      gradient: const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xFF134479), Color(0xFF0A294E)],
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x0D000000),
                          offset: Offset(0, 2),
                          blurRadius: 4,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: Image.asset(
                      'assets/subscription_images/double_coin.png',
                      width: 35.w,
                      height: 22.w,
                      fit: BoxFit.cover,
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TrText(
                          'AVAILABLE COINS',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.inter(
                            fontSize: 10.5.sp,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xE5FDE68A),
                            letterSpacing: 0.4,
                          ),
                        ),
                        SizedBox(height: 2.h),
                        TrText(
                          '$_availableCoins ${_availableCoins == 1 ? 'Coin' : 'Coins'}',
                          style: GoogleFonts.inter(
                            fontSize: 17.sp,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Divider
            Container(
              height: 38.h,
              width: 1.5.w,
              color: const Color(0x4006B6D4),
            ),

            SizedBox(width: 12.w),

            // Free Coins column
            Expanded(
              child: Row(
                children: [
                  Container(
                    width: 44.w,
                    height: 44.w,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0x66008F8C),
                      border: Border.all(
                        color: const Color(0xCC12C4B5),
                        width: 1.5,
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x0D000000),
                          offset: Offset(0, 2),
                          blurRadius: 4,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: Image.asset(
                      'assets/subscription_images/star_coin.png',
                      width: 22.w,
                      height: 22.w,
                      fit: BoxFit.contain,
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TrText(
                          'FREE COINS',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.inter(
                            fontSize: 10.5.sp,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xE599F6E4),
                            letterSpacing: 0.4,
                          ),
                        ),
                        SizedBox(height: 2.h),
                        TrText(
                          '$_freeCoins ${_freeCoins == 1 ? 'Coin' : 'Coins'}',
                          style: GoogleFonts.inter(
                            fontSize: 17.sp,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ],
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

  Widget _buildStatCardsRow() {
    return Row(
      children: [
        Expanded(
          child: _buildStatItem(
            imageAsset: 'assets/subscription_images/purchase.png',
            icon: Icons.shopping_bag_outlined,
            iconBg: const Color(0xFFEBF3FF),
            iconColor: const Color(0xFF0284C7),
            title: 'Purchased Coins',
            value: '0',
            unit: 'Coins',
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: _buildStatItem(
            imageAsset: 'assets/subscription_images/star_coin.png',
            icon: Icons.card_giftcard_rounded,
            iconBg: const Color(0xFFE8F8F0),
            iconColor: const Color(0xFF16A34A),
            title: 'Free Coins',
            value: '$_freeCoins',
            unit: _freeCoins == 1 ? 'Coin' : 'Coins',
          ),
        ),
      ],
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    String? imageAsset,
    required Color iconBg,
    required Color iconColor,
    required String title,
    required String value,
    required String unit,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 14.h, horizontal: 10.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFFF1F5F9)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x06000000),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 38.w,
            height: 38.w,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(10.r),
            ),
            alignment: Alignment.center,
            child: imageAsset != null
                ? Image.asset(
                    imageAsset,
                    width: 20.sp,
                    height: 20.sp,
                    fit: BoxFit.contain,
                  )
                : Icon(icon, size: 20.sp, color: iconColor),
          ),
          SizedBox(height: 10.h),
          TrText(
            title,
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              fontSize: 12.5.sp,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF334155),
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            value,
            style: GoogleFonts.inter(
              fontSize: 22.sp,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF0B2454),
            ),
          ),
          SizedBox(height: 2.h),
          TrText(
            unit,
            style: GoogleFonts.inter(
              fontSize: 12.sp,
              color: const Color(0xFF64748B),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterTabs() {
    final tabs = ['Free Coins', 'Purchased Coins'];

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(4.r),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26.r),
        border: Border.all(color: const Color(0xFFE3EDF8)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D000000),
            offset: Offset(0, 1),
            blurRadius: 2,
            spreadRadius: 0,
          ),
        ],
      ),
      child: Row(
        children: tabs.map((tab) {
          final isSelected = _selectedTab == tab;
          return Expanded(
            child: InkWell(
              onTap: () => setState(() => _selectedTab = tab),
              borderRadius: BorderRadius.circular(22.r),
              child: Container(
                padding: EdgeInsets.symmetric(vertical: 9.h),
                decoration: BoxDecoration(
                  color: isSelected
                      ? const Color(0xFF15468D)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(22.r),
                ),
                child: Center(
                  child: TrText(
                    tab,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.inter(
                      fontSize: 13.sp,
                      fontWeight: isSelected
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: isSelected
                          ? Colors.white
                          : const Color(0xFF193b68),
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildFreeCoinsSection() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFFEDF3FA)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D0B2454),
            offset: Offset(0, 4),
            blurRadius: 18,
            spreadRadius: 0,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44.w,
                height: 44.w,
                decoration: BoxDecoration(
                  color: const Color(0xFFE3F9ED),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                padding: EdgeInsets.all(10.r),
                child: Image.asset(
                  'assets/subscription_images/star_coin.png',
                  fit: BoxFit.contain,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: TrText(
                            'Free Coins',
                            style: GoogleFonts.inter(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF0B2454),
                            ),
                          ),
                        ),
                        SizedBox(width: 6.w),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 8.w,
                            vertical: 2.h,
                          ),
                          decoration: BoxDecoration(
                            color: _isExpired
                                ? const Color(0xFFFEE2E2)
                                : const Color(0xFFDCFCE7),
                            borderRadius: BorderRadius.circular(10.r),
                          ),
                          child: TrText(
                            _isExpired ? 'Expired' : 'Active',
                            style: GoogleFonts.inter(
                              fontSize: 11.sp,
                              fontWeight: FontWeight.w600,
                              color: _isExpired
                                  ? const Color(0xFFDC2626)
                                  : const Color(0xFF16A34A),
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 3.h),
                    TrText(
                      'Available Coins: $_availableCoins',
                      style: GoogleFonts.inter(
                        fontSize: 12.sp,
                        color: const Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ),
              TrText(
                '+$_freeCoins',
                style: GoogleFonts.inter(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF00A86B),
                ),
              ),
            ],
          ),
          if (_freeCoinsExpiry.isNotEmpty) ...[
            SizedBox(height: 14.h),
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(10.r),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.event_available_rounded,
                    size: 15.sp,
                    color: const Color(0xFF64748B),
                  ),
                  SizedBox(width: 6.w),
                  Expanded(
                    child: TrText(
                      'Expiry Date: $_freeCoinsExpiry',
                      style: GoogleFonts.inter(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF475569),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPurchasedCoinsZeroSection() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(vertical: 28.h, horizontal: 16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFFEDF3FA)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D0B2454),
            offset: Offset(0, 4),
            blurRadius: 18,
            spreadRadius: 0,
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            '0',
            style: GoogleFonts.inter(
              fontSize: 28.sp,
              fontWeight: FontWeight.w800,
              color: const Color(0xFF0B2454),
            ),
          ),
          SizedBox(height: 6.h),
          TrText(
            'Purchased Coins',
            style: GoogleFonts.inter(
              fontSize: 14.sp,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF64748B),
            ),
          ),
        ],
      ),
    );
  }
}
