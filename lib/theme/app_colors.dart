import 'package:flutter/material.dart';

class AppColors {
  // Primary Gradient Colors
  static const Color primaryBlue = Color(0xFF2563EB);
  static const Color primaryPurple = Color(0xFF7C3AED);
  static const Color accentIndigo = Color(0xFF4F46E5);

  // Gradient definitions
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

  static const LinearGradient splashGradient = LinearGradient(
    colors: [Color(0xFFFFFFFF), Color(0xFFF8FBFF), Color(0xFFEAF4FF)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  // Background
  static const Color backgroundDark = Color(0xFFF8FBFF); // Was dark, now light blueish
  static const Color backgroundCard = Color(0xFFFFFFFF);
  static const Color backgroundElevated = Color(0xFFF1F5F9);

  // Surface / Glass
  static const Color glassSurface = Color(0xE6FFFFFF); // White with 90% opacity
  static const Color glassBorder = Color(0xFFD6E4FF);

  // Priority Colors
  static const Color priorityHigh = Color(0xFFEF4444);
  static const Color priorityMedium = Color(0xFFF97316);
  static const Color priorityLow = Color(0xFF22C55E);

  static const Color priorityHighBg = Color(0x1AEF4444);
  static const Color priorityMediumBg = Color(0x1AF97316);
  static const Color priorityLowBg = Color(0x1A22C55E);

  // Status Colors
  static const Color statusPending = Color(0xFFF59E0B);
  static const Color statusInProgress = Color(0xFF3B82F6);
  static const Color statusCompleted = Color(0xFF10B981);
  static const Color statusOverdue = Color(0xFFEF4444);
  static const Color statusRejected = Color(0xFF6B7280);

  static const Color statusPendingBg = Color(0x1AF59E0B);
  static const Color statusInProgressBg = Color(0x1A3B82F6);
  static const Color statusCompletedBg = Color(0x1A10B981);
  static const Color statusOverdueBg = Color(0x1AEF4444);
  static const Color statusRejectedBg = Color(0x1A6B7280);

  // Text Colors
  static const Color textPrimary = Color(0xFF1E293B);
  static const Color textSecondary = Color(0xFF64748B);
  static const Color textMuted = Color(0xFF94A3B8);

  // Chart Colors
  static const List<Color> chartColors = [
    Color(0xFF3B82F6),
    Color(0xFF8B5CF6),
    Color(0xFF10B981),
    Color(0xFFF59E0B),
    Color(0xFFEF4444),
  ];

  // Stat Card Colors
  static const Color statBlue = Color(0xFF1D4ED8);
  static const Color statPurple = Color(0xFF7C3AED);
  static const Color statGreen = Color(0xFF059669);
  static const Color statRed = Color(0xFFDC2626);
  static const Color statOrange = Color(0xFFD97706);
}
