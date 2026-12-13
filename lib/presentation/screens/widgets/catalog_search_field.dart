import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:katchny/config/app_styles.dart';
import 'package:katchny/core/utils/colors_manger.dart';

class CatalogSearchField extends StatelessWidget {
  const CatalogSearchField({
    super.key,
    required this.hintText,
    required this.onChanged,
  });

  final String hintText;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(10.r),
      borderSide: BorderSide(color: context.palette.border),
    );

    return Padding(
      padding: REdgeInsets.fromLTRB(16, 8, 16, 10),
      child: TextField(
        onChanged: onChanged,
        style: AppStyles.body(context),
        decoration: InputDecoration(
          prefixIcon: Icon(Icons.search, color: context.palette.grey),
          hintText: hintText,
          hintStyle: AppStyles.subtitle(context),
          border: border,
          enabledBorder: border,
        ),
      ),
    );
  }
}
