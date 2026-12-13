import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:katchny/config/app_styles.dart';
import 'package:katchny/presentation/screens/widgets/detail_panel.dart';
import 'package:katchny/presentation/screens/widgets/primary_button.dart';

class LegalSettingsScreen extends StatelessWidget {
  const LegalSettingsScreen({super.key, required this.isPrivacy});
  final bool isPrivacy;

  @override
  Widget build(BuildContext context) {
    final title = isPrivacy ? 'Privacy Policy' : 'Terms of Service';
    final sections = isPrivacy
        ? const [
            (
              'Account and profile data',
              'KATCHNY uses Firebase for sign-in and to store your profile, bookings, and workout logs. Profile photos and feedback attachments use Firebase Storage.'
            ),
            (
              'Fitness preferences',
              'Age, activity level, and any fitness measurements you enter are associated with your account.'
            ),
            (
              'Chat preview and notifications',
              'Preview conversations and notification preferences are stored on this device. Preview chats use a fixed reply.'
            ),
            (
              'Account controls',
              'Update your profile in Settings, clear local conversations in Chat History, or request deletion through Contact Us.'
            ),
          ]
        : const [
            (
              'Use of KATCHNY',
              'KATCHNY is a graduation project for sports discovery and coaching. Use the app responsibly and provide accurate account information.'
            ),
            (
              'Account security',
              'Keep your sign-in details private and contact the team through Settings if you need account help.'
            ),
            (
              'Coaches and bookings',
              'Demo profiles are fictional. Availability and booking details for real coaches are shown in the app.'
            ),
            (
              'Fitness guidance',
              'Exercise information is educational. Choose activities appropriate to your experience and follow the instructions of your coach or facility.'
            ),
          ];

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
          child: ListView(padding: REdgeInsets.all(20), children: [
        Center(
            child: Icon(
                isPrivacy
                    ? Icons.verified_user_outlined
                    : Icons.description_outlined,
                size: 46.r)),
        SizedBox(height: 10.h),
        Text('Graduation project draft',
            textAlign: TextAlign.center, style: AppStyles.subtitle(context)),
        SizedBox(height: 18.h),
        for (final (heading, text) in sections)
          Padding(
            padding: REdgeInsets.only(bottom: 10),
            child: DetailPanel(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text(heading, style: AppStyles.label(context)),
                  SizedBox(height: 5.h),
                  Text(text, style: AppStyles.subtitle(context)),
                ])),
          ),
        SizedBox(height: 10.h),
        PrimaryButton(
            label: isPrivacy ? 'I Understand' : 'Done',
            onPressed: () => Navigator.pop(context)),
      ])),
    );
  }
}
