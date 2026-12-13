import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:katchny/config/app_styles.dart';
import 'package:katchny/core/utils/colors_manger.dart';
import 'package:katchny/core/utils/routes_manger.dart';
import 'package:katchny/core/utils/strings_manger.dart';
import 'package:katchny/presentation/screens/widgets/error_dialog.dart';
import 'package:katchny/presentation/screens/widgets/primary_button.dart';
import 'package:katchny/presentation/screens/widgets/secondary_button.dart';

enum _VerificationAction { send, check }

class VerifyScreen extends StatefulWidget {
  const VerifyScreen({super.key});

  @override
  State<VerifyScreen> createState() => _VerifyScreenState();
}

class _VerifyScreenState extends State<VerifyScreen> {
  _VerificationAction? _working;
  bool _sent = false;

  Future<void> _verify(_VerificationAction action) async {
    if (_working != null) return;
    final auth = FirebaseAuth.instance;
    final user = auth.currentUser;
    if (user == null) {
      _goToSignIn();
      return;
    }

    setState(() => _working = action);
    try {
      if (action == _VerificationAction.send) {
        await user.sendEmailVerification();
        if (!mounted) return;
        setState(() => _sent = true);
        return;
      }

      await user.reload();
      if (!mounted) return;
      if (auth.currentUser?.emailVerified == true) {
        Navigator.pushReplacementNamed(context, RoutesManger.splash);
      } else {
        ErrorDialog.showInfo(
          context,
          StringsManger.verifyEmailTitle,
          StringsManger.verificationEmailPending,
        );
      }
    } on FirebaseAuthException catch (error) {
      if (!mounted) return;
      final message = error.code == 'too-many-requests'
          ? StringsManger.verificationSendLimit
          : error.message ?? StringsManger.somethingWrong;
      ErrorDialog.show(context, message);
    } finally {
      if (mounted) setState(() => _working = null);
    }
  }

  void _goToSignIn() {
    Navigator.pushReplacementNamed(context, RoutesManger.signIn);
  }

  @override
  Widget build(BuildContext context) {
    final email = FirebaseAuth.instance.currentUser?.email;
    final busy = _working != null;
    return Scaffold(
      backgroundColor: context.palette.background,
      body: SafeArea(
        child: ListView(
          padding: REdgeInsets.all(20),
          children: [
            SizedBox(height: 38.h),
            Center(
              child: CircleAvatar(
                radius: 35.r,
                backgroundColor: context.palette.card,
                child: Icon(Icons.mark_email_unread_outlined,
                    color: context.palette.primary, size: 32.r),
              ),
            ),
            SizedBox(height: 18.h),
            Text(StringsManger.verifyEmailTitle,
                textAlign: TextAlign.center,
                style: AppStyles.screenTitle(context)),
            SizedBox(height: 8.h),
            if (email != null && email.isNotEmpty) ...[
              Text(email,
                  textAlign: TextAlign.center, style: AppStyles.label(context)),
              SizedBox(height: 8.h),
            ],
            Text(
              _sent
                  ? StringsManger.verifyEmailSentPrompt
                  : StringsManger.verifyEmailPrompt,
              textAlign: TextAlign.center,
              style: AppStyles.subtitle(context),
            ),
            SizedBox(height: 26.h),
            if (_sent) ...[
              PrimaryButton(
                label: StringsManger.verifiedEmailAction,
                isLoading: _working == _VerificationAction.check,
                onPressed:
                    busy ? null : () => _verify(_VerificationAction.check),
              ),
              SizedBox(height: 10.h),
              TextButton(
                onPressed:
                    busy ? null : () => _verify(_VerificationAction.send),
                child: _working == _VerificationAction.send
                    ? SizedBox.square(
                        dimension: 18.r,
                        child: const CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text(StringsManger.resendVerificationEmail),
              ),
            ] else ...[
              PrimaryButton(
                label: StringsManger.sendVerificationEmail,
                isLoading: _working == _VerificationAction.send,
                onPressed:
                    busy ? null : () => _verify(_VerificationAction.send),
              ),
              SizedBox(height: 12.h),
              SecondaryButton(
                label: StringsManger.verifiedEmailAction,
                onPressed:
                    busy ? null : () => _verify(_VerificationAction.check),
              ),
              if (_working == _VerificationAction.check)
                const LinearProgressIndicator(),
            ],
            SizedBox(height: 8.h),
            TextButton(
              onPressed: busy ? null : _goToSignIn,
              child: const Text(StringsManger.backToSignIn),
            ),
          ],
        ),
      ),
    );
  }
}
