import 'dart:io';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'tr_text.dart';

/// Animated gradient wave hero header with an overlapping circular avatar.
class GradientWaveProfileHeader extends StatelessWidget {
  final Animation<double> animation;
  final String title;
  final String subtitle;
  final String fallbackInitial;
  final File? selectedImageFile;
  final String? networkImageUrl;
  final VoidCallback onPickImage;
  final Color scaffoldBackgroundColor;

  const GradientWaveProfileHeader({
    super.key,
    required this.animation,
    required this.title,
    required this.subtitle,
    required this.fallbackInitial,
    required this.onPickImage,
    this.selectedImageFile,
    this.networkImageUrl,
    this.scaffoldBackgroundColor = const Color(0xFFF8FAFC),
  });

  @override
  Widget build(BuildContext context) {
    final trimmedInitial =
        fallbackInitial.trim().isNotEmpty ? fallbackInitial.trim()[0].toUpperCase() : 'A';
    final cleanUrl = networkImageUrl?.trim() ?? '';

    return SizedBox(
      width: double.infinity,
      height: 198.h,
      child: Stack(
        alignment: Alignment.topCenter,
        clipBehavior: Clip.none,
        children: [
          AnimatedBuilder(
            animation: animation,
            builder: (context, child) {
              final shift = math.sin(animation.value * 2 * math.pi) * 0.25;
              return Container(
                width: double.infinity,
                height: 184.h,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment(-1.0 + shift, -1.0),
                    end: Alignment(1.0 - shift, 1.0),
                    colors: const [
                      Color(0xFF13417E),
                      Color(0xFF0A6E8C),
                      Color(0xFF089197),
                    ],
                  ),
                ),
                child: CustomPaint(
                  painter: GradientWavePainter(
                    animationValue: animation.value,
                    backgroundColor: scaffoldBackgroundColor,
                  ),
                  child: child,
                ),
              );
            },
            child: Column(
              children: [
                SizedBox(height: 20.h),
                TrText(
                  title,
                  style: GoogleFonts.inter(
                    fontSize: 19.sp,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 5.h),
                TrText(
                  subtitle,
                  style: GoogleFonts.inter(
                    fontSize: 12.5.sp,
                    color: Colors.white.withValues(alpha: 0.9),
                  ),
                ),
              ],
            ),
          ),

          // Avatar with Green Ring and Camera Badge overlapping the wave
          Positioned(
            bottom: 0,
            child: GestureDetector(
              onTap: onPickImage,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 96.w,
                    height: 96.w,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xFF16A34A),
                        width: 3.5,
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x18000000),
                          blurRadius: 12,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    padding: EdgeInsets.all(3.5.r),
                    child: ClipOval(
                      child: Container(
                        color: const Color(0xFFE5EEF9),
                        alignment: Alignment.center,
                        child: selectedImageFile != null
                            ? (kIsWeb
                                ? Image.network(
                                    selectedImageFile!.path,
                                    width: double.infinity,
                                    height: double.infinity,
                                    fit: BoxFit.cover,
                                  )
                                : Image.file(
                                    selectedImageFile!,
                                    width: double.infinity,
                                    height: double.infinity,
                                    fit: BoxFit.cover,
                                  ))
                            : (cleanUrl.isNotEmpty
                                ? Image.network(
                                    cleanUrl,
                                    width: double.infinity,
                                    height: double.infinity,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) =>
                                        _buildInitialText(trimmedInitial),
                                  )
                                : _buildInitialText(trimmedInitial)),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      width: 32.w,
                      height: 32.w,
                      decoration: BoxDecoration(
                        color: const Color(0xFF15468D),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2.5),
                      ),
                      child: Icon(
                        Icons.camera_alt_rounded,
                        size: 16.sp,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInitialText(String initial) {
    return Text(
      initial,
      style: GoogleFonts.inter(
        fontSize: 34.sp,
        fontWeight: FontWeight.w800,
        color: const Color(0xFF172B4D),
      ),
    );
  }
}

class GradientWavePainter extends CustomPainter {
  final double animationValue;
  final Color backgroundColor;

  const GradientWavePainter({
    required this.animationValue,
    required this.backgroundColor,
  });

  Path _buildWavePath(
    Size size, {
    required double baseY,
    required double amplitude,
    required double cycles,
    required double phase,
  }) {
    final path = Path();
    path.moveTo(0, size.height);
    for (double x = 0; x <= size.width; x += 2) {
      final y = baseY +
          amplitude *
              math.sin((x / size.width) * cycles * 2 * math.pi + phase);
      path.lineTo(x, y);
    }
    path.lineTo(size.width, size.height);
    path.close();
    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final t = animationValue * 2 * math.pi;

    // 1. Back translucent teal gradient wave
    final backWavePaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [
          const Color(0xFF14B8A6).withValues(alpha: 0.35),
          const Color(0xFF2DD4BF).withValues(alpha: 0.45),
        ],
      ).createShader(Offset.zero & size);

    canvas.drawPath(
      _buildWavePath(
        size,
        baseY: size.height * 0.72,
        amplitude: 11,
        cycles: 1.5,
        phase: t,
      ),
      backWavePaint,
    );

    // 2. Mid cyan-teal gradient wave flowing in opposite direction
    final midWavePaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [
          const Color(0xFF0EA5A4).withValues(alpha: 0.45),
          const Color(0xFF06B6D4).withValues(alpha: 0.35),
        ],
      ).createShader(Offset.zero & size);

    canvas.drawPath(
      _buildWavePath(
        size,
        baseY: size.height * 0.76,
        amplitude: 9,
        cycles: 1.8,
        phase: -t + 1.2,
      ),
      midWavePaint,
    );

    // 3. Foreground wave matching scaffold background
    final frontWavePaint = Paint()..color = backgroundColor;
    canvas.drawPath(
      _buildWavePath(
        size,
        baseY: size.height * 0.81,
        amplitude: 8,
        cycles: 1.6,
        phase: t + 2.4,
      ),
      frontWavePaint,
    );
  }

  @override
  bool shouldRepaint(covariant GradientWavePainter oldDelegate) {
    return oldDelegate.animationValue != animationValue ||
        oldDelegate.backgroundColor != backgroundColor;
  }
}
