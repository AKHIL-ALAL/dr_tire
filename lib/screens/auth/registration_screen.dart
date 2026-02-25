import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'dart:typed_data';

import 'package:dr_tire/services/auth_service.dart';
import 'package:dr_tire/services/user_service.dart';
import 'package:dr_tire/models/user_profile.dart';
import 'package:dr_tire/theme/colors.dart';
import 'package:dr_tire/widgets/glass_card.dart';
import 'package:dr_tire/screens/home/home_screen.dart';

class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({super.key});

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  
  // Controllers
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _emergencyController = TextEditingController();
  final _bikeModelController = TextEditingController();
  final _tireBrandController = TextEditingController();
  
  DateTime? _warrantyStart;
  DateTime? _warrantyEnd;
  
  // File Upload
  XFile? _selectedFile;
  Uint8List? _fileBytes; // For Web Preview
  String? _fileName;

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthService>().user;
    if (user != null) {
      _nameController.text = user.displayName ?? '';
      _emailController.text = user.email ?? '';
    }
  }

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    // Allow both camera and gallery? Let's default to gallery for docs
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    
    if (image != null) {
        final bytes = await image.readAsBytes();
        setState(() {
            _selectedFile = image;
            _fileBytes = bytes;
            _fileName = image.name;
        });
    }
  }

  void _submitProfile() async {
    if (!_formKey.currentState!.validate()) return;
    if (_warrantyStart == null || _warrantyEnd == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please select Warranty Start and End Dates")));
      return;
    }

    setState(() => _isLoading = true);

    try {
      final user = context.read<AuthService>().user;
      final userService = context.read<UserService>();
      
      if (user == null) throw Exception("No authenticated user found");

      // 1. Upload Doc if exists
      String? docUrl;
      if (_fileBytes != null && _fileName != null) {
          docUrl = await userService.uploadWarrantyDoc(user.uid, _fileBytes!, _fileName!);
      }

      // 2. Create Profile
      final profile = UserProfile(
        uid: user.uid,
        displayName: _nameController.text,
        email: _emailController.text,
        phoneNumber: user.phoneNumber, 
        emergencyContact: _emergencyController.text,
        bikeModel: _bikeModelController.text,
        tireBrand: _tireBrandController.text,
        warrantyStart: _warrantyStart,
        warrantyEnd: _warrantyEnd,
        warrantyDocUrl: docUrl,
        createdAt: DateTime.now(),
      );

      // 3. Save to Firestore
      await userService.saveProfile(profile);

      if (mounted) {
        Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const HomeScreen()));
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text("Error: $e. Check your internet or Firebase Config."),
          backgroundColor: DrTireColors.dangerRed,
          duration: const Duration(seconds: 5),
      ));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _pickDate(bool isStart) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      builder: (context, child) => Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(primary: DrTireColors.neonGreen, onPrimary: Colors.black, surface: DrTireColors.surface),
          ),
          child: child!,
      ),
    );
    if (picked != null) {
        setState(() {
            if (isStart) _warrantyStart = picked;
            else _warrantyEnd = picked;
        });
    }
  }

  InputDecoration _inputDecor(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: DrTireColors.textSecondary),
      prefixIcon: Icon(icon, color: DrTireColors.neonGreen),
      filled: true,
      fillColor: Colors.white.withOpacity(0.05),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DrTireColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Complete Profile", style: GoogleFonts.outfit(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white)),
                Text("Tell us about you and your ride.", style: GoogleFonts.outfit(fontSize: 16, color: DrTireColors.textSecondary)),
                const SizedBox(height: 30),

                // Personal Info
                GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("Personal Info", style: TextStyle(color: DrTireColors.accentBlue, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 16),
                      TextFormField(controller: _nameController, style: const TextStyle(color: Colors.white), decoration: _inputDecor("Full Name", Icons.person), validator: (v) => v!.isEmpty ? "Required" : null),
                      const SizedBox(height: 16),
                      TextFormField(controller: _emailController, style: const TextStyle(color: Colors.white), decoration: _inputDecor("Email", Icons.email)),
                      const SizedBox(height: 16),
                      TextFormField(controller: _emergencyController, style: const TextStyle(color: Colors.white), decoration: _inputDecor("Emergency Contact", Icons.contact_emergency), validator: (v) => v!.isEmpty ? "Required" : null),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Bike & Warranty
                GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("Bike & Warranty", style: TextStyle(color: DrTireColors.accentBlue, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 16),
                      TextFormField(controller: _bikeModelController, style: const TextStyle(color: Colors.white), decoration: _inputDecor("Bike Model", Icons.two_wheeler), validator: (v) => v!.isEmpty ? "Required" : null),
                      const SizedBox(height: 16),
                      TextFormField(controller: _tireBrandController, style: const TextStyle(color: Colors.white), decoration: _inputDecor("Tire Brand", Icons.data_usage), validator: (v) => v!.isEmpty ? "Required" : null),
                      const SizedBox(height: 16),
                      
                      // Dates Row
                      Row(
                          children: [
                              Expanded(
                                  child: InkWell(
                                      onTap: () => _pickDate(true),
                                      child: Container(
                                          padding: const EdgeInsets.all(16),
                                          decoration: BoxDecoration(color: Colors.white.withOpacity(0.05), borderRadius: BorderRadius.circular(12)),
                                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                              const Text("Start Date", style: TextStyle(color: DrTireColors.textSecondary, fontSize: 12)),
                                              const SizedBox(height: 4),
                                              Text(_warrantyStart == null ? "Select" : "${_warrantyStart!.day}/${_warrantyStart!.month}/${_warrantyStart!.year}", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                          ]),
                                      ),
                                  ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                  child: InkWell(
                                      onTap: () => _pickDate(false),
                                      child: Container(
                                          padding: const EdgeInsets.all(16),
                                          decoration: BoxDecoration(color: Colors.white.withOpacity(0.05), borderRadius: BorderRadius.circular(12)),
                                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                              const Text("End Date", style: TextStyle(color: DrTireColors.textSecondary, fontSize: 12)),
                                              const SizedBox(height: 4),
                                              Text(_warrantyEnd == null ? "Select" : "${_warrantyEnd!.day}/${_warrantyEnd!.month}/${_warrantyEnd!.year}", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                          ]),
                                      ),
                                  ),
                              ),
                          ],
                      ),
                      const SizedBox(height: 20),

                      // Document Upload
                      const Text("Warranty Document (Optional)", style: TextStyle(color: DrTireColors.textSecondary, fontSize: 14)),
                      const SizedBox(height: 10),
                      InkWell(
                          onTap: _pickImage,
                          child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                  border: Border.all(color: DrTireColors.neonGreen.withOpacity(0.3), style: BorderStyle.solid),
                                  borderRadius: BorderRadius.circular(12),
                                  color: DrTireColors.neonGreen.withOpacity(0.05),
                              ),
                              child: Column(
                                  children: [
                                      if (_fileBytes != null) ...[
                                          const Icon(Icons.check_circle, color: DrTireColors.neonGreen, size: 30),
                                          const SizedBox(height: 8),
                                          Text(_fileName ?? "Image Selected", style: const TextStyle(color: Colors.white))
                                      ] else ...[
                                          const Icon(Icons.cloud_upload_outlined, color: DrTireColors.neonGreen, size: 30),
                                          const SizedBox(height: 8),
                                          const Text("Tap to upload Photo", style: TextStyle(color: DrTireColors.neonGreen)),
                                      ]
                                  ],
                              ),
                          ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 40),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _submitProfile,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: DrTireColors.neonGreen,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: _isLoading 
                        ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2)) 
                        : const Text("Save Profile", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
