import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:dr_tire/services/ble_realtime_service.dart';
import 'package:dr_tire/widgets/glass_card.dart';
import 'package:dr_tire/theme/colors.dart';
import 'package:dr_tire/screens/home/home_screen.dart';

class BluetoothView extends StatefulWidget {
  const BluetoothView({super.key});

  @override
  State<BluetoothView> createState() => _BluetoothViewState();
}

class _BluetoothViewState extends State<BluetoothView> {
  // final List<String> _foundDevices = []; // Removed simulation list
  // bool _scanning = true; // Managed by service now

  @override
  void initState() {
    super.initState();
    // Start scanning on load
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<BleRealtimeService>().startScanning();
    });
  }

  // Removed _startScanSequence implementation

  void _connectToDevice(BluetoothDevice device) async {
    final service = context.read<BleRealtimeService>();
    
    // Ask for slot
    final String? slot = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text("Select Tire Position"),
        children: [
          SimpleDialogOption(
            onPressed: () => Navigator.pop(context, 'front'),
            child: const Padding(
              padding: EdgeInsets.all(8.0),
              child: Text("Front Tire", style: TextStyle(fontSize: 16)),
            ),
          ),
          SimpleDialogOption(
            onPressed: () => Navigator.pop(context, 'rear'),
            child: const Padding(
              padding: EdgeInsets.all(8.0),
              child: Text("Rear Tire", style: TextStyle(fontSize: 16)),
            ),
          ),
        ],
      ),
    );

    if (slot != null) {
      service.setTargetSlot(slot);
      
      // UI Feedback - Show loading or something? (Optional)
      
      bool success = await service.connectToDevice(device);
      
      if (!success) {
          if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                      content: const Text("Failed to connect: Device is not a compatible sensor (No Notification data found)."),
                      backgroundColor: DrTireColors.dangerRed,
                  )
              );
          }
      } else {
         // Success
         if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text("Sensor Connected Successfully!"),
                      backgroundColor: DrTireColors.safeGreen,
                  )
              );
         }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<BleRealtimeService>(
      builder: (context, bleService, child) {
        final devices = bleService.scanResults;
        final isScanning = bleService.connectionState == BleConnectionState.scanning;

        return Scaffold(
          backgroundColor: DrTireColors.background,
          body: Stack(
            children: [
              // 1. Animated Background
              Positioned(
                top: -100, right: -50,
                child: Container(
                  width: 300, height: 300,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(colors: [DrTireColors.accentBlue.withOpacity(0.15), Colors.transparent]),
                  ),
                ).animate(onPlay: (c) => c.repeat(reverse: true)).scale(begin: const Offset(1,1), end: const Offset(1.3,1.3), duration: 6.seconds),
              ),

              // 2. Content
              SafeArea(
                child: Column(
                  children: [
                     const SizedBox(height: 40),
                     Text("Device Scanner", style: GoogleFonts.outfit(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white)),
                     const SizedBox(height: 10),
                     if (isScanning)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                             const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: DrTireColors.neonGreen)),
                             const SizedBox(width: 10),
                             Text("Searching for nearby sensors...", style: GoogleFonts.outfit(color: DrTireColors.textSecondary)),
                          ],
                        )
                     else
                        Text("Scan Complete", style: GoogleFonts.outfit(color: DrTireColors.textSecondary)),
                    
                     const SizedBox(height: 40),
                     
                     // Radar / List
                     // 1. Connected Devices Section
                     if (bleService.isFrontConnected || bleService.isRearConnected) ...[
                       Padding(
                         padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                         child: Text("Connected Sensors", style: GoogleFonts.outfit(fontSize: 18, color: DrTireColors.neonGreen, fontWeight: FontWeight.bold)),
                       ),
                       if (bleService.isFrontConnected) _buildConnectedCard("Front Sensor", true),
                       if (bleService.isRearConnected) _buildConnectedCard("Rear Sensor", true),
                       const SizedBox(height: 20),
                     ],

                     // 2. Available Devices Section
                     Padding(
                       padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                       child: Text("Available Devices", style: GoogleFonts.outfit(fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold)),
                     ),

                     if (isScanning && devices.isEmpty)
                        _buildRadar(),

                     Expanded(
                       child: ListView.builder(
                         padding: const EdgeInsets.symmetric(horizontal: 20),
                         itemCount: devices.length,
                         itemBuilder: (context, index) {
                           final result = devices[index];
                           final device = result.device;
                           final name = device.platformName.isNotEmpty ? device.platformName : "Unknown Device";
                           final id = device.remoteId.toString();
                           
                           // Highlight logic (example: if name contains Dr. Tire or user selection)
                           final isTarget = name.contains("Dr. Tire");

                           return Padding(
                             padding: const EdgeInsets.only(bottom: 12),
                             child: GlassCard(
                               onTap: () => _connectToDevice(device),
                               opacity: isTarget ? 0.15 : 0.05,
                               child: Row(
                                   children: [
                                     Container(
                                       padding: const EdgeInsets.all(10),
                                       decoration: BoxDecoration(
                                         color: isTarget ? DrTireColors.neonGreen.withOpacity(0.2) : Colors.white.withOpacity(0.05),
                                         shape: BoxShape.circle,
                                       ),
                                       child: Icon(
                                           isTarget ? Icons.tire_repair : Icons.bluetooth, 
                                           color: isTarget ? DrTireColors.neonGreen : DrTireColors.textSecondary,
                                           size: 20,
                                       ),
                                     ),
                                     const SizedBox(width: 16),
                                     Expanded(
                                       child: Column(
                                         crossAxisAlignment: CrossAxisAlignment.start,
                                         children: [
                                           Text(name, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 16)),
                                           Text(id, style: const TextStyle(color: DrTireColors.textSecondary, fontSize: 12)),
                                         ],
                                       ),
                                     ),
                                     const Icon(Icons.add, size: 20, color: DrTireColors.neonGreen)
                                   ],
                                 ),
                             ).animate().fadeIn(duration: 500.ms).slideX(),
                           );
                         },
                       ),
                     ),
                     
                     // Manual Controls
                     Padding(
                       padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10),
                       child: Column(
                         children: [
                           if (!isScanning)
                             SizedBox(
                               width: double.infinity,
                               child: ElevatedButton(
                                 onPressed: () {
                                   context.read<BleRealtimeService>().startScanning();
                                 },
                                 style: ElevatedButton.styleFrom(
                                   backgroundColor: DrTireColors.neonGreen,
                                   foregroundColor: Colors.black,
                                   padding: const EdgeInsets.symmetric(vertical: 16),
                                   shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                 ),
                                 child: const Text("Start Scan", style: TextStyle(fontWeight: FontWeight.bold)),
                               ),
                             ),
                           if (isScanning)
                              TextButton(
                                 onPressed: () {
                                   context.read<BleRealtimeService>().stopScanning();
                                 },
                                 child: const Text("Stop Scanning", style: TextStyle(color: DrTireColors.textSecondary)),
                              ),
 
                           TextButton.icon(
                             onPressed: () {
                               Navigator.of(context).pushReplacement(
                                 MaterialPageRoute(builder: (context) => const HomeScreen()),
                               );
                             },
                             icon: const Icon(Icons.arrow_forward, color: DrTireColors.accentBlue),
                             label: const Text("Skip to Dashboard (Demo)", style: TextStyle(color: DrTireColors.accentBlue)),
                           ),
                         ],
                       ),
                     ),
                  ],
                ),
              ),
            ],
          ),
        );
      }
    );
  }

  Widget _buildConnectedCard(String name, bool isConnected) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
      child: GlassCard(
        child: Row(
          children: [
            const Icon(Icons.check_circle, color: DrTireColors.safeGreen),
            const SizedBox(width: 15),
            Text(name, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
            const Spacer(),
            TextButton(onPressed: (){}, child: const Text("Disconnect", style: TextStyle(color: DrTireColors.dangerRed)))
          ],
        ),
      ),
    );
  }

  Widget _buildRadar() {
      return SizedBox(
          height: 300,
          child: Stack(
              alignment: Alignment.center,
              children: [
                  Container(
                      width: 200, height: 200,
                      decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: DrTireColors.surfaceLight.withOpacity(0.3)))
                  ),
                  Container(
                      width: 100, height: 100,
                      decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: DrTireColors.surfaceLight.withOpacity(0.3)))
                  ),
                   Container(
                      width: 200, height: 200,
                      decoration: BoxDecoration(
                          gradient: SweepGradient(
                              colors: [DrTireColors.neonGreen.withOpacity(0.0), DrTireColors.neonGreen.withOpacity(0.2)],
                          )
                      )
                  ).animate(onPlay: (c) => c.repeat()).rotate(duration: 3.seconds),
                  const Icon(Icons.bluetooth_searching, size: 40, color: DrTireColors.neonGreen)
                       .animate(onPlay: (c) => c.repeat(reverse: true)).fade(),
              ],
          ),
      );
  }
}
