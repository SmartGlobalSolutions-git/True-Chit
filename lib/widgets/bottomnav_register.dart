import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../company_registration/enquiry/enquiry_list_screen.dart';
import '../company_registration/my_listing/my_listing_screen.dart';
import '../company_registration/register_steps/dashboard.dart';
import '../profile/profile_screen.dart';
import 'smooth_page_route.dart';
import 'tr_text.dart';

class BottomNavRegister extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const BottomNavRegister({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  /// Centralized smooth navigation handler for Company Registration bottom navigation
  static void handleNavTap(BuildContext context, int targetIndex, int currentIndex) {
    if (targetIndex == currentIndex) return;

    if (targetIndex == 0) {
      bool poppedToHome = false;
      Navigator.popUntil(context, (route) {
        if (route.settings.name == '/company_dashboard') {
          poppedToHome = true;
          return true;
        }
        return false;
      });

      if (!poppedToHome) {
        Navigator.pushAndRemoveUntil(
          context,
          SmoothFadePageRoute(
            settings: const RouteSettings(name: '/company_dashboard'),
            builder: (context) => const CompanyDashboardScreen(),
          ),
          (route) => route.isFirst,
        );
      }
    } else if (targetIndex == 1) {
      final route = SmoothFadePageRoute(
        settings: const RouteSettings(name: '/my_listing'),
        builder: (context) => const MyListingScreen(),
      );
      if (currentIndex == 0) {
        Navigator.push(context, route);
      } else {
        Navigator.pushReplacement(context, route);
      }
    } else if (targetIndex == 2) {
      final route = SmoothFadePageRoute(
        settings: const RouteSettings(name: '/enquiry_list'),
        builder: (context) => const EnquiryListScreen(),
      );
      if (currentIndex == 0) {
        Navigator.push(context, route);
      } else {
        Navigator.pushReplacement(context, route);
      }
    } else if (targetIndex == 3) {
      final route = SmoothFadePageRoute(
        settings: const RouteSettings(name: '/company_profile'),
        builder: (context) => const ProfileScreen(),
      );
      if (currentIndex == 0) {
        Navigator.push(context, route);
      } else {
        Navigator.pushReplacement(context, route);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64.h,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(
                index: 0,
                assetPath: 'assets/bottombar/home.png',
                label: 'Home',
              ),
              _buildNavItem(
                index: 1,
                assetPath: 'assets/bottombar/my_listing.png',
                label: 'My Listing',
              ),
              _buildNavItem(
                index: 2,
                assetPath: 'assets/bottombar/enquiry.png',
                label: 'Enquiry',
              ),
              _buildNavItem(
                index: 3,
                assetPath: 'assets/bottombar/profile.png',
                label: 'Profile',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required int index,
    required String assetPath,
    required String label,
  }) {
    final isSelected = currentIndex == index;
    final activeColor = const Color(0xFF0C538E);
    final inactiveColor = const Color(0xFF64748B);

    return Expanded(
      child: InkWell(
        onTap: () => onTap(index),
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              assetPath,
              width: 22.w,
              height: 22.w,
              color: isSelected ? activeColor : inactiveColor,
              fit: BoxFit.contain,
            ),
            SizedBox(height: 4.h),
            TrText(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.inter(
                fontSize: 12.sp,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected ? activeColor : inactiveColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
