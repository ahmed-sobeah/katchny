import 'package:flutter/material.dart';
import 'package:katchny/database_manger/model/user_dm.dart';
import 'package:katchny/presentation/screens/auth/forgot_password_screen.dart';
import 'package:katchny/presentation/screens/auth/new_password_screen.dart';
import 'package:katchny/presentation/screens/auth/personal_info_screen.dart';
import 'package:katchny/presentation/screens/auth/sign_in_screen.dart';
import 'package:katchny/presentation/screens/auth/sign_up_screen.dart';
import 'package:katchny/presentation/screens/auth/verify_args.dart';
import 'package:katchny/presentation/screens/auth/verify_screen.dart';
import 'package:katchny/presentation/screens/onboarding/onboarding_screen.dart';
import 'package:katchny/presentation/screens/splash/splash_screen.dart';
import 'package:katchny/presentation/screens/widgets/placeholder_screen.dart';

class RoutesManger {
  static const String splash = '/splash';
  static const String onboarding = '/onboarding';
  static const String signIn = '/sign-in';
  static const String signUp = '/sign-up';
  static const String forgotPassword = '/forgot-password';
  static const String verify = '/verify';
  static const String newPassword = '/new-password';
  static const String personalInfo = '/personal-info';
  static const String terms = '/terms';
  static const String privacy = '/privacy';
  static const String home = '/home';
  static const String coachHome = '/coach-home';
  static const String adminHome = '/admin-home';

  static String homeFor(UserDm user) {
    if (user.isAdmin) return adminHome;
    if (user.isCoach) return coachHome;
    return home;
  }

  static Route? router(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return MaterialPageRoute(builder: (context) => const SplashScreen());
      case onboarding:
        return MaterialPageRoute(
            builder: (context) => const OnboardingScreen());
      case signIn:
        return MaterialPageRoute(builder: (context) => const SignInScreen());
      case signUp:
        return MaterialPageRoute(builder: (context) => const SignUpScreen());
      case forgotPassword:
        return MaterialPageRoute(
            builder: (context) => const ForgotPasswordScreen());
      case verify:
        {
          final args = settings.arguments as VerifyArgs;
          return MaterialPageRoute(
              builder: (context) => VerifyScreen(args: args));
        }
      case newPassword:
        return MaterialPageRoute(
            builder: (context) => const NewPasswordScreen());
      case personalInfo:
        return MaterialPageRoute(
            builder: (context) => const PersonalInfoScreen());
      default:
        // Screens that are not built yet land here instead of crashing.
        return MaterialPageRoute(
            builder: (context) => PlaceholderScreen(title: settings.name ?? ''));
    }
  }
}
