import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'firebase_options.dart';
import 'package:provider/provider.dart';
import 'services/auth_service.dart';
import 'services/language_provider.dart';
import 'services/notification_service.dart';
import 'services/tts_service.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'screens/battery_optimization_screen.dart';
import 'screens/language_selection_screen.dart';
import 'screens/onboarding_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Initialize Services
  await NotificationService().init();
  await TtsService().init();
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthService()),
        ChangeNotifierProvider(create: (_) => LanguageProvider()),
      ],
      child: MaterialApp(
        title: 'Neha',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF009688),
            primary: const Color(0xFF009688),
          ),
          appBarTheme: const AppBarTheme(
            centerTitle: true,
            backgroundColor: Color(0xFF009688),
            foregroundColor: Colors.white,
          ),
        ),
        home: const StartupWrapper(),
        routes: {
          '/home': (context) => const HomeScreen(),
          '/battery': (context) => const BatteryOptimizationScreen(),
        },
      ),
    );
  }
}

class StartupWrapper extends StatelessWidget {
  const StartupWrapper({super.key});

  Future<Map<String, bool>> _getStartupFlags() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'languageSet': prefs.containsKey('language_code'),
      'onboardingComplete': prefs.getBool('onboarding_complete') ?? false,
    };
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, bool>>(
      future: _getStartupFlags(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }

        final flags = snapshot.data!;
        
        if (!flags['languageSet']!) {
          return const LanguageSelectionScreen();
        }
        
        if (!flags['onboardingComplete']!) {
          return const OnboardingScreen();
        }

        return const AuthWrapper();
      },
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);
    
    return StreamBuilder(
      stream: authService.authStateChanges,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        
        if (snapshot.hasData) {
          return const HomeScreen();
        } else {
          authService.signInAnonymously();
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
      },
    );
  }
}
