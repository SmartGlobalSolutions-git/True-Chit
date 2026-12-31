import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Circular company logo avatar with network image and fallback icon.
class ChitOwnerLogo extends StatelessWidget {
  final String logoUrl;
  final double size;

  const ChitOwnerLogo({
    super.key,
    required this.logoUrl,
    this.size = 54,
  });

  @override
  Widget build(BuildContext context) {
    final trimmed = logoUrl.trim();
    return Container(
      width: size.w,
      height: size.w,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(
          color: const Color(0xFFE2E8F0),
          width: 1.5,
        ),
      ),
      child: ClipOval(
        child: trimmed.isNotEmpty
            ? Image.network(
                trimmed,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _fallback(),
              )
            : _fallback(),
      ),
    );
  }

  Widget _fallback() {
    return Container(
      color: const Color(0xFFF1F5F9),
      padding: EdgeInsets.all(8.r),
      child: Icon(
        Icons.business_rounded,
        size: (size * 0.48).sp,
        color: const Color(0xFF15468D),
      ),
    );
  }
}
