import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:katchny/config/app_styles.dart';
import 'package:katchny/core/utils/colors_manger.dart';
import 'package:katchny/core/utils/routes_manger.dart';
import 'package:katchny/presentation/screens/settings/settings_tile.dart';
import 'package:katchny/presentation/screens/widgets/error_dialog.dart';

class SupportScreen extends StatelessWidget {
  const SupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Contact Support')),
      body: SafeArea(
          child: ListView(padding: REdgeInsets.all(20), children: [
        Text('Need help with KATCHNY?', style: AppStyles.subtitle(context)),
        SizedBox(height: 22.h),
        CircleAvatar(
          radius: 42.r,
          backgroundColor: context.palette.card,
          child: Icon(Icons.headset_mic_outlined,
              color: context.palette.primary, size: 35.r),
        ),
        SizedBox(height: 22.h),
        SettingsTile(
            icon: Icons.send_outlined,
            title: 'Send Feedback',
            subtitle: 'Report a problem or share an idea',
            onTap: () => Navigator.pushNamed(context, RoutesManger.feedback)),
        SettingsTile(
            icon: Icons.person_remove_outlined,
            title: 'Account deletion',
            subtitle: 'Submit an account removal request',
            onTap: () => Navigator.pushNamed(context, RoutesManger.feedback,
                arguments: 'Account deletion')),
        SettingsTile(
            icon: Icons.help_outline,
            title: 'Help Center',
            subtitle: 'Sign-in, verification and bookings',
            onTap: () => ErrorDialog.showInfo(context, 'Help Center',
                'Use the link in the newest verification email, then tap I verified my email. Find your confirmed sessions from Home under My bookings.')),
      ])),
    );
  }
}
