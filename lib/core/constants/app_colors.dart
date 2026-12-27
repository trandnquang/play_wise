import 'package:flutter/material.dart';

/// Bảng màu chuẩn Material 3 cho ứng dụng PlayWise.
class AppColors {
  AppColors._();

  // Màu chủ đạo (Indigo/Blue)
  static const Color primary = Color(0xFF3949AB);
  static const Color primaryLight = Color(0xFF6F74DD);
  static const Color primaryDark = Color(0xFF00227B);

  // Màu nhấn cho giá đang giảm & badge phần trăm giảm giá
  static const Color saleAccent = Color(0xFFEF6C00);
  static const Color saleBackground = Color(0xFFFFF3E0);

  // Màu trạng thái
  static const Color success = Color(0xFF2E7D32);
  static const Color successBackground = Color(0xFFE8F5E9);
  static const Color error = Color(0xFFC62828);
  static const Color errorBackground = Color(0xFFFFEBEE);
  static const Color warning = Color(0xFFF9A825);

  // Màu bề mặt & chữ trung tính (Light theme)
  static const Color scaffoldBackground = Color(0xFFF6F7FB);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFEEF0F6);
  static const Color border = Color(0xFFE0E3EB);

  static const Color textPrimary = Color(0xFF1A1D26);
  static const Color textSecondary = Color(0xFF5F667A);
  static const Color textMuted = Color(0xFF8C93A6);

  // Màu bề mặt & chữ cho chế độ Tối (Modern Dark Slate)
  static const Color darkScaffoldBackground = Color(0xFF0F172A);
  static const Color darkSurface = Color(0xFF1E293B);
  static const Color darkSurfaceVariant = Color(0xFF334155);
  static const Color darkBorder = Color(0xFF334155);
  static const Color darkTextPrimary = Color(0xFFF1F5F9);
  static const Color darkTextSecondary = Color(0xFF94A3B8);
}
