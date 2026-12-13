import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:katchny/config/app_styles.dart';
import 'package:katchny/core/utils/colors_manger.dart';

class GenderCard extends StatelessWidget {
  const GenderCard({
    super.key,
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 96.h,
        decoration: BoxDecoration(
          color:
              selected ? context.palette.primary : context.palette.background,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: selected ? context.palette.primary : context.palette.border,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon,
                size: 32.r,
                color: selected ? ColorsManger.white : context.palette.grey),
            SizedBox(height: 8.h),
            Text(
              label,
              style: AppStyles.label(context).copyWith(
                color: selected ? ColorsManger.white : context.palette.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
