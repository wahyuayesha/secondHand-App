import 'package:flutter/material.dart';

/// Semua warna aplikasi. Jangan menulis Color(...) di luar file ini.
abstract class AppColors {
  // Merek
  static const primary = Color(0xFFD32424);
  static const primaryDark = Color(0xFF8B1B1B);
  static const logoRed = Color(0xFFE50914);
  static const buttonStart = Color(0xFFECB57C);
  static const buttonEnd = Color(0xFFE8942B);

  // Netral
  static const white = Color(0xFFFFFFFF);
  static const black = Color(0xFF000000);
  static const transparent = Color(0x00000000);
  static const textPrimary = Color(0xFF222222);
  static const textSecondary = Color(0x8A000000);
  static const hint = Color(0xFFA6A6A6);
  static const border = Color(0xFFB0B0B0);
  static const tile = Color(0xFFEAEAEA);
  static const surface = Color(0xFFF5F5F7);

  // Lapisan dan bayangan
  static const overlay = Color(0x73000000);
  static const dotInactive = Color(0x62FFFFFF);
  static const shadow = Color(0x1F000000);
  static const shadowSoft = Color(0x14000000);

  // Status dan lainnya
  static const warningBackground = Color(0xFFFFF6BF);
  static const warningBorder = Color(0xFFC9A100);
  static const warningText = Color(0xFF9A7B12);
  static const link = Color(0xFF1A73E8);
  static const successBackground = Color(0xFFB7F7B9);
  static const successText = Color(0xFF1B7F2E);
  static const noticeBackground = Color(0xFFFFF8EC);
  static const noticeIcon = Color(0xFFFBB040);
  static const inputStart = Color(0xFF1565C0);
  static const inputEnd = Color(0xFFE91EA0);
}

/// Semua gradasi aplikasi.
abstract class AppGradients {
  static const button = LinearGradient(
    colors: [AppColors.buttonStart, AppColors.buttonEnd],
  );

  static const inputBorder = LinearGradient(
    colors: [AppColors.inputStart, AppColors.inputEnd],
  );

  /// Gradasi hitam di atas gambar onboarding.
  static const imageOverlay = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [AppColors.transparent, AppColors.transparent, AppColors.black],
    stops: [0, 0.45, 0.82],
  );
}
