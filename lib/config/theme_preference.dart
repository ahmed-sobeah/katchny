import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemePreference extends ValueNotifier<ThemeMode> {
  ThemePreference() : super(ThemeMode.dark);

  static const _key = 'appearance.nightMode';
  bool _changed = false;
  Future<void> _pendingWrite = Future<void>.value();

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (!_changed) {
        value = prefs.getBool(_key) == false ? ThemeMode.light : ThemeMode.dark;
      }
    } on Exception {
      // Use the default appearance when preferences are unavailable.
    }
  }

  void setNightMode(bool enabled) {
    _changed = true;
    value = enabled ? ThemeMode.dark : ThemeMode.light;
    _pendingWrite = _pendingWrite.then((_) async {
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool(_key, enabled);
      } on Exception {
        // The selected appearance still applies for this launch.
      }
    });
  }

  @override
  void dispose() {
    _changed = true;
    super.dispose();
  }
}

class ThemePreferenceScope extends InheritedWidget {
  const ThemePreferenceScope({
    super.key,
    required this.preference,
    required super.child,
  });

  final ThemePreference preference;

  static ThemePreference? maybeOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<ThemePreferenceScope>()
      ?.preference;

  @override
  bool updateShouldNotify(ThemePreferenceScope oldWidget) =>
      preference != oldWidget.preference;
}
