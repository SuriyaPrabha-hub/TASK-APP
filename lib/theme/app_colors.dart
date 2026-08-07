import 'package:flutter/material.dart';

class AppColors {
  // Primary & Secondary Colors
  static const Color primaryBlue = Color(0xFF2563EB);
  static const Color primaryPurple = Color(0xFF7C3AED);
  static const Color accentIndigo = Color(0xFF4F46E5);
  static const Color accentLightBlue = Color(0xFF60A5FA);

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primaryBlue, primaryPurple],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient cardGradient = LinearGradient(
    colors: [Color(0xFF2563EB), Color(0xFF7C3AED)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient backgroundGradient = LinearGradient(
    colors: [Color(0xFFFFFFFF), Color(0xFFF8FBFF), Color(0xFFEAF4FF)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient splashGradient = LinearGradient(
    colors: [Color(0xFFFFFFFF), Color(0xFFF8FBFF), Color(0xFFEAF4FF)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  // Background
  static const Color backgroundWhite = Color(0xFFFFFFFF);
  static const Color backgroundDark = Color(0xFFF8FBFF); // Was dark, now light blueish
  static const Color backgroundCard = Color(0xFFFFFFFF);
  static const Color backgroundElevated = Color(0xFFF1F5F9);

  // Shadows
  static List<BoxShadow> softShadow = [
    BoxShadow(
      color: const Color(0x0D000000),
      blurRadius: 12,
      offset: const Offset(0, 4),
    ),
  ];

  static List<BoxShadow> buttonShadow = [
    BoxShadow(
      color: primaryBlue.withOpacity(0.3),
      blurRadius: 12,
      offset: const Offset(0, 4),
    ),
  ];

  // Surface / Glass
  static const Color glassSurface = Color(0xE6FFFFFF); // White with 90% opacity
  static const Color glassBorder = Color(0xFFD6E4FF);

  // Priority Colors
  static const Color priorityHigh = Color(0xFFEF4444);
  static const Color priorityMedium = Color(0xFFF59E0B);
  static const Color priorityLow = Color(0xFF10B981);

  static const Color priorityHighBg = Color(0xFFFEF2F2);
  static const Color priorityMediumBg = Color(0xFFFFFBEB);
  static const Color priorityLowBg = Color(0xFFECFDF5);

  // Status Colors
  static const Color statusPending = Color(0xFFF59E0B);
  static const Color statusInProgress = Color(0xFF2563EB);
  static const Color statusCompleted = Color(0xFF10B981);
  static const Color statusOverdue = Color(0xFFEF4444);
  static const Color statusRejected = Color(0xFF64748B);

  static const Color statusPendingBg = Color(0xFFFFFBEB);
  static const Color statusInProgressBg = Color(0xFFEFF6FF);
  static const Color statusCompletedBg = Color(0xFFECFDF5);
  static const Color statusOverdueBg = Color(0xFFFEF2F2);
  static const Color statusRejectedBg = Color(0xFFF1F5F9);

  // Text Colors
  static const Color textPrimary = Color(0xFF1E293B);
  static const Color textSecondary = Color(0xFF64748B);
  static const Color textMuted = Color(0xFF94A3B8);

  // Chart Colors
  static const List<Color> chartColors = [
    Color(0xFF2563EB),
    Color(0xFF7C3AED),
    Color(0xFF10B981),
    Color(0xFFF59E0B),
    Color(0xFF60A5FA),
  ];

  // Stat Card Colors
  static const Color statBlue = Color(0xFF2563EB);
  static const Color statPurple = Color(0xFF7C3AED);
  static const Color statGreen = Color(0xFF10B981);
  static const Color statRed = Color(0xFFEF4444);
  static const Color statOrange = Color(0xFFF59E0B);
}
