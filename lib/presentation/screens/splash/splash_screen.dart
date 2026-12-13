import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:katchny/core/utils/assets_manger.dart';
import 'package:katchny/core/utils/colors_manger.dart';
import 'package:katchny/core/utils/routes_manger.dart';
import 'package:katchny/core/utils/strings_manger.dart';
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

  Future<void> _navigate() async {
    final session = FirebaseAuth.instance.currentUser;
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
      await session.reload();
      final user = FirebaseAuth.instance.currentUser;
      if (!mounted) return;
      if (user == null) {
        Navigator.pushReplacementNamed(context, RoutesManger.signIn);
        return;
      }
      if (!user.emailVerified) {
        Navigator.pushReplacementNamed(context, RoutesManger.verify);
        return;
      }
      await user.getIdToken(true);
      final ref = FirebaseFirestore.instance
          .collection(UserDm.collectionName)
          .doc(user.uid);
      UserDm.currentUser = await FirebaseFirestore.instance.runTransaction((
        transaction,
      ) async {
        final snapshot = await transaction.get(ref);
        final data = snapshot.data();
        if (data != null) return UserDm.fromFireStore(data);
        final names = (user.displayName ?? '').split(' ');
        final profile = UserDm(
          id: user.uid,
          email: user.email ?? '',
          firstName: names.first,
          lastName: names.skip(1).join(' '),
        );
        transaction.set(ref, profile.toFireStore());
        return profile;
      });
      if (!mounted) return;
      Navigator.pushNamedAndRemoveUntil(
        context,
        UserDm.currentUser!.needsPersonalInfo
            ? RoutesManger.personalInfo
            : RoutesManger.homeFor(UserDm.currentUser!),
        (_) => false,
      );
    } on FirebaseException {
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, RoutesManger.signIn);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.palette.background,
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
