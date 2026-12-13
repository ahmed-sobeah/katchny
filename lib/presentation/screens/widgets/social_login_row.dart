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

  Widget _item(BuildContext context, String asset, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Container(
        width: 44.r,
        height: 44.r,
        padding: REdgeInsets.all(11),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: context.palette.field,
          border: Border.all(color: context.palette.border),
        ),
        child: Image.asset(asset,
            color: asset == AssetsManger.apple ? context.palette.text : null),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _item(context, AssetsManger.facebook, onFacebook),
        SizedBox(width: 16.w),
        _item(context, AssetsManger.google, onGoogle),
        SizedBox(width: 16.w),
        _item(context, AssetsManger.apple, onApple),
      ],
    );
  }
}
