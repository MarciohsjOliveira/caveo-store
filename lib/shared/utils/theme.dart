import 'package:caveo_mobile_task/shared/utils/app_colors.dart';
import 'package:flutter/material.dart';

ThemeData buildTheme() {
  const brand = AppColors.brand;
  return ThemeData(
    colorScheme: ColorScheme.fromSeed(seedColor: brand, primary: brand),
    useMaterial3: true,
    appBarTheme: const AppBarTheme(
      backgroundColor: brand,
      foregroundColor: Colors.white,
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(color: brand),
  );
}
