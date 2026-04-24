import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get theme => ThemeData(
        useMaterial3: true,
        colorScheme: const ColorScheme.dark(
          surface: AppColors.sidebarBg,
          primary: AppColors.welcomeAccent,
          onPrimary: AppColors.white,
          secondary: AppColors.nodeActive,
          onSecondary: AppColors.black,
        ),
        fontFamily: 'Inter',
        scaffoldBackgroundColor: AppColors.sidebarBg,
        textTheme: const TextTheme(
          headlineLarge: TextStyle(
            color: AppColors.sidebarText,
            fontSize: 32,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.5,
          ),
          headlineMedium: TextStyle(
            color: AppColors.sidebarText,
            fontSize: 24,
            fontWeight: FontWeight.w600,
          ),
          titleMedium: TextStyle(
            color: AppColors.sidebarText,
            fontSize: 15,
            fontWeight: FontWeight.w500,
          ),
          bodyMedium: TextStyle(
            color: AppColors.sidebarMuted,
            fontSize: 13,
            fontWeight: FontWeight.w400,
          ),
          labelSmall: TextStyle(
            color: AppColors.sidebarMuted,
            fontSize: 11,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.5,
          ),
        ),
        dividerColor: AppColors.sidebarBorder,
        dialogTheme: const DialogThemeData(
          backgroundColor: AppColors.sidebarBg,
        ),
      );
}
