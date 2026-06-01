import 'package:flutter/material.dart';

class AppTheme {
  static const bg             = Color(0xFF0F0F14);
  static const surface        = Color(0xFF1A1A24);
  static const surfaceHigh    = Color(0xFF22222E);
  static const surfaceElevated= Color(0xFF22222E);
  static const border         = Color(0xFF2A2A38);
  static const accent         = Color(0xFF7C6BFA);
  static const accentLight    = Color(0xFF9D90FF);
  static const success        = Color(0xFF4ADE80);
  static const successDim     = Color(0x224ADE80);
  static const warning        = Color(0xFFFBBF24);
  static const warningDim     = Color(0x22FBBF24);
  static const danger         = Color(0xFFF87171);
  static const dangerDim      = Color(0x22F87171);
  static const textPrimary    = Color(0xFFF0EFF8);
  static const textSecondary  = Color(0xFFB0AECA);
  static const textMuted      = Color(0xFF6B6A82);
  static const textFaint      = Color(0xFF44435A);

  static ThemeData get dark => ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: bg,
    colorScheme: const ColorScheme.dark(primary: accent, surface: surface),
    useMaterial3: true,
  );
}
