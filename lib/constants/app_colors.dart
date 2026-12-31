import 'package:flutter/material.dart';

class AppColors {
  static const Color primaryBlue = Color(0xFF15468D);
  static const Color secondaryBlue = Color(0xFF0C538E);
  static const Color darkTeal = Color(0xFF086C96);
  static const Color teal = Color(0xFF079E9B);
  static const Color lightTeal = Color(0xFF00C2B2);
  static const Color textDark = Color(0xFF0F172A);
  static const Color textMuted = Color(0xFF64748B);
  static const Color borderLight = Color(0xFFE2E8F0);
  static const Color bgDisabled = Color(0xFFE5EDF5);
  static const Color successGreen = Color(0xFF22C55E);
  static const Color categoryCircleBg = Color(0xFFE1F0FE);

  static const LinearGradient appGradient = LinearGradient(
    begin: Alignment(-0.6, -0.8),
    end: Alignment(0.6, 0.8),
    colors: [
      primaryBlue,
      secondaryBlue,
      darkTeal,
      teal,
    ],
    stops: [0.0, 0.5105, 0.6619, 1.0],
  );
}
