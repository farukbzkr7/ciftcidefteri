import 'package:cifci_rehberi/core/constants/app_colors.dart';
import 'package:flutter/material.dart';

import '../constants/app_fonts.dart';

class AppTheme {
  static ThemeData get theme {
    return ThemeData(
        primaryColor: AppColors.green,
        scaffoldBackgroundColor: AppColors.white,
        textTheme: TextTheme(
            headlineLarge: AppFonts.headlinelarge,
            headlineMedium: AppFonts.blacheadline,
            bodyMedium: AppFonts.bodymedium,
            bodySmall: AppFonts.textfield,
            labelMedium: AppFonts.buttonText,
            labelSmall: AppFonts.errormesege,
            titleSmall: AppFonts.bodysmall));
  }
}
