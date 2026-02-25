import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'services/simulation_service.dart';
import 'services/ble_realtime_service.dart';
import 'services/auth_service.dart';
import 'services/database_service.dart';
import 'services/user_service.dart';
import 'theme/app_theme.dart';
import 'screens/splash_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/registration_screen.dart';
import 'screens/home/home_screen.dart';
import 'theme/colors.dart';
import 'services/settings_provider.dart';

import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    debugPrint("Firebase initialization failed: $e");
  }
  
  runApp(const DrTireApp());
}

class DrTireApp extends StatelessWidget {
  const DrTireApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SimulationService()),
        ChangeNotifierProvider(create: (_) => BleRealtimeService()),
        ChangeNotifierProvider(create: (_) => AuthService()),
        ChangeNotifierProvider(create: (_) => UserService()),
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
        Provider(create: (_) => DatabaseService()),
      ],
      child: Consumer<SettingsProvider>(
        builder: (context, settings, child) {
          return MaterialApp(
        title: 'Dr. Tire',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: settings.darkModeEnabled ? ThemeMode.dark : ThemeMode.light,
          home: const AuthWrapper(),
        );
      },
      ),
    );
  }
}

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  @override
  void initState() {
    super.initState();
    // Trigger scanning for demo purposes if needed, but primarily handle auth here
  }

  @override
  Widget build(BuildContext context) {
    final authService = context.watch<AuthService>();
    final user = authService.user;

    if (user == null) {
      return const LoginScreen();
    }

    // User is logged in, check for profile
    // We use a FutureBuilder to check Firestore
    return FutureBuilder<bool>(
      future: context.read<UserService>().profileExists(user.uid),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
           return const Scaffold(
             backgroundColor: DrTireColors.background,
             body: Center(child: CircularProgressIndicator(color: DrTireColors.neonGreen)),
           );
        }

        if (snapshot.hasData && snapshot.data == true) {
          // Load the profile into memory for the session
          context.read<UserService>().loadProfile(user.uid);
          return const HomeScreen(); // Or ConnectionScreen if you want that first
        } else {
          return const RegistrationScreen();
        }
      },
    );
  }
}
