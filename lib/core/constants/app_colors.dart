import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Primary palette
  static const Color primary = Color(0xFF2563EB);
  static const Color primaryLight = Color(0xFF60A5FA);
  static const Color primaryDark = Color(0xFF1D4ED8);

  // Status colors
  static const Color success = Color(0xFF16A34A);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFDC2626);
  static const Color info = Color(0xFF0EA5E9);

  // Neutral
  static const Color background = Color(0xFFF8FAFC);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFE2E8F0);
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF64748B);
  static const Color textHint = Color(0xFF94A3B8);
  static const Color divider = Color(0xFFE2E8F0);

  // Project status colors
  static const Color statusPending = Color(0xFF94A3B8);
  static const Color statusInProgress = Color(0xFF2563EB);
  static const Color statusInspecting = Color(0xFFF59E0B);
  static const Color statusCompleted = Color(0xFF16A34A);
  static const Color statusSuspended = Color(0xFFDC2626);

  static Color statusColor(String status) {
    switch (status) {
      case 'pending':
        return statusPending;
      case 'inProgress':
        return statusInProgress;
      case 'inspecting':
        return statusInspecting;
      case 'completed':
        return statusCompleted;
      case 'suspended':
        return statusSuspended;
      default:
        return textHint;
    }
  }
}
