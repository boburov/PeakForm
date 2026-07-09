import 'package:flutter/material.dart';

/// Ilova ranglari (login + dashboard uchun umumiy palitra)
class AppColors {
  // Login ekranidagi coral
  static const coral = Color(0xFFDB6A42);
  static const coralLight = Color(0xFFE7895A);
  static const sand = Color(0xFFE1C77E);

  // Auth (login/register) header gradienti — chapdan-yuqori to'q, o'ngdan-past ochroq
  static const headerTop = Color(0xFFEA5A17);
  static const headerBottom = Color(0xFFF4993F);
  static const fieldBorder = Color(0xFFE6E6E6);

  // Dashboard aksenti (yorqinroq to'q sariq)
  static const orange = Color(0xFFF2761D);
  static const orangeLight = Color(0xFFF79A4E);

  // Metrikalar ranglari
  static const stepsGreen = Color(0xFF34A853);
  static const stepsBarLight = Color(0xFFD7EDD9);
  static const stepsBarActive = Color(0xFF6DBE7C);
  static const caloriesOrange = Color(0xFFEE7B34);
  static const caloriesTrack = Color(0xFFF3E4DA);
  static const waterBlue = Color(0xFF52A7DF);
  static const waterTrack = Color(0xFFDCEBF6);
  static const sleepAmber = Color(0xFFF5A623);
  static const weightGreen = Color(0xFF34A853);

  static const green = Color(0xFF7BB894);
  static const black = Color(0xFF141414);
  static const field = Color(0xFFF0F0F0);
  static const scaffold = Color(0xFFEDECEA);
  static const hint = Color(0xFF9A9A9A);
  static const link = Color(0xFF222222);

  // Dashboard fon gradienti
  static const bgTop = Color(0xFFEFEEEC);
  static const bgBottom = Color(0xFFE2E1DF);

  // Pastki navigatsiya paneli
  static const navBar = Color(0xFF3A3A3A);
  static const navInactive = Color(0xFFAFAFAF);
}

/// Soyalar dizayndagidan 50% pasaytirilgan (yumshoqroq).
class AppShadows {
  static List<BoxShadow> get card => const [
        BoxShadow(
          color: Color(0x0F000000), // ~6% qora (odatdagi ~12% dan 50% kam)
          blurRadius: 12,
          offset: Offset(0, 5),
        ),
      ];

  static List<BoxShadow> get soft => const [
        BoxShadow(
          color: Color(0x0A000000), // ~4%
          blurRadius: 8,
          offset: Offset(0, 3),
        ),
      ];
}

ThemeData buildAppTheme() {
  return ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: AppColors.scaffold,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.coral,
      primary: AppColors.coral,
    ),
    fontFamily: 'Roboto',
  );
}
