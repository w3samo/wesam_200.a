import 'package:flutter/material.dart';

class AppColors {
  // Primary Colors
  static const Color primary = Color(0xFF2D5BFF);
  static const Color primaryDark = Color(0xFF1A3DB0);
  static const Color primaryLight = Color(0xFF5A85FF);
  
  // Secondary Colors
  static const Color secondary = Color(0xFFFF8C42);
  static const Color secondaryDark = Color(0xFFE66A1A);
  
  // Status Colors
  static const Color success = Color(0xFF34C759);
  static const Color warning = Color(0xFFFF9500);
  static const Color error = Color(0xFFFF3B30);
  static const Color info = Color(0xFF007AFF);
  
  // Neutral Colors
  static const Color black = Color(0xFF1C1C1E);
  static const Color darkGray = Color(0xFF2C2C2E);
  static const Color gray = Color(0xFF3A3A3C);
  static const Color lightGray = Color(0xFFC7C7CC);
  static const Color white = Color(0xFFFFFFFF);
  static const Color background = Color(0xFFF2F2F7);
  
  // Tender Status Colors
  static const Color tenderOpen = Color(0xFF34C759);
  static const Color tenderClosed = Color(0xFFFF3B30);
  static const Color tenderInProgress = Color(0xFF007AFF);
  
  // Gradient Colors
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, primaryLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}