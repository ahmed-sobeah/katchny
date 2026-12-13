import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:katchny/firebase_options.dart';
import 'package:katchny/my_app/startup_app.dart';

Future<FirebaseApp> _initializeFirebase() async {
  return Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
}

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(StartupApp(initialization: _initializeFirebase()));
}
