import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:katchny/config/app_styles.dart';
import 'package:katchny/core/utils/colors_manger.dart';
import 'package:katchny/database_manger/model/chat_message_dm.dart';
import 'package:katchny/presentation/screens/chat/katchny_chat_mark.dart';
import 'package:katchny/presentation/screens/widgets/detail_panel.dart';

class ChatMessageBubble extends StatelessWidget {
  const ChatMessageBubble({super.key, required this.message});

  final ChatMessageDm message;

  @override
  Widget build(BuildContext context) {
    if (message.role == 'user') {
      return LayoutBuilder(builder: (context, constraints) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Container(
              constraints:
                  BoxConstraints(maxWidth: constraints.maxWidth * 0.84),
              padding: REdgeInsets.symmetric(horizontal: 16, vertical: 13),
              decoration: BoxDecoration(
                color: context.palette.primary,
                borderRadius: BorderRadius.circular(17.r),
              ),
              child: Text(message.text,
                  style: AppStyles.body(context)
                      .copyWith(color: ColorsManger.white)),
            ),
            SizedBox(height: 5.h),
            Text(
              'You · ${DateFormat.jm().format(message.createdAt.toLocal())}',
              style: AppStyles.subtitle(context).copyWith(fontSize: 10.sp),
            ),
          ],
        );
      });
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            CircleAvatar(
              radius: 15.r,
              backgroundColor: ColorsManger.black,
              child: KatchnyChatMark(width: 27.w),
            ),
            SizedBox(width: 8.w),
            Text('Katchny AI coach', style: AppStyles.label(context)),
          ],
        ),
        SizedBox(height: 10.h),
        DetailPanel(child: Text(message.text, style: AppStyles.body(context))),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: message.text));
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Reply copied')),
              );
            },
            icon: Icon(Icons.copy_outlined, size: 15.r),
            label: Text('Copy',
                style: AppStyles.label(context).copyWith(fontSize: 11.sp)),
          ),
        ),
      ],
    );
  }
}
