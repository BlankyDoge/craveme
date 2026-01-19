import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'screens/auth/auth_wrapper.dart';
import 'theme/app_theme.dart';
import 'providers/favorites_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  await FirebaseAppCheck.instance.activate(
    // Gunakan Play Integrity untuk Android
    androidProvider: AndroidProvider.playIntegrity,
    // Gunakan Device Check untuk iOS (AppleProvider.deviceCheck)
    // Gunakan reCAPTCHA v3 untuk Web (WebProvider.reCaptchaV3)
  );

  runApp(const CraveMeApp());
}

class CraveMeApp extends StatelessWidget {
  const CraveMeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => FavoritesProvider(),
      child: MaterialApp(
        title: 'CraveMe',
        debugShowCheckedModeBanner: false,
        home: const AuthWrapper(),
        theme: AppTheme.lightTheme,
      ),
    );
  }
}
