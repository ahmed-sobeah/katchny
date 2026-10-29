import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:katchny/core/utils/assets_manger.dart';
import 'package:katchny/core/utils/colors_manger.dart';
import 'package:katchny/core/utils/routes_manger.dart';
import 'package:katchny/core/utils/strings_manger.dart';
import 'package:katchny/core/utils/supabase_manger.dart';
import 'package:katchny/database_manger/model/user_dm.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  late Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(seconds: 2), _navigate);
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  Future<UserDm> readFromSupabase(String id) async {
    final data = await SupabaseManger.client
        .from(UserDm.tableName)
        .select()
        .eq('id', id)
        .single();
    return UserDm.fromJson(data);
  }

  Future<void> _navigate() async {
    final session = SupabaseManger.client.auth.currentSession;
    if (session == null) {
      final prefs = await SharedPreferences.getInstance();
      if (!mounted) return;
      final bool seen = prefs.getBool(StringsManger.onboardingSeenKey) ?? false;
      Navigator.pushReplacementNamed(
        context,
        seen ? RoutesManger.signIn : RoutesManger.onboarding,
      );
      return;
    }
    try {
      UserDm.currentUser = await readFromSupabase(session.user.id);
      if (!mounted) return;
      Navigator.pushReplacementNamed(
        context,
        RoutesManger.homeFor(UserDm.currentUser!),
      );
    } catch (e) {
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, RoutesManger.signIn);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorsManger.background,
      body: Center(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 1200),
          curve: Curves.easeOutCubic,
          builder: (context, value, child) => Opacity(
            opacity: value,
            child: Transform.scale(scale: 0.7 + 0.3 * value, child: child),
          ),
          child: Image.asset(AssetsManger.logo, width: 240.w),
        ),
      ),
    );
  }
}
