import 'package:flutter/material.dart';
import 'package:dr_tire/theme/colors.dart';
import 'package:dr_tire/models/tire_data.dart';
import 'package:dr_tire/widgets/glass_card.dart';
import 'package:dr_tire/services/database_service.dart';
import 'package:intl/intl.dart';

class AlertsView extends StatelessWidget {
  const AlertsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent, // Background handled by parent or Global styling if moved. 
      // check: HomeScreen uses _views[_currentIndex] in body. 
      // Ideally we want the background to be global or per screen.
      // Let's assume HomeScreen has the background or we add it here.
      // For consistency, let's add the stack here.
      body: Stack( // Replicating the background for consistency
        children: [
            // Background Elements (simplified for non-main screens)
             Positioned(
                top: -100, left: -50,
                child: Container(
                  width: 300, height: 300,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(colors: [DrTireColors.neonRed.withOpacity(0.1), Colors.transparent]),
                  ),
                ),
              ),
              
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),
                  const Text("Alert History", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: DrTireColors.textPrimary)),
                  const SizedBox(height: 20),
                  
                  Expanded(
                    child: StreamBuilder<List<TireData>>(
                      // Instantiate or get from provider. Using direct creation for simplicity.
                      stream: DatabaseService().getTelemetryHistory(),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.waiting) {
                           return const Center(child: CircularProgressIndicator(color: DrTireColors.neonGreen));
                        }
                        if (snapshot.hasError) {
                           return const Center(child: Text("Error fetching alerts", style: TextStyle(color: DrTireColors.dangerRed)));
                        }
                        
                        final allData = snapshot.data ?? [];
                        // Filter to show only warnings/dangers as alerts
                        final alerts = allData.where((d) => d.status != TireStatus.safe).toList();

                        if (alerts.isEmpty) {
                           return const Center(
                             child: Text("No alerts found.", style: TextStyle(color: DrTireColors.textSecondary, fontSize: 16)),
                           );
                        }

                        return ListView.builder(
                          itemCount: alerts.length,
                          itemBuilder: (context, index) {
                             final alert = alerts[index];
                             final timeStr = DateFormat('MMM dd, hh:mm a').format(alert.timestamp);
                             final title = alert.status == TireStatus.danger 
                                ? "Critical Pressure (${alert.pressure.toStringAsFixed(1)} PSI)" 
                                : "Pressure Warning (${alert.pressure.toStringAsFixed(1)} PSI)";
                             return _buildAlertCard(title, timeStr, alert.status);
                          },
                        );
                      }
                    ),
                  )
                ],
              ),
            ),
        ]
      )
    );
  }


  Widget _buildAlertCard(String title, String time, TireStatus status) {
    Color color;
    IconData icon;
    
    switch(status) {
      case TireStatus.danger:
        color = DrTireColors.dangerRed;
        icon = Icons.warning_amber_rounded;
        break;
      case TireStatus.warning:
        color = DrTireColors.warningYellow;
        icon = Icons.info_outline;
        break;
      case TireStatus.safe:
        color = DrTireColors.safeGreen;
        icon = Icons.check_circle_outline;
        break;
    }

    return GlassCard(
      opacity: 0.1,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      borderRadius: BorderRadius.circular(12),
      child: Row(
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, color: DrTireColors.textPrimary)),
                const SizedBox(height: 4),
                Text(time, style: const TextStyle(fontSize: 12, color: DrTireColors.textSecondary)),
              ],
            ),
          )
        ],
      ),
    );
  }
}
