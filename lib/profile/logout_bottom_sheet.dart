import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../login_sections/login_screen.dart';
import '../services/login_api.dart';
import 'package:true_chit/widgets/smooth_page_route.dart';
import '../widgets/tr_text.dart';

void showLogoutBottomSheet(BuildContext context) {
  _showSessionActionBottomSheet(
    context,
    title: 'Log out ?',
    subtitle: 'Are you sure you want to log out ?',
    iconAsset: 'assets/profile_images/logout.png',
    confirmLabel: 'Log out',
    defaultErrorMessage: 'Unable to logout. Please try again.',
    onConfirmAction: LoginApi.logout,
  );
}

void showDeleteAccountBottomSheet(BuildContext context) {
  _showSessionActionBottomSheet(
    context,
    title: 'Delete Account ?',
    subtitle:
        'Are you sure you want to delete your account? This action cannot be undone.',
    iconAsset: 'assets/profile_images/delete.png',
    confirmLabel: 'Delete',
    defaultErrorMessage: 'Unable to delete account. Please try again.',
    onConfirmAction: LoginApi.deleteAccount,
  );
}

void _showSessionActionBottomSheet(
  BuildContext context, {
  required String title,
  required String subtitle,
  required String iconAsset,
  required String confirmLabel,
  required String defaultErrorMessage,
  required Future<Map<String, dynamic>> Function() onConfirmAction,
}) {
  final rootNavigator = Navigator.of(context);
  final messenger = ScaffoldMessenger.maybeOf(context);
  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (BuildContext ctx) {
      return _SessionActionBottomSheetContent(
        rootNavigator: rootNavigator,
        messenger: messenger,
        title: title,
        subtitle: subtitle,
        iconAsset: iconAsset,
        confirmLabel: confirmLabel,
        defaultErrorMessage: defaultErrorMessage,
        onConfirmAction: onConfirmAction,
      );
    },
  );
}

class _SessionActionBottomSheetContent extends StatefulWidget {
  final NavigatorState rootNavigator;
  final ScaffoldMessengerState? messenger;
  final String title;
  final String subtitle;
  final String iconAsset;
  final String confirmLabel;
  final String defaultErrorMessage;
  final Future<Map<String, dynamic>> Function() onConfirmAction;

  const _SessionActionBottomSheetContent({
    required this.rootNavigator,
    required this.messenger,
    required this.title,
    required this.subtitle,
    required this.iconAsset,
    required this.confirmLabel,
    required this.defaultErrorMessage,
    required this.onConfirmAction,
  });

  @override
  State<_SessionActionBottomSheetContent> createState() =>
      _SessionActionBottomSheetContentState();
}

class _SessionActionBottomSheetContentState
    extends State<_SessionActionBottomSheetContent> {
  bool _isSubmitting = false;
  String? _errorMessage;

  Future<void> _handleConfirm() async {
    if (_isSubmitting) return;
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    final result = await widget.onConfirmAction();
    if (!mounted) return;

    final hasError = result['error'] == true || result['error'] == 'true';
    if (hasError) {
      setState(() {
        _isSubmitting = false;
        _errorMessage = (result['error_msg'] ??
                result['message'] ??
                widget.defaultErrorMessage)
            .toString();
      });
      return;
    }

    final successMsg =
        (result['error_msg'] ?? result['message'] ?? '').toString().trim();

    Navigator.pop(context);
    widget.rootNavigator.pushAndRemoveUntil(
      SmoothPageRoute(
        builder: (context) => const LoginScreen(),
      ),
      (route) => false,
    );

    if (successMsg.isNotEmpty) {
      widget.messenger?.showSnackBar(
        SnackBar(
          content: Text(successMsg, style: GoogleFonts.inter(fontSize: 13.sp)),
          backgroundColor: const Color(0xFF16A34A),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24.r),
          topRight: Radius.circular(24.r),
        ),
      ),
      padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 24.h),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Close 'X' button at top right
          Align(
            alignment: Alignment.topRight,
            child: IconButton(
              onPressed: _isSubmitting ? null : () => Navigator.pop(context),
              icon: Icon(
                Icons.close_rounded,
                size: 22.sp,
                color: const Color(0xFF64748B),
              ),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
          ),

          SizedBox(height: 4.h),

          // Action Icon Container with #FDEDED background
          Container(
            width: 56.w,
            height: 56.w,
            decoration: const BoxDecoration(
              color: Color(0xFFFDEDED),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Image.asset(
                widget.iconAsset,
                width: 26.w,
                height: 26.w,
                fit: BoxFit.contain,
              ),
            ),
          ),

          SizedBox(height: 16.h),

          // Title
          TrText(
            widget.title,
            style: GoogleFonts.inter(
              fontSize: 18.sp,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF0F172A),
            ),
          ),

          SizedBox(height: 8.h),

          // Subtitle
          TrText(
            widget.subtitle,
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              fontSize: 13.5.sp,
              color: const Color(0xFF64748B),
              fontWeight: FontWeight.w400,
            ),
          ),

          if (_errorMessage != null) ...[
            SizedBox(height: 12.h),
            TrText(
              _errorMessage!,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 12.5.sp,
                fontWeight: FontWeight.w500,
                color: const Color(0xFFDC2626),
              ),
            ),
          ],

          SizedBox(height: 24.h),

          // Cancel and Confirm buttons row
          Row(
            children: [
              // Cancel button with 0.88px border #DFDFDF
              Expanded(
                child: SizedBox(
                  height: 46.h,
                  child: OutlinedButton(
                    onPressed:
                        _isSubmitting ? null : () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(
                        color: Color(0xFFDFDFDF),
                        width: 0.88,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                    ),
                    child: TrText(
                      'Cancel',
                      style: GoogleFonts.inter(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF334155),
                      ),
                    ),
                  ),
                ),
              ),

              SizedBox(width: 12.w),

              // Confirm button with background #FF4A4C and shadow
              Expanded(
                child: Container(
                  height: 46.h,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFF4A4C),
                    borderRadius: BorderRadius.circular(12.r),
                    boxShadow: const [
                      BoxShadow(
                        offset: Offset(0, 0.58),
                        blurRadius: 1.16,
                        spreadRadius: 0,
                        color: Color(0x0D000000),
                      ),
                    ],
                  ),
                  child: ElevatedButton(
                    onPressed: _isSubmitting ? null : _handleConfirm,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                    ),
                    child: _isSubmitting
                        ? SizedBox(
                            width: 20.w,
                            height: 20.w,
                            child: const CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2.2,
                            ),
                          )
                        : TrText(
                            widget.confirmLabel,
                            style: GoogleFonts.inter(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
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
    );
  }
}

/// Reusable red outlined button for destructive session actions (Logout / Delete Account).
class SessionActionOutlinedButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  final String? iconAsset;

  const SessionActionOutlinedButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.iconAsset,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 48.h,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          side: const BorderSide(
            color: Color(0xFFD62E30),
            width: 1.0,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24.r),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (iconAsset != null) ...[
              Image.asset(
                iconAsset!,
                width: 18.w,
                height: 18.w,
                fit: BoxFit.contain,
                color: const Color(0xFFD62E30),
              ),
              SizedBox(width: 8.w),
            ],
            TrText(
              label,
              style: GoogleFonts.inter(
                fontSize: 15.sp,
                fontWeight: FontWeight.w600,
                color: const Color(0xFFD62E30),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
