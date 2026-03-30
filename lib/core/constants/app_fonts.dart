import 'package:cifci_rehberi/core/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AppFonts {
  static const String fontFamily = 'PlusJakartaSans';

  static TextStyle headlinelarge = TextStyle(
      fontFamily: fontFamily,
      fontSize: 32.sp,
      fontWeight: FontWeight.bold,
      color: AppColors.green);
  static TextStyle blacheadline = TextStyle(
      fontFamily: fontFamily,
      fontSize: 18.sp,
      fontWeight: FontWeight.bold,
      color: AppColors.black);

  static TextStyle bodymedium = TextStyle(
      fontFamily: fontFamily,
      fontSize: 12.sp,
      fontWeight: FontWeight.w500,
      color: AppColors.gray);

  static TextStyle buttonText = TextStyle(
      fontFamily: fontFamily,
      fontWeight: FontWeight.w500,
      fontSize: 14.sp,
      color: Colors.white);

  static TextStyle errormesege = TextStyle(
      fontFamily: fontFamily,
      fontWeight: FontWeight.w500,
      fontSize: 10.sp,
      color: Colors.red);

  static TextStyle textfield = TextStyle(
      fontFamily: fontFamily,
      fontWeight: FontWeight.w500,
      fontSize: 14.sp,
      color: Colors.black);
  static TextStyle bodysmall = TextStyle(
      fontFamily: fontFamily,
      fontSize: 8.sp,
      fontWeight: FontWeight.w500,
      color: AppColors.white);
}
