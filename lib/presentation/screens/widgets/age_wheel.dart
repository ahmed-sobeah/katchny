import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:katchny/config/app_styles.dart';
import 'package:katchny/core/utils/colors_manger.dart';

/// Horizontal snapping age picker (rotated ListWheelScrollView).
class AgeWheel extends StatefulWidget {
  const AgeWheel({
    super.key,
    required this.age,
    required this.onChanged,
    this.minAge = 16,
    this.maxAge = 80,
  });

  final int age;
  final int minAge;
  final int maxAge;
  final ValueChanged<int> onChanged;

  @override
  State<AgeWheel> createState() => _AgeWheelState();
}

class _AgeWheelState extends State<AgeWheel> {
  late FixedExtentScrollController _controller;

  @override
  void initState() {
    super.initState();
    _controller =
        FixedExtentScrollController(initialItem: widget.age - widget.minAge);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  TextStyle _styleFor(int distance) {
    switch (distance) {
      case 0:
        return AppStyles.title(context)
            .copyWith(color: context.palette.primary, fontSize: 24.sp);
      case 1:
        return AppStyles.body(context).copyWith(fontSize: 16.sp);
      default:
        return AppStyles.body(context)
            .copyWith(fontSize: 13.sp, color: context.palette.faded);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 48.h,
      child: RotatedBox(
        quarterTurns: 3,
        child: ListWheelScrollView.useDelegate(
          controller: _controller,
          itemExtent: 56.w,
          diameterRatio: 3,
          perspective: 0.003,
          physics: const FixedExtentScrollPhysics(),
          onSelectedItemChanged: (index) =>
              widget.onChanged(widget.minAge + index),
          childDelegate: ListWheelChildBuilderDelegate(
            childCount: widget.maxAge - widget.minAge + 1,
            builder: (context, index) {
              final int age = widget.minAge + index;
              return RotatedBox(
                quarterTurns: 1,
                child: Center(
                  child: Text(
                    '$age',
                    style: _styleFor((age - widget.age).abs()),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
