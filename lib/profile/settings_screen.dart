import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:true_chit/widgets/smooth_page_route.dart';
import '../join_chit/joinchit_screens/notifications_screen.dart';
import '../services/app_translation_service.dart';
import '../widgets/language_picker_dialog.dart';
import '../widgets/tr_text.dart';
import 'logout_bottom_sheet.dart';

class SettingsScreen extends StatelessWidget {
  final bool isJoinChit;

  const SettingsScreen({super.key, this.isJoinChit = false});

  static const List<String> _preloadLabels = [
    'Settings',
    'Language',
    'Select Language',
    'Notifications',
    'Location',
    'Coimbatore',
    'Current location: Coimbatore',
    'Clear Cache',
    'Cache cleared successfully!',
    'App Version',
    'Delete Account',
    'Logout',
  ];

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppTranslationService.instance,
      builder: (context, _) {
        final translation = AppTranslationService.instance;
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
              'Settings',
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
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 12.h,
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16.r),
                        boxShadow: const [
                          BoxShadow(
                            offset: Offset(0, 1),
                            blurRadius: 3,
                            spreadRadius: 0,
                            color: Color(0x050F2648),
                          ),
                          BoxShadow(
                            offset: Offset(0, 3),
                            blurRadius: 12,
                            spreadRadius: -2,
                            color: Color(0x0A0F2648),
                          ),
                        ],
                      ),
                      padding: EdgeInsets.all(8.w),
                      child: Column(
                        children: [
                          _buildSettingItem(
                            assetPath: 'assets/profile_images/language.png',
                            title: 'Language',
                            trailingValue:
                                translation.currentLanguageDisplayName,
                            isHighlighted: false,
                            onTap: () => _showLanguageDialog(context),
                          ),
                          _buildSettingItem(
                            assetPath: 'assets/profile_images/notification.png',
                            title: 'Notifications',
                            isHighlighted: true,
                            onTap: () {
                              Navigator.push(
                                context,
                                SmoothPageRoute(
                                  builder: (context) =>
                                      const NotificationsScreen(),
                                ),
                              );
                            },
                          ),
                          _buildSettingItem(
                            assetPath: 'assets/profile_images/location.png',
                            title: 'Location',
                            trailingValue: translation.tr('Coimbatore'),
                            isHighlighted: false,
                            onTap: () async {
                              final msg = await translation.translateNow(
                                'Current location: Coimbatore',
                              );
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    msg,
                                    style: GoogleFonts.inter(fontSize: 13.sp),
                                  ),
                                  duration: const Duration(seconds: 1),
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                            },
                          ),
                          _buildSettingItem(
                            assetPath: 'assets/profile_images/delete.png',
                            title: 'Clear Cache',
                            isHighlighted: true,
                            onTap: () async {
                              final msg = await translation.translateNow(
                                'Cache cleared successfully!',
                              );
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    msg,
                                    style: GoogleFonts.inter(fontSize: 13.sp),
                                  ),
                                  backgroundColor: const Color(0xFF16A34A),
                                ),
                              );
                            },
                          ),
                          _buildSettingItem(
                            assetPath: 'assets/profile_images/about.png',
                            title: 'App Version',
                            isHighlighted: false,
                            onTap: () {},
                          ),
                          _buildSettingItem(
                            assetPath: 'assets/profile_images/delete.png',
                            title: 'Delete Account',
                            isHighlighted: true,
                            onTap: () {
                              showDeleteAccountBottomSheet(context);
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Bottom Red Outlined Logout Button
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 20.w,
                    vertical: 20.h,
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    height: 48.h,
                    child: OutlinedButton(
                      onPressed: () {
                        showLogoutBottomSheet(context);
                      },
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(
                          color: Color(0xFFD62E30),
                          width: 1.0,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24.r),
                        ),
                      ),
                      child: TrText(
                        'Logout',
                        style: GoogleFonts.inter(
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFFD62E30),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSettingItem({
    required String assetPath,
    required String title,
    String? trailingValue,
    bool isHighlighted = false,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: EdgeInsets.symmetric(vertical: 2.h),
      decoration: BoxDecoration(
        color: isHighlighted ? const Color(0xFFEFF6FC) : Colors.transparent,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12.r),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
          child: Row(
            children: [
              Image.asset(
                assetPath,
                width: 22.w,
                height: 22.w,
                fit: BoxFit.contain,
              ),
              SizedBox(width: 14.w),
              Expanded(
                child: TrText(
                  title,
                  style: GoogleFonts.inter(
                    fontSize: 14.5.sp,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF0F172A),
                  ),
                ),
              ),
              if (trailingValue != null) ...[
                TrText(
                  trailingValue,
                  style: GoogleFonts.inter(
                    fontSize: 13.5.sp,
                    color: const Color(0xFF64748B),
                    fontWeight: FontWeight.w400,
                  ),
                ),
                SizedBox(width: 6.w),
              ],
              Icon(
                Icons.chevron_right_rounded,
                size: 20.sp,
                color: const Color(0xFF0F2648),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showLanguageDialog(BuildContext context) {
    showAppLanguageDialog(context, preloadTexts: _preloadLabels);
  }
}
