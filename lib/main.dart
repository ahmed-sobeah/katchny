import 'package:flutter/material.dart';
import 'package:katchny/core/utils/supabase_manger.dart';
import 'package:katchny/my_app/my_app.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: SupabaseManger.url,
    anonKey: SupabaseManger.anonKey,
  );
  runApp(const MyApp());
}
