import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:katchny/config/app_styles.dart';
import 'package:katchny/config/theme_preference.dart';
import 'package:katchny/core/utils/colors_manger.dart';
import 'package:katchny/core/utils/routes_manger.dart';
import 'package:katchny/database_manger/model/user_dm.dart';
import 'package:katchny/presentation/screens/settings/settings_avatar.dart';
import 'package:katchny/presentation/screens/settings/settings_tile.dart';
import 'package:katchny/presentation/screens/widgets/danger_button.dart';
import 'package:katchny/presentation/screens/widgets/error_dialog.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.profile,
    required this.onProfileChanged,
    required this.onSignOut,
    required this.signingOut,
  });

  final UserDm profile;
  final VoidCallback onProfileChanged;
  final VoidCallback onSignOut;
  final bool signingOut;

  Future<void> _edit(BuildContext context) async {
    final saved =
        await Navigator.pushNamed<bool>(context, RoutesManger.editProfile);
    if (!context.mounted || saved != true) return;
    onProfileChanged();
  }

  void _confirmSignOut(BuildContext context) {
    AwesomeDialog(
      context: context,
      dialogType: DialogType.warning,
      headerAnimationLoop: false,
      dialogBackgroundColor: context.palette.card,
      title: 'Log out',
      desc: 'Are you sure you want to log out of your account?',
      btnCancelText: 'Cancel',
      btnCancelColor: context.palette.border,
      btnCancelOnPress: () {},
      btnOkText: 'Log out',
      btnOkColor: context.palette.error,
      btnOkOnPress: onSignOut,
    ).show();
  }

  @override
  Widget build(BuildContext context) {
    final appearance = ThemePreferenceScope.maybeOf(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ListView(
      padding: REdgeInsets.fromLTRB(16, 14, 16, 24),
      children: [
        Center(
            child: SettingsAvatar(
                profile: profile, onPhotoTap: () => _edit(context))),
        SizedBox(height: 10.h),
        Text(profile.fullName,
            textAlign: TextAlign.center, style: AppStyles.title(context)),
        Text(profile.email,
            textAlign: TextAlign.center, style: AppStyles.subtitle(context)),
        SizedBox(height: 24.h),
        SettingsTile(
            icon: Icons.person_outline,
            title: 'Profile & Account',
            onTap: () => _edit(context)),
        SettingsTile(
            icon: Icons.key_outlined,
            title: 'Security & Privacy',
            onTap: () => Navigator.pushNamed(context, RoutesManger.security)),
        SettingsTile(
            icon: Icons.payments_outlined,
            title: 'Payments',
            onTap: () => ErrorDialog.showInfo(context, 'Payments',
                'In-app payments are unavailable in this build.')),
        SettingsTile(
            icon: Icons.notifications_outlined,
            title: 'Notifications',
            onTap: () => Navigator.pushNamed(
                context, RoutesManger.notificationSettings)),
        SettingsTile(
            icon: Icons.history,
            title: 'Workout History',
            onTap: () =>
                Navigator.pushNamed(context, RoutesManger.workoutHistory)),
        SettingsTile(
            icon: Icons.translate, title: 'Language', subtitle: 'English'),
        SettingsTile(
          icon: isDark ? Icons.dark_mode_outlined : Icons.light_mode_outlined,
          title: 'Night Mode',
          onTap: appearance == null
              ? null
              : () => appearance.setNightMode(!isDark),
          trailing: Switch(
            value: isDark,
            onChanged: appearance?.setNightMode,
          ),
        ),
        SettingsTile(
            icon: Icons.headset_mic_outlined,
            title: 'Contact Us',
            onTap: () => Navigator.pushNamed(context, RoutesManger.support)),
        SizedBox(height: 16.h),
        DangerButton(
            label: signingOut ? 'Logging out...' : 'Log out',
            onPressed: signingOut ? null : () => _confirmSignOut(context)),
      ],
    );
  }
}
