import 'package:flutter/material.dart';

// Values are estimated from the exported PNGs. Replace with the exact hex
// codes from Figma Dev Mode if they differ.
class ColorsManger {
  static const Color primary = Color(0xFF5A0FFF);
  static const Color background = Color(0xFF0A0D14);
  static const Color card = Color(0xFF131823);
  static const Color field = Color(0xFF141A25);
  static const Color border = Color(0xFF2A3550);
  static const Color black = Color(0xFF000000);
  static const Color white = Color(0xFFFFFFFF);
  static const Color grey = Color(0xFF9AA3B5);
  static const Color hint = Color(0xFF6B7385);
  static const Color faded = Color(0xFF3A4152);
  static const Color disabled = Color(0xFF0D1017);
  static const Color error = Color(0xFFE04440);
  static const Color success = Color(0xFF3DD16F);
  static const Color warning = Color(0xFFF5A623);
}

/// Semantic colors shared by both appearances. White on solid buttons and
/// photography stays white in either theme.
class AppPalette {
  const AppPalette({
    required this.primary,
    required this.background,
    required this.card,
    required this.field,
    required this.border,
    required this.grey,
    required this.hint,
    required this.faded,
    required this.disabled,
    required this.error,
    required this.success,
    required this.warning,
    required this.text,
    required this.accent,
  });

  final Color primary;
  final Color background;
  final Color card;
  final Color field;
  final Color border;
  final Color grey;
  final Color hint;
  final Color faded;
  final Color disabled;
  final Color error;
  final Color success;
  final Color warning;
  final Color text;
  final Color accent;

  static const dark = AppPalette(
    primary: Color(0xFF5A0FFF),
    background: Color(0xFF0A0D14),
    card: Color(0xFF131823),
    field: Color(0xFF141A25),
    border: Color(0xFF2A3550),
    grey: Color(0xFF9AA3B5),
    hint: Color(0xFF6B7385),
    faded: Color(0xFF3A4152),
    disabled: Color(0xFF0D1017),
    error: Color(0xFFE04440),
    success: Color(0xFF3DD16F),
    warning: Color(0xFFF5A623),
    text: Color(0xFFFFFFFF),
    accent: Color(0xFFAE86FF),
  );

  static const light = AppPalette(
    primary: Color(0xFF530DF2),
    background: Color(0xFFF7F8FC),
    card: Color(0xFFFFFFFF),
    field: Color(0xFFFFFFFF),
    border: Color(0xFFE9EAF0),
    grey: Color(0xFF555B66),
    hint: Color(0xFF656B76),
    faded: Color(0xFFCBCED9),
    disabled: Color(0xFFE9EAF0),
    error: Color(0xFFA9302D),
    success: Color(0xFF247C3C),
    warning: Color(0xFF9C5E03),
    text: Color(0xFF171923),
    accent: Color(0xFF530DF2),
  );
}

extension AppPaletteContext on BuildContext {
  AppPalette get palette => Theme.of(this).brightness == Brightness.dark
      ? AppPalette.dark
      : AppPalette.light;
}
