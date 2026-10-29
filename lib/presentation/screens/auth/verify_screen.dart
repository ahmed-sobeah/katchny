import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:katchny/config/app_styles.dart';
import 'package:katchny/core/utils/colors_manger.dart';
import 'package:katchny/core/utils/routes_manger.dart';
import 'package:katchny/core/utils/strings_manger.dart';
import 'package:katchny/core/utils/supabase_manger.dart';
import 'package:katchny/presentation/screens/auth/verify_args.dart';
import 'package:katchny/presentation/screens/widgets/auth_back_button.dart';
import 'package:katchny/presentation/screens/widgets/error_dialog.dart';
import 'package:katchny/presentation/screens/widgets/primary_button.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class VerifyScreen extends StatefulWidget {
  const VerifyScreen({super.key, required this.args});

  final VerifyArgs args;

  @override
  State<VerifyScreen> createState() => _VerifyScreenState();
}

class _VerifyScreenState extends State<VerifyScreen> {
  // Supabase email codes are 6 digits by default (the Figma shows 5 boxes).
  static const int _otpLength = 6;
  static const int _resendSeconds = 60;

  late TextEditingController _codeController;
  Timer? _timer;
  int _secondsLeft = _resendSeconds;
  bool _hasError = false;
  bool _loading = false;

  bool get _isRecovery => widget.args.type == OtpType.recovery;

  @override
  void initState() {
    super.initState();
    _codeController = TextEditingController();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _codeController.dispose();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsLeft <= 0) {
        timer.cancel();
        return;
      }
      setState(() => _secondsLeft--);
    });
  }

  String get _timeText {
    final String minutes = (_secondsLeft ~/ 60).toString().padLeft(2, '0');
    final String seconds = (_secondsLeft % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  Future<void> _verify() async {
    FocusScope.of(context).unfocus();
    setState(() {
      _loading = true;
      _hasError = false;
    });
    try {
      await SupabaseManger.client.auth.verifyOTP(
        email: widget.args.email,
        token: _codeController.text,
        type: widget.args.type,
      );
      if (!mounted) return;
      Navigator.pushReplacementNamed(
        context,
        _isRecovery ? RoutesManger.newPassword : RoutesManger.personalInfo,
      );
    } on AuthException {
      if (!mounted) return;
      setState(() => _hasError = true);
    } catch (e) {
      if (!mounted) return;
      ErrorDialog.show(context, StringsManger.somethingWrong);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _resend() async {
    try {
      if (_isRecovery) {
        await SupabaseManger.client.auth
            .resetPasswordForEmail(widget.args.email);
      } else {
        await SupabaseManger.client.auth
            .resend(type: OtpType.signup, email: widget.args.email);
      }
      if (!mounted) return;
      _codeController.clear();
      setState(() {
        _secondsLeft = _resendSeconds;
        _hasError = false;
      });
      _startTimer();
    } on AuthException catch (e) {
      if (!mounted) return;
      ErrorDialog.show(context, e.message);
    } catch (e) {
      if (!mounted) return;
      ErrorDialog.show(context, StringsManger.somethingWrong);
    }
  }

  @override
  Widget build(BuildContext context) {
    final Color pinColor = _hasError ? ColorsManger.error : ColorsManger.primary;
    final bool canResend = _secondsLeft == 0;

    return Scaffold(
      backgroundColor: ColorsManger.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: REdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 16.h),
              const AuthBackButton(),
              SizedBox(height: 24.h),
              Text(StringsManger.checkYourEmail, style: AppStyles.screenTitle),
              SizedBox(height: 8.h),
              Text.rich(
                TextSpan(
                  style: AppStyles.subtitle,
                  children: [
                    const TextSpan(text: StringsManger.codeSentTo),
                    TextSpan(text: widget.args.email, style: AppStyles.label),
                    const TextSpan(text: '\n${StringsManger.enterCode}'),
                  ],
                ),
              ),
              SizedBox(height: 32.h),
              PinCodeTextField(
                appContext: context,
                length: _otpLength,
                controller: _codeController,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                animationType: AnimationType.fade,
                cursorColor: ColorsManger.primary,
                textStyle: AppStyles.title.copyWith(color: pinColor),
                onChanged: (value) => setState(() => _hasError = false),
                pinTheme: PinTheme(
                  shape: PinCodeFieldShape.box,
                  borderRadius: BorderRadius.circular(12.r),
                  fieldHeight: 56.h,
                  fieldWidth: 48.w,
                  borderWidth: 1,
                  activeColor: pinColor,
                  selectedColor: pinColor,
                  inactiveColor: ColorsManger.border,
                ),
              ),
              if (_hasError)
                Row(
                  children: [
                    Icon(Icons.shield_outlined,
                        color: ColorsManger.error, size: 18.r),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: Text(StringsManger.incorrectCode,
                          style: AppStyles.error),
                    ),
                  ],
                )
              else if (_secondsLeft > 0)
                Center(
                  child: Text(
                    _timeText,
                    style: AppStyles.label.copyWith(color: ColorsManger.primary),
                  ),
                ),
              SizedBox(height: 24.h),
              PrimaryButton(
                label: StringsManger.verifyCode,
                isLoading: _loading,
                onPressed:
                    _codeController.text.length == _otpLength ? _verify : null,
              ),
              SizedBox(height: 24.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(StringsManger.noCode,
                      style: AppStyles.subtitle.copyWith(fontSize: 13.sp)),
                  GestureDetector(
                    onTap: canResend ? _resend : null,
                    child: Text(
                      StringsManger.resendCode,
                      style: AppStyles.link.copyWith(
                        color: canResend
                            ? ColorsManger.primary
                            : ColorsManger.hint,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
