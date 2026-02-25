import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:dr_tire/services/simulation_service.dart';
import 'package:dr_tire/models/tire_data.dart';
import 'package:dr_tire/theme/colors.dart';
import 'package:dr_tire/widgets/pressure_gauge.dart';
import 'package:dr_tire/widgets/glass_card.dart';
import 'package:dr_tire/screens/emergency_screen.dart';

import 'package:google_fonts/google_fonts.dart';

import 'package:dr_tire/services/ble_realtime_service.dart';
import 'package:dr_tire/services/database_service.dart';
import 'package:dr_tire/services/auth_service.dart';

class DashboardView extends StatefulWidget {
  const DashboardView({super.key});

  @override
  State<DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends State<DashboardView> {
  DateTime _lastSync = DateTime.now().subtract(const Duration(minutes: 1));

  @override
  void initState() {
    super.initState();
    // Ensure we are signed in
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AuthService>().signInAnonymously();
    });
  }

  // Sync logic removed for now to fix build errors. Will re-implement for dual tires.

  @override
  Widget build(BuildContext context) {
    final bleService = context.watch<BleRealtimeService>();
    final simService = context.watch<SimulationService>();
    
    // Front Data
    double frontPressure = bleService.isFrontConnected ? bleService.frontPressure : simService.currentData.pressure;
    double frontTemp = bleService.isFrontConnected ? bleService.frontTemp : simService.currentData.temperature;
    TireStatus frontStatus = _calculateStatus(frontPressure);
    
    // Rear Data (Simulate distinct rear data if not connected, using same sim for now but offset)
    double rearPressure = bleService.isRearConnected ? bleService.rearPressure : simService.currentData.pressure;
    double rearTemp = bleService.isRearConnected ? bleService.rearTemp : simService.currentData.temperature;
    TireStatus rearStatus = _calculateStatus(rearPressure);

    return Scaffold(
      backgroundColor: DrTireColors.background,
      body: Stack(
        children: [
          // Background Gradient
          Positioned(
            top: -100, right: -100,
            child: Container(
              width: 400, height: 400,
              decoration: BoxDecoration(shape: BoxShape.circle, gradient: RadialGradient(colors: [DrTireColors.neonGreen.withOpacity(0.1), Colors.transparent])),
            ),
          ),
          
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                   // Header
                   Row(
                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
                     children: [
                       Column(
                         crossAxisAlignment: CrossAxisAlignment.start,
                         children: [
                           Text("Bike Status", style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
                           Text(bleService.isFrontConnected || bleService.isRearConnected ? "Connected" : "Demo Mode", style: TextStyle(color: DrTireColors.textSecondary)),
                         ],
                       ),
                       IconButton(
                         icon: const Icon(Icons.settings, color: Colors.white),
                         onPressed: () {}, // Future: Settings
                       )
                     ],
                   ),
                   const SizedBox(height: 30),
                   
                   // DUAL GAUGE LAYOUT
                   Row(
                     mainAxisAlignment: MainAxisAlignment.center,
                     children: [
                        // FRONT TIRE
                        Expanded(
                          child: Column(
                            children: [
                               Text("FRONT", style: GoogleFonts.outfit(color: DrTireColors.textSecondary, letterSpacing: 2, fontWeight: FontWeight.bold)),
                               const SizedBox(height: 10),
                               PressureGauge(pressure: frontPressure, status: frontStatus, size: 160),
                               const SizedBox(height: 10),
                               _miniStat(Icons.thermostat, "${frontTemp.toStringAsFixed(1)}°C"),
                            ],
                          ),
                        ),
                        
                        // Bike Image / Divider (Optional - Just space for now)
                        const SizedBox(width: 10),
                        
                        // REAR TIRE
                        Expanded(
                          child: Column(
                            children: [
                               Text("REAR", style: GoogleFonts.outfit(color: DrTireColors.textSecondary, letterSpacing: 2, fontWeight: FontWeight.bold)),
                               const SizedBox(height: 10),
                               PressureGauge(pressure: rearPressure, status: rearStatus, size: 160),
                               const SizedBox(height: 10),
                               _miniStat(Icons.thermostat, "${rearTemp.toStringAsFixed(1)}°C"),
                            ],
                          ),
                        ),
                     ],
                   ),
                   
                   const SizedBox(height: 40),
                   
                   // Connection Status & Controls
                   GlassCard(
                     child: Column(
                       crossAxisAlignment: CrossAxisAlignment.start,
                       children: [
                         _connectionRow("Front Sensor", bleService.isFrontConnected),
                         if (bleService.isFrontConnected) 
                             _diagnosticsRow(bleService.frontRawData),
                         const Divider(color: Colors.white10),
                         _connectionRow("Rear Sensor", bleService.isRearConnected),
                         if (bleService.isRearConnected) 
                             _diagnosticsRow(bleService.rearRawData),
                       ],
                     ),
                   ),

                   const SizedBox(height: 20),
                   if (!bleService.isFrontConnected && !bleService.isRearConnected)
                      TextButton.icon(
                        icon: const Icon(Icons.warning, color: DrTireColors.warningYellow),
                        label: const Text("Use Simulator Controls", style: TextStyle(color: DrTireColors.warningYellow)),
                        onPressed: () {
                             context.read<SimulationService>().triggerEmergency();
                             Navigator.of(context).push(MaterialPageRoute(builder: (context) => const EmergencyScreen()));
                        },
                      )
                ],
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget _miniStat(IconData icon, String text) {
      return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
              color: DrTireColors.surfaceLight,
              borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                  Icon(icon, size: 14, color: DrTireColors.textSecondary),
                  const SizedBox(width: 4),
                  Text(text, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ],
          ),
      );
  }

  Widget _connectionRow(String label, bool isConnected) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
                Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                Row(
                    children: [
                        Container(width: 8, height: 8, decoration: BoxDecoration(shape: BoxShape.circle, color: isConnected ? DrTireColors.neonGreen : DrTireColors.dangerRed)),
                        const SizedBox(width: 8),
                        Text(isConnected ? "Connected" : "Disconnected", style: TextStyle(color: isConnected ? DrTireColors.neonGreen : DrTireColors.textSecondary, fontSize: 12)),
                    ],
                )
            ],
        ),
      );
  }

  Widget _diagnosticsRow(String rawData) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 8.0),
        child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
                const Icon(Icons.data_object, size: 14, color: DrTireColors.textSecondary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text("Raw: $rawData", style: const TextStyle(color: DrTireColors.textSecondary, fontSize: 11, fontFamily: 'monospace')),
                )
            ],
        ),
      );
  }

  TireStatus _calculateStatus(double pressure) {
      if (pressure < 25 || pressure > 45) return TireStatus.danger;
      if (pressure < 28 || pressure > 40) return TireStatus.warning;
      return TireStatus.safe;
  }

  Color _getStatusColor(TireStatus status) {
    switch (status) {
      case TireStatus.safe: return DrTireColors.safeGreen;
      case TireStatus.warning: return DrTireColors.warningYellow;
      case TireStatus.danger: return DrTireColors.dangerRed;
    }
  }

  Widget _buildStatCard(String label, String value, IconData icon, {Color? color}) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color ?? DrTireColors.textMuted, size: 28),
          const SizedBox(height: 12),
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: color ?? DrTireColors.textPrimary,
              shadows: [
                BoxShadow(color: (color ?? Colors.white).withOpacity(0.5), blurRadius: 10)
              ]
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              color: DrTireColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
