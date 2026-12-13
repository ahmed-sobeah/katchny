import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:katchny/config/app_styles.dart';
import 'package:katchny/core/utils/colors_manger.dart';
import 'package:katchny/core/utils/strings_manger.dart';
import 'package:katchny/presentation/screens/widgets/primary_button.dart';

class SuccessDialog {
  static Future<void> show(
    BuildContext context, {
    required String message,
    required String buttonText,
    required VoidCallback onPressed,
    String title = StringsManger.successful,
  }) {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => PopScope(
        canPop: false,
        child: Dialog(
          backgroundColor: context.palette.card,
          insetPadding: REdgeInsets.symmetric(horizontal: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20.r),
            side: BorderSide(color: context.palette.border),
          ),
          child: Padding(
            padding: REdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 96.r,
                  height: 96.r,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border:
                        Border.all(color: context.palette.primary, width: 2),
                  ),
                  child: Icon(Icons.check_rounded,
                      color: context.palette.primary, size: 48.r),
                ),
                SizedBox(height: 16.h),
                Text(
                  title,
                  style: AppStyles.screenTitle(context)
                      .copyWith(color: context.palette.primary),
                ),
                SizedBox(height: 12.h),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: AppStyles.subtitle(context),
                ),
                SizedBox(height: 24.h),
                PrimaryButton(label: buttonText, onPressed: onPressed),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
