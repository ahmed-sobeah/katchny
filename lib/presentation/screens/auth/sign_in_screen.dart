import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:katchny/config/app_styles.dart';
import 'package:katchny/core/utils/colors_manger.dart';
import 'package:katchny/core/utils/email_validation.dart';
import 'package:katchny/core/utils/routes_manger.dart';
import 'package:katchny/core/utils/strings_manger.dart';
import 'package:katchny/core/utils/supabase_manger.dart';
import 'package:katchny/database_manger/model/user_dm.dart';
import 'package:katchny/presentation/screens/auth/verify_args.dart';
import 'package:katchny/presentation/screens/widgets/custom_text_field.dart';
import 'package:katchny/presentation/screens/widgets/error_dialog.dart';
import 'package:katchny/presentation/screens/widgets/primary_button.dart';
import 'package:katchny/presentation/screens/widgets/secondary_button.dart';
import 'package:katchny/presentation/screens/widgets/social_login_row.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  late TextEditingController _emailController;
  late TextEditingController _passwordController;
  bool _loading = false;

  bool get _canSubmit =>
      EmailValidation.isValid(_emailController.text) &&
      _passwordController.text.isNotEmpty;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController();
    _passwordController = TextEditingController();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<UserDm> readFromSupabase(String id) async {
    final data = await SupabaseManger.client
        .from(UserDm.tableName)
        .select()
        .eq('id', id)
        .single();
    return UserDm.fromJson(data);
  }

  Future<void> _signIn() async {
    FocusScope.of(context).unfocus();
    setState(() => _loading = true);
    final String email = _emailController.text.trim();
    try {
      final response = await SupabaseManger.client.auth.signInWithPassword(
        email: email,
        password: _passwordController.text,
      );
      UserDm.currentUser = await readFromSupabase(response.user!.id);
      if (!mounted) return;
      Navigator.pushNamedAndRemoveUntil(
        context,
        RoutesManger.homeFor(UserDm.currentUser!),
        (route) => false,
      );
    } on AuthException catch (e) {
      if (!mounted) return;
      if (e.code == 'email_not_confirmed' ||
          e.message.toLowerCase().contains('not confirmed')) {
        await SupabaseManger.client.auth
            .resend(type: OtpType.signup, email: email);
        if (!mounted) return;
        Navigator.pushNamed(
          context,
          RoutesManger.verify,
          arguments: VerifyArgs(email: email, type: OtpType.signup),
        );
      } else {
        ErrorDialog.show(context, e.message);
      }
    } on PostgrestException {
      if (!mounted) return;
      ErrorDialog.show(context, StringsManger.profileNotFound);
    } catch (e) {
      if (!mounted) return;
      ErrorDialog.show(context, StringsManger.somethingWrong);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _comingSoon() {
    ErrorDialog.showInfo(
        context, StringsManger.comingSoon, StringsManger.socialSoon);
  }

  Widget _buildDivider() {
    return Row(
      children: [
        const Expanded(child: Divider(color: ColorsManger.border)),
        Padding(
          padding: REdgeInsets.symmetric(horizontal: 12),
          child: Text(StringsManger.or, style: AppStyles.subtitle),
        ),
        const Expanded(child: Divider(color: ColorsManger.border)),
      ],
    );
  }

  Widget _buildLegal() {
    return Wrap(
      alignment: WrapAlignment.center,
      children: [
        Text(StringsManger.agreePrefix,
            textAlign: TextAlign.center, style: AppStyles.subtitle),
        GestureDetector(
          onTap: () => Navigator.pushNamed(context, RoutesManger.terms),
          child: Text(StringsManger.termsOfService, style: AppStyles.link),
        ),
        Text(StringsManger.and, style: AppStyles.subtitle),
        GestureDetector(
          onTap: () => Navigator.pushNamed(context, RoutesManger.privacy),
          child: Text(StringsManger.privacyPolicy, style: AppStyles.link),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorsManger.background,
      body: SafeArea(
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: REdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 40.h),
              Text(StringsManger.signIn, style: AppStyles.screenTitle),
              SizedBox(height: 4.h),
              Row(
                children: [
                  Text(StringsManger.newUser, style: AppStyles.subtitle),
                  GestureDetector(
                    onTap: () =>
                        Navigator.pushNamed(context, RoutesManger.signUp),
                    child: Text(StringsManger.createAnAccount,
                        style: AppStyles.label),
                  ),
                ],
              ),
              SizedBox(height: 24.h),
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
                textInputAction: TextInputAction.done,
                onChanged: (_) => setState(() {}),
              ),
              SizedBox(height: 8.h),
              Align(
                alignment: Alignment.centerRight,
                child: GestureDetector(
                  onTap: () =>
                      Navigator.pushNamed(context, RoutesManger.forgotPassword),
                  child: Text(StringsManger.forgotPassword,
                      style: AppStyles.link),
                ),
              ),
              SizedBox(height: 24.h),
              PrimaryButton(
                label: StringsManger.signIn,
                isLoading: _loading,
                onPressed: _canSubmit ? _signIn : null,
              ),
              SizedBox(height: 12.h),
              SecondaryButton(
                label: StringsManger.createNewAccount,
                onPressed: () =>
                    Navigator.pushNamed(context, RoutesManger.signUp),
              ),
              SizedBox(height: 24.h),
              _buildDivider(),
              SizedBox(height: 24.h),
              Center(
                child: Text(StringsManger.joinSocial, style: AppStyles.subtitle),
              ),
              SizedBox(height: 16.h),
              SocialLoginRow(
                onFacebook: _comingSoon,
                onGoogle: _comingSoon,
                onApple: _comingSoon,
              ),
              SizedBox(height: 32.h),
              _buildLegal(),
              SizedBox(height: 24.h),
            ],
          ),
        ),
      ),
    );
  }
}
