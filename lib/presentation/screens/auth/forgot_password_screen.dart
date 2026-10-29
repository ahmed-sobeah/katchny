import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:katchny/config/app_styles.dart';
import 'package:katchny/core/utils/colors_manger.dart';
import 'package:katchny/core/utils/email_validation.dart';
import 'package:katchny/core/utils/routes_manger.dart';
import 'package:katchny/core/utils/strings_manger.dart';
import 'package:katchny/core/utils/supabase_manger.dart';
import 'package:katchny/presentation/screens/auth/verify_args.dart';
import 'package:katchny/presentation/screens/widgets/auth_back_button.dart';
import 'package:katchny/presentation/screens/widgets/custom_text_field.dart';
import 'package:katchny/presentation/screens/widgets/error_dialog.dart';
import 'package:katchny/presentation/screens/widgets/primary_button.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  late TextEditingController _emailController;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController();
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _reset() async {
    FocusScope.of(context).unfocus();
    setState(() => _loading = true);
    final String email = _emailController.text.trim();
    try {
      await SupabaseManger.client.auth.resetPasswordForEmail(email);
      if (!mounted) return;
      Navigator.pushNamed(
        context,
        RoutesManger.verify,
        arguments: VerifyArgs(email: email, type: OtpType.recovery),
      );
    } on AuthException catch (e) {
      if (!mounted) return;
      ErrorDialog.show(context, e.message);
    } catch (e) {
      if (!mounted) return;
      ErrorDialog.show(context, StringsManger.somethingWrong);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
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
              Text(StringsManger.forgotPassword, style: AppStyles.screenTitle),
              SizedBox(height: 8.h),
              Text(StringsManger.forgotDesc, style: AppStyles.subtitle),
              SizedBox(height: 32.h),
              CustomTextField(
                controller: _emailController,
                label: StringsManger.email,
                hint: StringsManger.enterEmail,
                prefixIcon: Icons.mail_outline,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.done,
                onChanged: (_) => setState(() {}),
              ),
              SizedBox(height: 24.h),
              PrimaryButton(
                label: StringsManger.resetPassword,
                isLoading: _loading,
                onPressed:
                    EmailValidation.isValid(_emailController.text) ? _reset : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
