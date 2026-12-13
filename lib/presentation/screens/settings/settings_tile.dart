import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:katchny/config/app_styles.dart';
import 'package:katchny/core/utils/colors_manger.dart';
import 'package:katchny/presentation/screens/widgets/detail_panel.dart';

class SettingsTile extends StatelessWidget {
  const SettingsTile({
    super.key,
    required this.title,
    required this.icon,
    this.subtitle,
    this.onTap,
    this.trailing,
  });

  final String title;
  final IconData icon;
  final String? subtitle;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final description = subtitle;
    return Padding(
      padding: REdgeInsets.only(bottom: 12),
      child: DetailPanel(
        padding: EdgeInsets.zero,
        child: ListTile(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14.r)),
          contentPadding: REdgeInsets.symmetric(horizontal: 14, vertical: 3),
          leading: Icon(icon, color: const Color(0xFFA271FF), size: 23.r),
          title: Text(title, style: AppStyles.label),
          subtitle: description == null
              ? null
              : Text(description,
                  style: AppStyles.subtitle.copyWith(fontSize: 12.sp)),
          trailing: trailing ??
              (onTap == null
                  ? null
                  : const Icon(Icons.chevron_right, color: ColorsManger.grey)),
          onTap: onTap,
        ),
      ),
    );
  }
}
