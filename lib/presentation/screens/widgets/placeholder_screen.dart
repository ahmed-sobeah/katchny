import 'package:flutter/material.dart';
import 'package:katchny/config/app_styles.dart';
import 'package:katchny/core/utils/colors_manger.dart';
import 'package:katchny/core/utils/strings_manger.dart';

/// Stand-in for screens that are not built yet.
class PlaceholderScreen extends StatelessWidget {
  const PlaceholderScreen({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.palette.background,
      appBar: AppBar(
        backgroundColor: context.palette.background,
        title: Text(title, style: AppStyles.label(context)),
      ),
      body: Center(
        child:
            Text(StringsManger.comingSoon, style: AppStyles.subtitle(context)),
      ),
    );
  }
}
