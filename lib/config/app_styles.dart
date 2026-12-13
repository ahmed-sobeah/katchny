import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:katchny/core/utils/colors_manger.dart';

class AppStyles {
  static TextStyle screenTitle(BuildContext context) =>
      Theme.of(context).textTheme.bodyMedium!.copyWith(
          color: context.palette.text,
          fontSize: 24.sp,
          fontWeight: FontWeight.w600);
  static TextStyle onboardingTitle(BuildContext context) =>
      Theme.of(context).textTheme.bodyMedium!.copyWith(
          color: context.palette.text,
          fontSize: 26.sp,
          fontWeight: FontWeight.w600);
  static TextStyle title(BuildContext context) =>
      Theme.of(context).textTheme.bodyMedium!.copyWith(
          color: context.palette.text,
          fontSize: 20.sp,
          fontWeight: FontWeight.w600);
  static TextStyle subtitle(BuildContext context) =>
      Theme.of(context).textTheme.bodyMedium!.copyWith(
          color: context.palette.grey,
          fontSize: 14.sp,
          fontWeight: FontWeight.w400);
  static TextStyle label(BuildContext context) =>
      Theme.of(context).textTheme.bodyMedium!.copyWith(
          color: context.palette.text,
          fontSize: 14.sp,
          fontWeight: FontWeight.w500);
  static TextStyle body(BuildContext context) =>
      Theme.of(context).textTheme.bodyMedium!.copyWith(
          color: context.palette.text,
          fontSize: 14.sp,
          fontWeight: FontWeight.w400);
  static TextStyle hint(BuildContext context) =>
      Theme.of(context).textTheme.bodyMedium!.copyWith(
          color: context.palette.hint,
          fontSize: 14.sp,
          fontWeight: FontWeight.w400);
  static TextStyle button(BuildContext context) =>
      Theme.of(context).textTheme.bodyMedium!.copyWith(
          color: ColorsManger.white,
          fontSize: 16.sp,
          fontWeight: FontWeight.w600);
  static TextStyle link(BuildContext context) =>
      Theme.of(context).textTheme.bodyMedium!.copyWith(
          color: context.palette.primary,
          fontSize: 14.sp,
          fontWeight: FontWeight.w500);
  static TextStyle error(BuildContext context) =>
      Theme.of(context).textTheme.bodyMedium!.copyWith(
          color: context.palette.error,
          fontSize: 12.sp,
          fontWeight: FontWeight.w400);
}
