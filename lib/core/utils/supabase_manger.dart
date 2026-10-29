import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseManger {
  // Project Settings > API in the Supabase dashboard.
  static const String url = 'YOUR_SUPABASE_URL';
  static const String anonKey = 'YOUR_SUPABASE_ANON_KEY';

  static SupabaseClient get client => Supabase.instance.client;
}
