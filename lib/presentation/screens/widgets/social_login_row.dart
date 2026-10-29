import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:katchny/core/utils/assets_manger.dart';
import 'package:katchny/core/utils/colors_manger.dart';

class SocialLoginRow extends StatelessWidget {
  const SocialLoginRow({
    super.key,
    required this.onFacebook,
    required this.onGoogle,
    required this.onApple,
  });

  final VoidCallback onFacebook;
  final VoidCallback onGoogle;
  final VoidCallback onApple;

  Widget _item(String asset, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Container(
        width: 44.r,
        height: 44.r,
        padding: REdgeInsets.all(11),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: ColorsManger.field,
          border: Border.all(color: ColorsManger.border),
        ),
        child: Image.asset(asset),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _item(AssetsManger.facebook, onFacebook),
        SizedBox(width: 16.w),
        _item(AssetsManger.google, onGoogle),
        SizedBox(width: 16.w),
        _item(AssetsManger.apple, onApple),
      ],
    );
  }
}
