import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

import 'firebase_options.dart';
import 'screens/auth/auth_wrapper.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const CraveMeApp());
}

class CraveMeApp extends StatelessWidget {
  const CraveMeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CraveMe',
      debugShowCheckedModeBanner: false,

      home: const AuthWrapper(),

      theme: AppTheme.lightTheme,
    );
  }
}
