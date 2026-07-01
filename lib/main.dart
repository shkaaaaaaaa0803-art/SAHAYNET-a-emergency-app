import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'screens/splash_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/login_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/confirmation_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/responder_profile_screen.dart';
import 'screens/chat_screen.dart';
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    // Already initialized — ignore
  }

  runApp(const SahayNetApp());
}

class SahayNetApp extends StatelessWidget {
  const SahayNetApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SahayNet',
      theme: ThemeData(
        primarySwatch: Colors.red,
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      initialRoute: '/splash',
      routes: {
        '/splash':              (ctx) => const SplashScreen(),
        '/onboarding':          (ctx) => const OnboardingScreen(),
        '/login':               (ctx) => const LoginScreen(),
        '/dashboard':           (ctx) => const DashboardScreen(),
        '/confirmation':        (ctx) => const ConfirmationScreen(),
        '/profile':             (ctx) => const ProfileScreen(),
        '/responder_profile':   (ctx) => const ResponderProfileScreen(),
      },
    );
  }
}