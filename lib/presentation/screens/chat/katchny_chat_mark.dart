import 'package:flutter/material.dart';
import 'package:katchny/core/utils/assets_manger.dart';

class KatchnyChatMark extends StatelessWidget {
  const KatchnyChatMark({super.key, required this.width});

  final double width;

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: Align(
        alignment: Alignment.topCenter,
        widthFactor: 1,
        heightFactor: 0.66,
        child: Image.asset(
          AssetsManger.logo,
          width: width,
          fit: BoxFit.contain,
          excludeFromSemantics: true,
        ),
      ),
    );
  }
}
