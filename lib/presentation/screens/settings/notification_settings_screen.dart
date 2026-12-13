import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:katchny/config/app_styles.dart';
import 'package:katchny/presentation/screens/settings/settings_tile.dart';
import 'package:katchny/presentation/screens/widgets/error_dialog.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key, required this.userId});
  final String userId;

  @override
  State<NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState
    extends State<NotificationSettingsScreen> {
  late final Future<SharedPreferences> _preferences;
  bool _saving = false;
  static const _types = [
    ('workouts', 'Workout Reminders', Icons.event_outlined, true),
    ('progress', 'Progress Updates', Icons.trending_up, true),
    ('nutrition', 'Nutrition Tips', Icons.restaurant_outlined, false),
    ('chat', 'AI Coach Messages', Icons.chat_bubble_outline, true),
    ('promotions', 'Promotions', Icons.card_giftcard, false),
  ];

  @override
  void initState() {
    super.initState();
    _preferences = SharedPreferences.getInstance();
  }

  String _key(String type) => 'notifications.${widget.userId}.$type';

  Future<void> _update(SharedPreferences prefs, String type, bool value) async {
    setState(() => _saving = true);
    try {
      if (!await prefs.setBool(_key(type), value)) {
        if (mounted) {
          ErrorDialog.show(context, 'Could not save your preference.');
        }
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: FutureBuilder<SharedPreferences>(
        future: _preferences,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Could not load preferences.'));
          }
          final prefs = snapshot.data;
          if (prefs == null) {
            return const Center(child: CircularProgressIndicator());
          }
          final enabled = prefs.getBool(_key('push')) ?? false;
          return SafeArea(
              child: ListView(padding: REdgeInsets.all(16), children: [
            SettingsTile(
                icon: Icons.notifications_outlined,
                title: 'Push Notifications',
                subtitle: 'Save your notification preferences',
                trailing: Switch(
                    value: enabled,
                    onChanged: _saving
                        ? null
                        : (value) => _update(prefs, 'push', value))),
            Text('Notification types', style: AppStyles.label(context)),
            SizedBox(height: 10.h),
            for (final (key, title, icon, fallback) in _types)
              SettingsTile(
                  icon: icon,
                  title: title,
                  trailing: Switch(
                      value: prefs.getBool(_key(key)) ?? fallback,
                      onChanged: !enabled || _saving
                          ? null
                          : (value) => _update(prefs, key, value))),
            SizedBox(height: 12.h),
            Text(
                'Preferences are saved on this device. Push delivery is unavailable in this build.',
                style: AppStyles.subtitle(context),
                textAlign: TextAlign.center),
          ]));
        },
      ),
    );
  }
}
