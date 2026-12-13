import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:katchny/config/app_styles.dart';
import 'package:katchny/core/utils/colors_manger.dart';
import 'package:katchny/core/utils/password_validation.dart';
import 'package:katchny/core/utils/strings_manger.dart';

class PasswordRules extends StatelessWidget {
  const PasswordRules({super.key, required this.password});

  final String password;

  Widget _rule(BuildContext context, String text, bool satisfied) {
    return Padding(
      padding: REdgeInsets.only(top: 4),
      child: Text(
        '• $text',
        style: AppStyles.error(context).copyWith(
          color: satisfied ? context.palette.success : context.palette.error,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _rule(context, StringsManger.ruleLength,
            PasswordValidation.hasMinLength(password)),
        _rule(context, StringsManger.ruleSpecial,
            PasswordValidation.hasSpecialChar(password)),
      ],
    );
  }
}
