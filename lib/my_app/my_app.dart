import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:katchny/config/theme_preference.dart';
import 'package:katchny/core/utils/colors_manger.dart';
import 'package:katchny/core/utils/routes_manger.dart';
import 'package:katchny/core/utils/strings_manger.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key, required this.preference});

  final ThemePreference preference;

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) => ThemePreferenceScope(
        preference: preference,
        child: ValueListenableBuilder<ThemeMode>(
          valueListenable: preference,
          builder: (context, mode, child) => MaterialApp(
            title: StringsManger.appName,
            debugShowCheckedModeBanner: false,
            themeMode: mode,
            theme: _lightTheme,
            darkTheme: _darkTheme,
            onGenerateRoute: RoutesManger.router,
            initialRoute: RoutesManger.splash,
            onGenerateInitialRoutes: (initialRoute) => [
              RoutesManger.router(RouteSettings(name: initialRoute))!,
            ],
          ),
        ),
      ),
    );
  }
}

final _darkTheme = ThemeData(
  brightness: Brightness.dark,
  scaffoldBackgroundColor: AppPalette.dark.background,
  cardColor: AppPalette.dark.card,
  colorScheme: const ColorScheme.dark(
    primary: ColorsManger.primary,
    onPrimary: ColorsManger.white,
    surface: ColorsManger.card,
  ),
  textTheme: GoogleFonts.poppinsTextTheme(ThemeData.dark().textTheme),
);

final _lightTheme = _buildLightTheme();

ThemeData _buildLightTheme() {
  const colors = AppPalette.light;
  const scheme = ColorScheme.light(
    primary: Color(0xFF530DF2),
    onPrimary: ColorsManger.white,
    secondary: Color(0xFF530DF2),
    onSecondary: ColorsManger.white,
    surface: Color(0xFFFFFFFF),
    onSurface: Color(0xFF171923),
    onSurfaceVariant: Color(0xFF555B66),
    outline: Color(0xFFE9EAF0),
    error: Color(0xFFA9302D),
  );
  final base = ThemeData.light();
  final border = OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: BorderSide(color: colors.border),
  );
  return base.copyWith(
    colorScheme: scheme,
    scaffoldBackgroundColor: colors.background,
    cardColor: colors.card,
    textTheme: GoogleFonts.poppinsTextTheme(base.textTheme.apply(
      bodyColor: colors.text,
      displayColor: colors.text,
    )),
    appBarTheme: AppBarTheme(
      backgroundColor: colors.background,
      foregroundColor: colors.text,
      surfaceTintColor: Colors.transparent,
      systemOverlayStyle: SystemUiOverlayStyle.dark,
    ),
    dialogTheme: DialogThemeData(backgroundColor: colors.card),
    bottomSheetTheme: BottomSheetThemeData(backgroundColor: colors.card),
    inputDecorationTheme: InputDecorationThemeData(
      fillColor: colors.field,
      filled: true,
      border: border,
      enabledBorder: border,
      focusedBorder:
          border.copyWith(borderSide: BorderSide(color: colors.primary)),
    ),
    navigationBarTheme: NavigationBarThemeData(
      labelTextStyle: WidgetStateProperty.resolveWith((states) => TextStyle(
            color: states.contains(WidgetState.selected)
                ? colors.primary
                : colors.grey,
          )),
      surfaceTintColor: Colors.transparent,
      iconTheme: WidgetStateProperty.resolveWith((states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? colors.primary
                : colors.grey,
          )),
    ),
    dividerColor: colors.border,
  );
}
