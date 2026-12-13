import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:katchny/config/theme_preference.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('Night Mode defaults to dark and persists the selected appearance',
      () async {
    SharedPreferences.setMockInitialValues({});
    final preference = ThemePreference();
    addTearDown(preference.dispose);

    await preference.load();
    expect(preference.value, ThemeMode.dark);
    preference.setNightMode(false);
    expect(preference.value, ThemeMode.light);
    await Future<void>.delayed(Duration.zero);

    final reopened = ThemePreference();
    addTearDown(reopened.dispose);
    await reopened.load();
    expect(reopened.value, ThemeMode.light);

    reopened.setNightMode(true);
    expect(reopened.value, ThemeMode.dark);
    await Future<void>.delayed(Duration.zero);
    final verification = ThemePreference();
    addTearDown(verification.dispose);
    await verification.load();
    expect(verification.value, ThemeMode.dark);
  });
}
