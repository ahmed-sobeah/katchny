import 'package:katchny/core/utils/colors_manger.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:katchny/config/app_styles.dart';

class DetailSection extends StatelessWidget {
  const DetailSection(
      {super.key, required this.title, required this.child, this.label});

  final String title;
  final String? label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final sectionLabel = label;
    return Padding(
      padding: REdgeInsets.only(top: 26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (sectionLabel != null) ...[
            Text(sectionLabel,
                style: AppStyles.link(context).copyWith(
                    color: (Theme.of(context).brightness == Brightness.dark
                        ? const Color(0xFFAA80FF)
                        : context.palette.accent))),
            SizedBox(height: 5.h),
          ],
          Text(title, style: AppStyles.title(context)),
          SizedBox(height: 12.h),
          child,
        ],
      ),
    );
  }
}
