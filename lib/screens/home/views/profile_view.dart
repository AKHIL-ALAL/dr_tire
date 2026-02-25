import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';  // Ensure this is in pubspec or use logic to open
import 'package:dr_tire/services/user_service.dart';
import 'package:dr_tire/services/auth_service.dart';
import 'package:dr_tire/theme/colors.dart';
import 'package:dr_tire/widgets/glass_card.dart';
import 'package:dr_tire/models/user_profile.dart'; // Needed for copyWith if creating it, or just re-constructing
import 'package:dr_tire/widgets/platform_image.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dr_tire/services/settings_provider.dart';

class ProfileView extends StatefulWidget {
  const ProfileView({super.key});

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  bool _isUploading = false;
  
  Future<void> _pickAndUploadDoc(UserService userService, UserProfile profile) async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    
    if (image == null) return;

    setState(() => _isUploading = true);

    try {
      final bytes = await image.readAsBytes();
      final fileName = "warranty_${DateTime.now().millisecondsSinceEpoch}.jpg";
      
      final url = await userService.uploadWarrantyDoc(profile.uid, bytes, fileName);
      
      if (url != null) {
        
        final newProfile = UserProfile(
          uid: profile.uid,
          phoneNumber: profile.phoneNumber,
          email: profile.email,
          displayName: profile.displayName,
          emergencyContact: profile.emergencyContact,
          bikeModel: profile.bikeModel,
          tireBrand: profile.tireBrand,
          warrantyStart: profile.warrantyStart,
          warrantyEnd: profile.warrantyEnd,
          warrantyDocUrl: url,
          createdAt: profile.createdAt
        );

        await userService.saveProfile(newProfile);
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Document uploaded successfully!")));
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Upload failed: $e")));
      }
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  void _launchURL(String? url) async {
    if (url == null) return;
    final Uri uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Could not open document")));
      }
    }
  }

  void _showDocDialog(BuildContext context, String url) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: Stack(
          alignment: Alignment.topRight,
          children: [
            Container(
              width: double.infinity,
              constraints: const BoxConstraints(maxHeight: 600),
              decoration: BoxDecoration(
                color: DrTireColors.surface,
                borderRadius: BorderRadius.circular(16),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: PlatformImage(imageUrl: url),
              ),
            ),
            IconButton(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.close, color: Colors.white, size: 30),
            )
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Watch for profile changes
    final userService = context.watch<UserService>();
    final profile = userService.currentProfile;
    final settings = context.watch<SettingsProvider>();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),
          const Text("Profile & Settings", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: DrTireColors.textPrimary)),
          
          const SizedBox(height: 30),

          // User Info Card
          GlassCard(
             width: double.infinity,
             child: Column(
               children: [
                 const CircleAvatar(
                   radius: 40,
                   backgroundColor: DrTireColors.safeGreen,
                   child: Icon(Icons.person, size: 40, color: Colors.black),
                 ),
                 const SizedBox(height: 16),
                 Text(profile?.displayName ?? "User", style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: DrTireColors.textPrimary)),
                 Text(profile?.email ?? profile?.phoneNumber ?? "No Email", style: const TextStyle(color: DrTireColors.textSecondary)),
                 const SizedBox(height: 8),
                 Container(
                   padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                   decoration: BoxDecoration(color: DrTireColors.neonGreen.withOpacity(0.2), borderRadius: BorderRadius.circular(20)),
                   child: Text(profile != null ? "Pro Member" : "Guest", style: const TextStyle(color: DrTireColors.neonGreen, fontWeight: FontWeight.bold)),
                 )
               ],
             ),
          ),

          const SizedBox(height: 20),

          // Bike Info Card
          if (profile != null)
          GlassCard(
             width: double.infinity,
             child: Column(
               children: [
                 const Icon(Icons.two_wheeler, size: 48, color: DrTireColors.safeGreen),
                 const SizedBox(height: 10),
                 Text(profile.bikeModel ?? "Unknown Model", style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: DrTireColors.textPrimary)),
                 Text(profile.tireBrand ?? "Unknown Tire", style: const TextStyle(color: DrTireColors.textSecondary)),
                 const Divider(color: Colors.white10, height: 24),
                 Row(
                   mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                   children: [
                     _miniInfo("Warranty Start", _formatDate(profile.warrantyStart)),
                     _miniInfo("Warranty End", _formatDate(profile.warrantyEnd)),
                   ],
                 ),
                 const SizedBox(height: 20),
                 
                 // Document Upload Section
                 if (_isUploading)
                   const CircularProgressIndicator(color: DrTireColors.safeGreen)
                 else if (profile.warrantyDocUrl != null)
                   Row(
                     mainAxisAlignment: MainAxisAlignment.center,
                     children: [
                       ElevatedButton.icon(
                         onPressed: () => _showDocDialog(context, profile.warrantyDocUrl!), 
                         icon: const Icon(Icons.description), 
                         label: const Text("View Bill"),
                         style: ElevatedButton.styleFrom(backgroundColor: DrTireColors.surface, foregroundColor: DrTireColors.safeGreen),
                       ),
                       const SizedBox(width: 10),
                       IconButton(
                         onPressed: () => _pickAndUploadDoc(context.read<UserService>(), profile), 
                         icon: const Icon(Icons.edit, color: DrTireColors.textMuted),
                         tooltip: "Update Document",
                       )
                     ],
                   )
                 else
                   OutlinedButton.icon(
                     onPressed: () => _pickAndUploadDoc(context.read<UserService>(), profile),
                     icon: const Icon(Icons.upload_file),
                     label: const Text("Upload Warranty Bill"),
                     style: OutlinedButton.styleFrom(
                       foregroundColor: DrTireColors.textPrimary,
                       side: const BorderSide(color: DrTireColors.safeGreen)
                     ),
                   ),
               ],
             ),
          ),

          const SizedBox(height: 30),

          const Text("Settings", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: DrTireColors.textPrimary)),
          const SizedBox(height: 10),

          _buildSettingTile(
            "Notifications", 
            settings.notificationsEnabled,
            (val) => settings.setNotifications(val)
          ),
          _buildSettingTile(
            "Auto-Connect", 
            settings.autoConnectEnabled,
            (val) => settings.setAutoConnect(val)
          ),
          _buildSettingTile(
            "Dark Mode", 
            settings.darkModeEnabled,
            (val) => settings.setDarkMode(val)
          ),
          
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () {
                context.read<AuthService>().signOut();
              }, 
              style: OutlinedButton.styleFrom(foregroundColor: DrTireColors.dangerRed, side: const BorderSide(color: DrTireColors.dangerRed)),
              child: const Text("Log Out"),
            ),
          )
        ],
      ),
    );
  }

  Widget _miniInfo(String label, String value) {
    return Column(
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: DrTireColors.textMuted)),
        Text(value, style: const TextStyle(fontSize: 14, color: DrTireColors.textPrimary, fontWeight: FontWeight.bold)),
      ],
    );
  }

  String _formatDate(DateTime? date) {
    if (date == null) return "-";
    return "${date.day}/${date.month}/${date.year}";
  }

  Widget _buildSettingTile(String title, bool value, ValueChanged<bool> onChanged) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      child: GlassCard(
        padding: EdgeInsets.zero,
        child: SwitchListTile(
          title: Text(title, style: const TextStyle(color: DrTireColors.textPrimary)),
          value: value,
          activeColor: DrTireColors.safeGreen,
          onChanged: onChanged,
        ),
      ),
    );
  }
}
