import 'package:katchny/database_manger/model/user_dm.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:katchny/config/app_styles.dart';
import 'package:katchny/core/utils/colors_manger.dart';
import 'package:katchny/core/utils/email_validation.dart';
import 'package:katchny/core/utils/password_validation.dart';
import 'package:katchny/core/utils/routes_manger.dart';
import 'package:katchny/core/utils/strings_manger.dart';
import 'package:katchny/presentation/screens/widgets/auth_back_button.dart';
import 'package:katchny/presentation/screens/widgets/custom_text_field.dart';
import 'package:katchny/presentation/screens/widgets/error_dialog.dart';
import 'package:katchny/presentation/screens/widgets/password_rules.dart';
import 'package:katchny/presentation/screens/widgets/primary_button.dart';
import 'package:katchny/presentation/screens/widgets/social_login_row.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  late TextEditingController _firstNameController;
  late TextEditingController _lastNameController;
  late TextEditingController _emailController;
  late TextEditingController _passwordController;
  late TextEditingController _confirmController;
  bool _loading = false;

  bool get _passwordsMatch =>
      _passwordController.text == _confirmController.text;

  bool get _canSubmit =>
      _firstNameController.text.trim().isNotEmpty &&
      _lastNameController.text.trim().isNotEmpty &&
      EmailValidation.isValid(_emailController.text) &&
      PasswordValidation.isValid(_passwordController.text) &&
      _passwordsMatch;

  @override
  void initState() {
    super.initState();
    _firstNameController = TextEditingController();
    _lastNameController = TextEditingController();
    _emailController = TextEditingController();
    _passwordController = TextEditingController();
    _confirmController = TextEditingController();
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _signUp() async {
    FocusScope.of(context).unfocus();
    setState(() => _loading = true);
    final String email = _emailController.text.trim();
    try {
      final firstName = _firstNameController.text.trim();
      final lastName = _lastNameController.text.trim();
      final credential =
          await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email,
        password: _passwordController.text,
      );
      final user = credential.user!;
      await user.updateDisplayName('$firstName $lastName');
      final profile = UserDm(
        id: user.uid,
        firstName: firstName,
        lastName: lastName,
        email: email,
      );
      await FirebaseFirestore.instance
          .collection(UserDm.collectionName)
          .doc(user.uid)
          .set(profile.toFireStore());
      if (!mounted) return;
      Navigator.pushNamedAndRemoveUntil(
        context,
        RoutesManger.verify,
        (_) => false,
      );
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      ErrorDialog.show(context, e.message ?? StringsManger.somethingWrong);
    } catch (e) {
      if (!mounted) return;
      ErrorDialog.show(context, StringsManger.somethingWrong);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _comingSoon() {
    ErrorDialog.showInfo(
      context,
      StringsManger.comingSoon,
      StringsManger.socialSoon,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.palette.background,
      body: SafeArea(
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: REdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 16.h),
              const AuthBackButton(),
              SizedBox(height: 16.h),
              Text(
                StringsManger.createYourAccount,
                style: AppStyles.screenTitle(context),
              ),
              SizedBox(height: 24.h),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: CustomTextField(
                      controller: _firstNameController,
                      label: StringsManger.firstName,
                      hint: StringsManger.egFirstName,
                      textInputAction: TextInputAction.next,
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  SizedBox(width: 16.w),
                  Expanded(
                    child: CustomTextField(
                      controller: _lastNameController,
                      label: StringsManger.lastName,
                      hint: StringsManger.egLastName,
                      textInputAction: TextInputAction.next,
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 16.h),
              CustomTextField(
                controller: _emailController,
                label: StringsManger.email,
                hint: StringsManger.enterEmail,
                prefixIcon: Icons.mail_outline,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                onChanged: (_) => setState(() {}),
              ),
              SizedBox(height: 16.h),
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
                  child: Text(
                    StringsManger.passwordMismatch,
                    style: AppStyles.error(context),
                  ),
                ),
              SizedBox(height: 24.h),
              PrimaryButton(
                label: StringsManger.createAccount,
                isLoading: _loading,
                onPressed: _canSubmit ? _signUp : null,
              ),
              SizedBox(height: 24.h),
              Center(
                child: Text(
                  StringsManger.joinSocial,
                  style: AppStyles.subtitle(context),
                ),
              ),
              SizedBox(height: 16.h),
              SocialLoginRow(
                onFacebook: _comingSoon,
                onGoogle: _comingSoon,
                onApple: _comingSoon,
              ),
              SizedBox(height: 24.h),
            ],
          ),
        ),
      ),
    );
  }
}
