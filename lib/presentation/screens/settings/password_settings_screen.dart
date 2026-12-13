import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:katchny/config/app_styles.dart';
import 'package:katchny/core/utils/password_validation.dart';
import 'package:katchny/presentation/screens/widgets/custom_text_field.dart';
import 'package:katchny/presentation/screens/widgets/error_dialog.dart';
import 'package:katchny/presentation/screens/widgets/primary_button.dart';

class PasswordSettingsScreen extends StatefulWidget {
  const PasswordSettingsScreen({super.key});
  @override
  State<PasswordSettingsScreen> createState() => _PasswordSettingsScreenState();
}

class _PasswordSettingsScreenState extends State<PasswordSettingsScreen> {
  late final TextEditingController _current;
  late final TextEditingController _password;
  late final TextEditingController _confirm;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _current = TextEditingController();
    _password = TextEditingController();
    _confirm = TextEditingController();
  }

  @override
  void dispose() {
    _current.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _update() async {
    final user = FirebaseAuth.instance.currentUser;
    final email = user?.email;
    final current = _current.text;
    final password = _password.text;
    if (user == null || email == null) return;
    if (current.isEmpty ||
        password == current ||
        !PasswordValidation.isValid(password) ||
        password != _confirm.text) {
      ErrorDialog.show(context,
          'Enter your current password and matching new passwords that meet the requirements.');
      return;
    }
    setState(() => _saving = true);
    try {
      await user.reauthenticateWithCredential(
          EmailAuthProvider.credential(email: email, password: current));
      await user.updatePassword(password);
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Password updated.')));
    } on FirebaseAuthException catch (error) {
      if (!mounted) return;
      final message = switch (error.code) {
        'wrong-password' ||
        'invalid-credential' =>
          'The current password is incorrect.',
        _ => error.message ?? 'Could not update your password.',
      };
      ErrorDialog.show(context, message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Change Password')),
      body: SafeArea(
          child: ListView(
        padding: REdgeInsets.all(16),
        children: [
          Text('Set a New Password', style: AppStyles.screenTitle(context)),
          SizedBox(height: 8.h),
          Text('Choose a password that differs from your current password.',
              style: AppStyles.subtitle(context)),
          SizedBox(height: 22.h),
          CustomTextField(
              controller: _current,
              label: 'Current Password',
              hint: 'Enter your current password',
              prefixIcon: Icons.lock_outline,
              isPassword: true),
          SizedBox(height: 14.h),
          CustomTextField(
              controller: _password,
              label: 'New Password',
              hint: 'Enter a new password',
              prefixIcon: Icons.lock_outline,
              isPassword: true),
          SizedBox(height: 8.h),
          Text('At least 8 characters and one special character.',
              style: AppStyles.subtitle(context)),
          SizedBox(height: 14.h),
          CustomTextField(
              controller: _confirm,
              label: 'Confirm Password',
              hint: 'Re-enter your new password',
              prefixIcon: Icons.lock_outline,
              isPassword: true),
          SizedBox(height: 24.h),
          PrimaryButton(
              label: 'Update Password', onPressed: _update, isLoading: _saving),
        ],
      )),
    );
  }
}
