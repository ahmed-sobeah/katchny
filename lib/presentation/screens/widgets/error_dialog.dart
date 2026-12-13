import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:flutter/material.dart';
import 'package:katchny/core/utils/colors_manger.dart';
import 'package:katchny/core/utils/strings_manger.dart';

class ErrorDialog {
  static void show(BuildContext context, String message) {
    AwesomeDialog(
      context: context,
      dialogType: DialogType.error,
      headerAnimationLoop: false,
      btnOkColor: context.palette.primary,
      buttonsTextStyle:
          TextStyle(color: Theme.of(context).colorScheme.onPrimary),
      animType: AnimType.rightSlide,
      title: StringsManger.error,
      desc: message,
      btnOkOnPress: () {},
    ).show();
  }

  static void showInfo(BuildContext context, String title, String message) {
    AwesomeDialog(
      context: context,
      dialogType: DialogType.info,
      headerAnimationLoop: false,
      btnOkColor: context.palette.primary,
      buttonsTextStyle:
          TextStyle(color: Theme.of(context).colorScheme.onPrimary),
      animType: AnimType.rightSlide,
      title: title,
      desc: message,
      btnOkOnPress: () {},
    ).show();
  }
}
