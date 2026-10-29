import 'package:supabase_flutter/supabase_flutter.dart';

/// Arguments for [RoutesManger.verify]. Use OtpType.signup after sign up and
/// OtpType.recovery after "Forgot Password".
class VerifyArgs {
  final String email;
  final OtpType type;

  const VerifyArgs({required this.email, required this.type});
}
