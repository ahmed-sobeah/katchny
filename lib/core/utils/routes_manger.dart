import 'package:katchny/presentation/screens/live_coach/live_coach_setup_screen.dart';
import 'package:katchny/database_manger/model/chat_thread_dm.dart';
import 'package:katchny/presentation/screens/settings/chat_history_screen.dart';
import 'package:katchny/presentation/screens/settings/edit_profile_screen.dart';
import 'package:katchny/presentation/screens/settings/feedback_screen.dart';
import 'package:katchny/presentation/screens/settings/legal_settings_screen.dart';
import 'package:katchny/presentation/screens/settings/notification_settings_screen.dart';
import 'package:katchny/presentation/screens/settings/password_settings_screen.dart';
import 'package:katchny/presentation/screens/settings/security_settings_screen.dart';
import 'package:katchny/presentation/screens/settings/support_screen.dart';
import 'package:katchny/presentation/screens/workouts/workouts_screen.dart';
import 'package:katchny/presentation/screens/booking/bookings_screen.dart';
import 'package:katchny/presentation/screens/coaches/coaches_screen.dart';
import 'package:katchny/database_manger/model/sport_dm.dart';
import 'package:katchny/database_manger/model/coach_dm.dart';
import 'package:katchny/presentation/screens/discovery/sport_details_screen.dart';
import 'package:katchny/presentation/screens/coaches/coach_details_screen.dart';
import 'package:katchny/presentation/screens/coaches/coach_application_screen.dart';
import 'package:katchny/presentation/screens/chat/chat_screen.dart';
import 'package:katchny/presentation/screens/home/account_home_screen.dart';
import 'package:flutter/material.dart';
import 'package:katchny/database_manger/model/user_dm.dart';
import 'package:katchny/presentation/screens/auth/forgot_password_screen.dart';
import 'package:katchny/presentation/screens/auth/personal_info_screen.dart';
import 'package:katchny/presentation/screens/auth/sign_in_screen.dart';
import 'package:katchny/presentation/screens/auth/sign_up_screen.dart';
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
  static const String personalInfo = '/personal-info';
  static const String terms = '/terms';
  static const String privacy = '/privacy';
  static const String editProfile = '/settings/profile';
  static const String security = '/settings/security';
  static const String changePassword = '/settings/password';
  static const String notificationSettings = '/settings/notifications';
  static const String chatHistory = '/settings/chat-history';
  static const String support = '/settings/support';
  static const String feedback = '/settings/feedback';
  static const String workoutHistory = '/settings/workouts';
  static const String sportDetails = '/sports/details';
  static const String myBookings = '/bookings';
  static const String findCoaches = '/coaches/find';
  static const String coachDetails = '/coaches/details';
  static const String coachApplication = '/coaches/apply';
  static const String liveCoach = '/ai/live-coach';
  static const String chat = '/chat';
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
          builder: (context) => const OnboardingScreen(),
        );
      case signIn:
        return MaterialPageRoute(builder: (context) => const SignInScreen());
      case signUp:
        return MaterialPageRoute(builder: (context) => const SignUpScreen());
      case forgotPassword:
        return MaterialPageRoute(
          builder: (context) => const ForgotPasswordScreen(),
        );
      case verify:
        return MaterialPageRoute(builder: (context) => const VerifyScreen());
      case sportDetails:
        final sport = settings.arguments;
        if (sport is SportDm && UserDm.currentUser != null) {
          return MaterialPageRoute(
              builder: (context) => SportDetailsScreen(sport: sport));
        }
        return MaterialPageRoute(builder: (context) => const SplashScreen());
      case myBookings:
        final profile = UserDm.currentUser;
        if (profile != null) {
          return MaterialPageRoute(
              builder: (context) => BookingsScreen(userId: profile.id));
        }
        return MaterialPageRoute(builder: (context) => const SplashScreen());
      case findCoaches:
        final sportName = settings.arguments;
        if (sportName is String && UserDm.currentUser != null) {
          return MaterialPageRoute(
            builder: (context) => Scaffold(
              appBar: AppBar(title: Text('$sportName Coaches')),
              body: SafeArea(child: CoachesScreen(initialSport: sportName)),
            ),
          );
        }
        return MaterialPageRoute(builder: (context) => const SplashScreen());
      case coachDetails:
        final coach = settings.arguments;
        if (coach is CoachDm && UserDm.currentUser != null) {
          return MaterialPageRoute(
              builder: (context) => CoachDetailsScreen(coach: coach));
        }
        return MaterialPageRoute(builder: (context) => const SplashScreen());
      case privacy:
      case terms:
        return MaterialPageRoute(
          builder: (context) =>
              LegalSettingsScreen(isPrivacy: settings.name == privacy),
        );
      case editProfile:
        final profile = UserDm.currentUser;
        return MaterialPageRoute<bool>(
          settings: settings,
          builder: (context) => profile == null
              ? const SplashScreen()
              : EditProfileScreen(profile: profile),
        );
      case security:
      case changePassword:
      case notificationSettings:
      case chatHistory:
      case support:
      case feedback:
      case workoutHistory:
        final profile = UserDm.currentUser;
        if (profile == null) {
          return MaterialPageRoute(builder: (context) => const SplashScreen());
        }
        final page = switch (settings.name) {
          security => const SecuritySettingsScreen(),
          changePassword => const PasswordSettingsScreen(),
          notificationSettings =>
            NotificationSettingsScreen(userId: profile.id),
          chatHistory => ChatHistoryScreen(userId: profile.id),
          support => const SupportScreen(),
          feedback => FeedbackScreen(
              userId: profile.id,
              initialTopic: settings.arguments is String
                  ? settings.arguments as String
                  : null),
          _ => Scaffold(
              appBar: AppBar(title: const Text('Workout History')),
              body: SafeArea(
                  child: WorkoutsScreen(userId: profile.id, historyOnly: true)),
            ),
        };
        return MaterialPageRoute(builder: (context) => page);
      case liveCoach:
        return MaterialPageRoute(
          builder: (context) => const LiveCoachSetupScreen(),
        );
      case chat:
        final profile = UserDm.currentUser;
        if (profile != null) {
          final thread = settings.arguments;
          return MaterialPageRoute(
            builder: (context) => ChatScreen(
                userId: profile.id,
                thread: thread is ChatThreadDm ? thread : null),
          );
        }
        return MaterialPageRoute(builder: (context) => const SplashScreen());
      case coachApplication:
        final profile = UserDm.currentUser;
        if (profile != null && !profile.isCoach && !profile.isAdmin) {
          return MaterialPageRoute(
              builder: (context) => CoachApplicationScreen(profile: profile));
        }
        return MaterialPageRoute(builder: (context) => const SplashScreen());
      case home:
      case coachHome:
      case adminHome:
        final user = UserDm.currentUser;
        if (user == null || homeFor(user) != settings.name) {
          return MaterialPageRoute(builder: (context) => const SplashScreen());
        }
        return MaterialPageRoute(
          builder: (context) => const AccountHomeScreen(),
        );
      case personalInfo:
        return MaterialPageRoute(
          builder: (context) => const PersonalInfoScreen(),
        );
      default:
        // Screens that are not built yet land here instead of crashing.
        return MaterialPageRoute(
          builder: (context) => PlaceholderScreen(title: settings.name ?? ''),
        );
    }
  }
}
