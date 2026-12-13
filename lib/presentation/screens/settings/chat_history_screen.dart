import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:katchny/config/app_styles.dart';
import 'package:katchny/core/utils/chat_history_manger.dart';
import 'package:katchny/core/utils/colors_manger.dart';
import 'package:katchny/core/utils/routes_manger.dart';
import 'package:katchny/database_manger/model/chat_thread_dm.dart';
import 'package:katchny/presentation/screens/settings/settings_tile.dart';
import 'package:katchny/presentation/screens/widgets/error_dialog.dart';
import 'package:katchny/presentation/screens/widgets/primary_button.dart';

class ChatHistoryScreen extends StatefulWidget {
  const ChatHistoryScreen({super.key, required this.userId});

  final String userId;
  @override
  State<ChatHistoryScreen> createState() => _ChatHistoryScreenState();
}

class _ChatHistoryScreenState extends State<ChatHistoryScreen> {
  late Future<List<ChatThreadDm>> _history;
  bool _clearing = false;

  @override
  void initState() {
    super.initState();
    _history = ChatHistoryManger.load(widget.userId);
  }

  Future<void> _clear() async {
    setState(() => _clearing = true);
    try {
      await ChatHistoryManger.clear(widget.userId);
      if (!mounted) return;
      setState(() => _history = ChatHistoryManger.load(widget.userId));
    } catch (_) {
      if (mounted) ErrorDialog.show(context, 'Could not clear chat history.');
    } finally {
      if (mounted) setState(() => _clearing = false);
    }
  }

  Future<void> _open(ChatThreadDm thread) async {
    await Navigator.pushNamed(context, RoutesManger.chat, arguments: thread);
    if (mounted) {
      setState(() => _history = ChatHistoryManger.load(widget.userId));
    }
  }

  void _confirmClear() {
    AwesomeDialog(
      context: context,
      dialogType: DialogType.warning,
      title: 'Clear Chat History?',
      desc: 'Delete all preview conversations saved on this device.',
      btnCancelOnPress: () {},
      btnOkColor: context.palette.error,
      btnOkText: 'Clear history',
      btnOkOnPress: _clear,
    ).show();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Chat History')),
      body: FutureBuilder<List<ChatThreadDm>>(
        future: _history,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Could not load chat history.'));
          }
          final threads = snapshot.data;
          if (threads == null) {
            return const Center(child: CircularProgressIndicator());
          }
          return SafeArea(
              child: ListView(padding: REdgeInsets.all(20), children: [
            Text(
                'View previous conversations with your AI fitness coach on this device.',
                style: AppStyles.subtitle(context)),
            SizedBox(height: 14.h),
            if (threads.isEmpty)
              const SettingsTile(
                  icon: Icons.chat_bubble_outline,
                  title: 'No conversations yet',
                  subtitle: 'Your new preview chats will appear here.'),
            for (final thread in threads)
              SettingsTile(
                  icon: Icons.chat_bubble_outline,
                  title: thread.title,
                  subtitle:
                      DateFormat.yMMMd().add_jm().format(thread.updatedAt),
                  onTap: () => _open(thread)),
            if (threads.isNotEmpty)
              PrimaryButton(
                  label: 'Clear Chat History',
                  icon: Icons.delete_outline,
                  onPressed: _confirmClear,
                  isLoading: _clearing),
          ]));
        },
      ),
    );
  }
}
