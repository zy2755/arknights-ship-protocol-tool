import 'package:flutter/material.dart';

class AppColors {
  static const bg = Color(0xFF0D1015);
  static const surface = Color(0xFF161B23);
  static const surfaceAlt = Color(0xFF1D2430);
  static const border = Color(0xFF2A3240);
  static const accent = Color(0xFFE8C37E);
  static const cyan = Color(0xFF4ECDC4);
  static const green = Color(0xFF40B196);
  static const red = Color(0xFFFF6B6B);
  static const text = Color(0xFFE8EAED);
  static const textDim = Color(0xFF98A2B3);
  static const core = Color(0xFFE8C37E);
  static const regular = Color(0xFF6FB3F2);
}

/// 等阶颜色（明日方舟稀有度）
Color rankColor(int rank) {
  switch (rank) {
    case 6:
      return const Color(0xFFFF9800);
    case 5:
      return const Color(0xFFFFC107);
    case 4:
      return const Color(0xFFB388FF);
    case 3:
      return const Color(0xFF64B5F6);
    case 2:
      return const Color(0xFF66BB6A);
    default:
      return const Color(0xFF9E9E9E);
  }
}

String rankRoman(int rank) {
  const r = ['', 'Ⅰ', 'Ⅱ', 'Ⅲ', 'Ⅳ', 'Ⅴ', 'Ⅵ'];
  return (rank >= 1 && rank <= 6) ? r[rank] : '$rank';
}

ThemeData buildTheme() {
  final base = ThemeData.dark(useMaterial3: true);
  return base.copyWith(
    scaffoldBackgroundColor: AppColors.bg,
    colorScheme: base.colorScheme.copyWith(
      primary: AppColors.accent,
      secondary: AppColors.cyan,
      surface: AppColors.surface,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.bg,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        color: AppColors.text,
        fontSize: 18,
        fontWeight: FontWeight.w600,
      ),
      iconTheme: IconThemeData(color: AppColors.textDim),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
        side: BorderSide(color: AppColors.border),
      ),
    ),
    cardTheme: CardThemeData(
      color: AppColors.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: AppColors.border),
      ),
    ),
    dividerTheme: const DividerThemeData(color: AppColors.border, thickness: 1),
    textTheme: base.textTheme.apply(
      bodyColor: AppColors.text,
      displayColor: AppColors.text,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surfaceAlt,
      isDense: true,
      hintStyle: const TextStyle(color: AppColors.textDim, fontSize: 14),
      prefixIconColor: AppColors.textDim,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
    ),
    chipTheme: base.chipTheme.copyWith(
      backgroundColor: AppColors.surfaceAlt,
      selectedColor: AppColors.accent.withValues(alpha: 0.18),
      side: const BorderSide(color: AppColors.border),
      labelStyle: const TextStyle(color: AppColors.text, fontSize: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    ),
    scrollbarTheme: ScrollbarThemeData(
      thumbColor: WidgetStateProperty.all(AppColors.border),
      radius: const Radius.circular(4),
      thickness: WidgetStateProperty.all(6),
    ),
  );
}
