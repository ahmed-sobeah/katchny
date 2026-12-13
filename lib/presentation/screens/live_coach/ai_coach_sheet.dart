import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:katchny/config/app_styles.dart';
import 'package:katchny/core/utils/colors_manger.dart';
import 'package:katchny/core/utils/routes_manger.dart';
import 'package:katchny/presentation/screens/chat/katchny_chat_mark.dart';
import 'package:katchny/presentation/screens/widgets/detail_panel.dart';

class AiCoachSheet extends StatelessWidget {
  const AiCoachSheet({super.key});

  static Future<void> open(BuildContext context) async {
    final route = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: context.palette.background,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (context) => const AiCoachSheet(),
    );
    if (route != null && context.mounted) Navigator.pushNamed(context, route);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: REdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(children: [
              KatchnyChatMark(width: 45.w),
              SizedBox(width: 8.w),
              Text('Katchny AI coach', style: AppStyles.screenTitle(context)),
            ]),
            SizedBox(height: 7.h),
            Text('What would you like help with?',
                style: AppStyles.subtitle(context)),
            SizedBox(height: 20.h),
            _option(
                context,
                Icons.chat_bubble_outline,
                'Chat with Katchny AI coach',
                'Ask about workouts and fitness.',
                RoutesManger.chat),
            SizedBox(height: 12.h),
            _option(
                context,
                Icons.videocam_outlined,
                'Live Form Check',
                'Get ready for a camera-guided session.',
                RoutesManger.liveCoach),
          ],
        ),
      ),
    );
  }

  Widget _option(BuildContext context, IconData icon, String title,
      String description, String route) {
    return DetailPanel(
      padding: EdgeInsets.zero,
      child: Material(
          color: Colors.transparent,
          child: ListTile(
            contentPadding: REdgeInsets.symmetric(horizontal: 14, vertical: 8),
            leading: Icon(icon, color: context.palette.accent, size: 24.r),
            title: Text(title, style: AppStyles.label(context)),
            subtitle: Text(description, style: AppStyles.subtitle(context)),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.pop(context, route),
          )),
    );
  }
}
