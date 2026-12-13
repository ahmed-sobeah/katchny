import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:katchny/core/utils/routes_manger.dart';
import 'package:katchny/presentation/screens/settings/settings_tile.dart';
import 'package:katchny/presentation/screens/widgets/secondary_button.dart';

class SecuritySettingsScreen extends StatelessWidget {
  const SecuritySettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Privacy & Security')),
      body: SafeArea(
          child: ListView(padding: REdgeInsets.all(16), children: [
        SettingsTile(
            icon: Icons.lock_outline,
            title: 'Change Password',
            subtitle: 'Update your account password',
            onTap: () =>
                Navigator.pushNamed(context, RoutesManger.changePassword)),
        const SettingsTile(
            icon: Icons.fingerprint,
            title: 'Biometric Login',
            subtitle: 'Unavailable in this build'),
        const SettingsTile(
            icon: Icons.devices_outlined,
            title: 'Active Sessions',
            subtitle: 'Device management is unavailable in this build'),
        SettingsTile(
            icon: Icons.shield_outlined,
            title: 'Data & Privacy',
            subtitle: 'What KATCHNY stores',
            onTap: () => Navigator.pushNamed(context, RoutesManger.privacy)),
        SettingsTile(
            icon: Icons.history,
            title: 'Chat History Control',
            subtitle: 'Manage preview conversations on this device',
            onTap: () =>
                Navigator.pushNamed(context, RoutesManger.chatHistory)),
        SettingsTile(
            icon: Icons.description_outlined,
            title: 'Terms of Service',
            onTap: () => Navigator.pushNamed(context, RoutesManger.terms)),
        SizedBox(height: 18.h),
        SecondaryButton(
          label: 'Request Account Deletion',
          onPressed: () => Navigator.pushNamed(
            context,
            RoutesManger.feedback,
            arguments: 'Account deletion',
          ),
        ),
      ])),
    );
  }
}
