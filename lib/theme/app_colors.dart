import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color(0xFF34A853);
  static const Color primaryDark = Color(0xFF288540);
  static const Color primaryLight = Color(0xFFE8F5E9);
  
  static const Color background = Colors.white;
  static const Color surface = Colors.white;
  
  static const Color textPrimary = Color(0xFF1E293B);
  static const Color textSecondary = Color(0xFF64748B);
  
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  
  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF4ADE80),
      Color(0xFF22C55E),
      Color(0xFF16A34A),
    ],
  );
}
