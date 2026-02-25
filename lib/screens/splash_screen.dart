import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'home/home_screen.dart';
import '../theme/colors.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // Simulate initialization and navigate
    Future.delayed(const Duration(seconds: 3), () {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const HomeScreen()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DrTireColors.background,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Logo / Icon
            const Icon(
              Icons.tire_repair, // Placeholder for "Dr. Tire" logo
              size: 100,
              color: DrTireColors.safeGreen,
            )
            .animate()
            .fade(duration: 800.ms)
            .scale(delay: 200.ms, curve: Curves.easeOutBack),
            
            const SizedBox(height: 20),
            
            // Title
            Text(
              "Dr. Tire",
              style: GoogleFonts.outfit(
                fontSize: 48,
                fontWeight: FontWeight.bold,
                color: DrTireColors.textPrimary,
                letterSpacing: 2.0,
              ),
            ).animate().fadeIn(delay: 500.ms).moveY(begin: 20, end: 0),

            const SizedBox(height: 10),

            // Tagline
            Text(
              "Your Tire's Health, Doctor Approved",
              style: GoogleFonts.outfit(
                fontSize: 16,
                color: DrTireColors.textSecondary,
              ),
            ).animate().fadeIn(delay: 1000.ms),

            const SizedBox(height: 50),

            // Loading Indicator
            const CircularProgressIndicator(
              color: DrTireColors.safeGreen,
              strokeWidth: 2,
            ).animate().fadeIn(delay: 1500.ms),
          ],
        ),
      ),
    );
  }
}
