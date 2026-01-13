// File: lib/main.dart
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'screens/login_screen.dart'; // Import màn hình đăng nhập
import 'screens/kiosk_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Study Lock',
      theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: true),
      // LOGIC: Web -> Kiosk (Con), Android -> Login (Phụ huynh)
      home: kIsWeb ? const KioskScreen() : const LoginScreen(),
    );
  }
}