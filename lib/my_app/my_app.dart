import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:katchny/core/utils/colors_manger.dart';
import 'package:katchny/core/utils/routes_manger.dart';
import 'package:katchny/core/utils/strings_manger.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) => MaterialApp(
        title: StringsManger.appName,
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          brightness: Brightness.dark,
          scaffoldBackgroundColor: ColorsManger.background,
          cardColor: ColorsManger.card,
          colorScheme: const ColorScheme.dark(
            primary: ColorsManger.primary,
            surface: ColorsManger.card,
          ),
          textTheme: GoogleFonts.poppinsTextTheme(ThemeData.dark().textTheme),
        ),
        onGenerateRoute: RoutesManger.router,
        initialRoute: RoutesManger.splash,
        onGenerateInitialRoutes: (initialRoute) => [
          RoutesManger.router(RouteSettings(name: initialRoute))!,
        ],
      ),
    );
  }
}
