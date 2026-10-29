import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:katchny/config/app_styles.dart';
import 'package:katchny/core/utils/colors_manger.dart';
import 'package:katchny/core/utils/password_validation.dart';
import 'package:katchny/core/utils/routes_manger.dart';
import 'package:katchny/core/utils/strings_manger.dart';
import 'package:katchny/core/utils/supabase_manger.dart';
import 'package:katchny/presentation/screens/widgets/auth_back_button.dart';
import 'package:katchny/presentation/screens/widgets/custom_text_field.dart';
import 'package:katchny/presentation/screens/widgets/error_dialog.dart';
import 'package:katchny/presentation/screens/widgets/password_rules.dart';
import 'package:katchny/presentation/screens/widgets/primary_button.dart';
import 'package:katchny/presentation/screens/widgets/success_dialog.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class NewPasswordScreen extends StatefulWidget {
  const NewPasswordScreen({super.key});

  @override
  State<NewPasswordScreen> createState() => _NewPasswordScreenState();
}

class _NewPasswordScreenState extends State<NewPasswordScreen> {
  late TextEditingController _passwordController;
  late TextEditingController _confirmController;
  bool _loading = false;

  bool get _passwordsMatch =>
      _passwordController.text == _confirmController.text;

  bool get _canSubmit =>
      PasswordValidation.isValid(_passwordController.text) && _passwordsMatch;

  @override
  void initState() {
    super.initState();
    _passwordController = TextEditingController();
    _confirmController = TextEditingController();
  }

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _update() async {
    FocusScope.of(context).unfocus();
    setState(() => _loading = true);
    try {
      await SupabaseManger.client.auth
          .updateUser(UserAttributes(password: _passwordController.text));
      // The recovery code signed the user in; make them log in with the new one.
      await SupabaseManger.client.auth.signOut();
      if (!mounted) return;
      await SuccessDialog.show(
        context,
        message: StringsManger.passwordChanged,
        buttonText: StringsManger.continueText,
        onPressed: () => Navigator.pushNamedAndRemoveUntil(
          context,
          RoutesManger.signIn,
          (route) => false,
        ),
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
              Text(StringsManger.setNewPassword, style: AppStyles.screenTitle),
              SizedBox(height: 8.h),
              Text(StringsManger.newPasswordDesc, style: AppStyles.subtitle),
              SizedBox(height: 24.h),
              CustomTextField(
                controller: _passwordController,
                label: StringsManger.password,
                hint: StringsManger.enterPassword,
                prefixIcon: Icons.lock_outline,
                isPassword: true,
                textInputAction: TextInputAction.next,
                onChanged: (_) => setState(() {}),
              ),
              PasswordRules(password: _passwordController.text),
              SizedBox(height: 16.h),
              CustomTextField(
                controller: _confirmController,
                label: StringsManger.confirmPassword,
                hint: StringsManger.enterPassword,
                prefixIcon: Icons.lock_outline,
                isPassword: true,
                textInputAction: TextInputAction.done,
                onChanged: (_) => setState(() {}),
              ),
              if (_confirmController.text.isNotEmpty && !_passwordsMatch)
                Padding(
                  padding: REdgeInsets.only(top: 4),
                  child: Text(StringsManger.passwordMismatch,
                      style: AppStyles.error),
                ),
              SizedBox(height: 24.h),
              PrimaryButton(
                label: StringsManger.updatePassword,
                isLoading: _loading,
                onPressed: _canSubmit ? _update : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
