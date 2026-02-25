import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:dr_tire/services/auth_service.dart';
import 'package:dr_tire/theme/colors.dart';
import 'package:dr_tire/widgets/glass_card.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:flutter_animate/flutter_animate.dart';

import 'registration_screen.dart';
import '../home/home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _otpController = TextEditingController();
  bool _showOtp = false;
  String? _verificationId;
  bool _isLoading = false;

  void _loginWithGoogle() async {
    setState(() => _isLoading = true);
    final user = await context.read<AuthService>().signInWithGoogle();
    setState(() => _isLoading = false);
    
    // Navigation logic handled by main.dart or here
    // For now, let's rely on AuthService state, but we might need manual checks for registration
  }

  void _verifyPhone() async {
    if (_phoneController.text.length < 10) return;
    setState(() => _isLoading = true);

    await context.read<AuthService>().verifyPhoneNumber(
      "+91${_phoneController.text}", // Hardcoded country code for now
      onCodeSent: (verId, token) {
        setState(() {
          _verificationId = verId;
          _showOtp = true;
          _isLoading = false;
        });
      },
      onVerificationFailed: (e) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Failed: ${e.message}")));
      },
      onVerificationCompleted: (cred) async {
        // Auto-signin (mostly Android)
        await context.read<AuthService>().signInWithSmsCode(cred.verificationId ?? '', cred.smsCode ?? '');
      },
      onCodeAutoRetrievalTimeout: (id) {},
    );
  }

  void _verifyOtp() async {
     if (_verificationId == null) return;
     setState(() => _isLoading = true);
     final user = await context.read<AuthService>().signInWithSmsCode(_verificationId!, _otpController.text);
     setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DrTireColors.background,
      body: Stack(
        children: [
           // Background
           Positioned(
                top: -100, left: -50,
                child: Container(
                  width: 300, height: 300,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(colors: [DrTireColors.neonGreen.withOpacity(0.15), Colors.transparent]),
                  ),
                ).animate(onPlay: (c) => c.repeat(reverse: true)).scale(begin: const Offset(1,1), end: const Offset(1.2,1.2), duration: 8.seconds),
            ),

            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Icon(Icons.tire_repair, size: 80, color: DrTireColors.neonGreen),
                    const SizedBox(height: 16),
                    Text("Dr. Tire", textAlign: TextAlign.center, style: GoogleFonts.outfit(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white)),
                    const SizedBox(height: 8),
                    Text("Smart Monitoring System", textAlign: TextAlign.center, style: GoogleFonts.outfit(fontSize: 16, color: DrTireColors.textSecondary)),
                    
                    const SizedBox(height: 48),

                    GlassCard(
                      child: Column(
                        children: [
                           Text(_showOtp ? "Enter OTP" : "Welcome Back", style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                           const SizedBox(height: 8),
                           if (!_showOtp)
                             const Text("Login to monitor your tires", style: TextStyle(color: DrTireColors.textSecondary, fontSize: 14)),
                           const SizedBox(height: 24),
                           
                           if (!_showOtp)
                             TextField(
                               controller: _phoneController,
                               keyboardType: TextInputType.phone,
                               style: const TextStyle(color: Colors.white),
                               decoration: InputDecoration(
                                 hintText: "Mobile Number",
                                 hintStyle: const TextStyle(color: DrTireColors.textMuted),
                                 prefixIcon: const Icon(Icons.phone_android, color: DrTireColors.safeGreen),
                                 prefixText: "+91 ",
                                 prefixStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                 filled: true,
                                 fillColor: Colors.white.withOpacity(0.05),
                                 border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                                 focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: DrTireColors.safeGreen)),
                               ),
                             )
                           else 
                             TextField(
                               controller: _otpController,
                               keyboardType: TextInputType.number,
                               style: const TextStyle(color: Colors.white, fontSize: 18, letterSpacing: 2),
                               textAlign: TextAlign.center,
                               decoration: InputDecoration(
                                 hintText: "Enter 6-digit OTP",
                                 hintStyle: const TextStyle(color: DrTireColors.textMuted, fontSize: 14, letterSpacing: 0),
                                 filled: true,
                                 fillColor: Colors.white.withOpacity(0.05),
                                 border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                                 focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: DrTireColors.safeGreen)),
                               ),
                             ),

                           const SizedBox(height: 24),

                           SizedBox(
                             width: double.infinity,
                             child: ElevatedButton(
                               onPressed: _isLoading ? null : (_showOtp ? _verifyOtp : _verifyPhone),
                               style: ElevatedButton.styleFrom(
                                 backgroundColor: DrTireColors.safeGreen,
                                 foregroundColor: Colors.black,
                                 padding: const EdgeInsets.symmetric(vertical: 16),
                                 shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                 elevation: 0
                               ),
                               child: _isLoading 
                                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black)) 
                                    : Text(_showOtp ? "Verify & Login" : "Continue", style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                             ),
                           ),
                           
                           if (_showOtp)
                             TextButton(
                               onPressed: () => setState(() => _showOtp = false),
                               child: const Text("Change Number", style: TextStyle(color: DrTireColors.textSecondary)),
                             ),

                           // Only show these options in the main login screen, NOT during OTP
                           if (!_showOtp) ...[
                             const SizedBox(height: 24),
                             const Row(children: [Expanded(child: Divider(color: Colors.white12)), Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: Text("OR", style: TextStyle(color: Colors.white38))), Expanded(child: Divider(color: Colors.white12))]),
                             const SizedBox(height: 24),

                             SizedBox(
                               width: double.infinity,
                               child: OutlinedButton.icon(
                                 onPressed: _loginWithGoogle,
                                 icon: const FaIcon(FontAwesomeIcons.google, color: Colors.white),
                                 label: const Text("Continue with Google"),
                                 style: OutlinedButton.styleFrom(
                                   foregroundColor: Colors.white,
                                   padding: const EdgeInsets.symmetric(vertical: 16),
                                   side: BorderSide(color: Colors.white.withOpacity(0.2)),
                                   shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                 ),
                               ),
                             ),
                             
                             const SizedBox(height: 20),
                             Row(
                               mainAxisAlignment: MainAxisAlignment.center,
                               children: [
                                 const Text("New User? ", style: TextStyle(color: DrTireColors.textSecondary)),
                                 GestureDetector(
                                   onTap: () {
                                     // Focus the phone field or just indicate it's the same flow
                                     if (!_showOtp) FocusScope.of(context).requestFocus(FocusNode()); 
                                     ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Just verify your number to create an account!")));
                                   },
                                   child: const Text("Create Account", style: TextStyle(color: DrTireColors.neonGreen, fontWeight: FontWeight.bold)),
                                 )
                               ],
                             )
                           ]
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      )
    );
  }
}
