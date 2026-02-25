import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:dr_tire/theme/colors.dart';
import 'package:dr_tire/widgets/glass_card.dart';
import 'package:dr_tire/services/database_service.dart';
import 'package:dr_tire/models/tire_data.dart';
import 'package:intl/intl.dart';

class InsightsView extends StatelessWidget {
  const InsightsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),
          const Text("Insights", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: DrTireColors.textPrimary)),
          const SizedBox(height: 10),
          const Text("Pressure History (Last 7 Days)", style: TextStyle(color: DrTireColors.textSecondary)),
          
          const SizedBox(height: 20),
          
          // Chart Container
          SizedBox(
            height: 250,
            child: StreamBuilder<List<TireData>>(
              stream: DatabaseService().getTelemetryHistory(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator(color: DrTireColors.neonGreen));
                }
                
                final allData = snapshot.data ?? [];
                if (allData.isEmpty) {
                    return const Center(
                      child: Text("No telemetry history available.", style: TextStyle(color: DrTireColors.textSecondary)),
                    );
                }

                // Reverse so oldest is on the left, newest on the right
                final chartData = allData.reversed.toList();
                
                final spots = List.generate(chartData.length, (index) {
                   return FlSpot(index.toDouble(), chartData[index].pressure);
                });

                return LineChart(
                  LineChartData(
                    gridData: const FlGridData(show: false),
                    titlesData: FlTitlesData(
                      leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 40)),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          interval: chartData.length > 5 ? (chartData.length / 5).ceilToDouble() : 1,
                          getTitlesWidget: (value, meta) {
                            final int idx = value.toInt();
                            if (idx < 0 || idx >= chartData.length) return const SizedBox.shrink();
                            
                            return Padding(
                              padding: const EdgeInsets.only(top: 8.0),
                              child: Text(
                                DateFormat('HH:mm').format(chartData[idx].timestamp),
                                style: const TextStyle(color: DrTireColors.textSecondary, fontSize: 10),
                              ),
                            );
                          },
                        ),
                      ),
                      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    ),
                    borderData: FlBorderData(show: false),
                    minX: 0,
                    maxX: (chartData.length - 1).toDouble() > 0 ? (chartData.length - 1).toDouble() : 1,
                    minY: 15,
                    maxY: 50,
                    lineBarsData: [
                      LineChartBarData(
                        spots: spots,
                        isCurved: true,
                        color: DrTireColors.safeGreen,
                        barWidth: 3,
                        isStrokeCapRound: true,
                        dotData: const FlDotData(show: false),
                        belowBarData: BarAreaData(
                          show: true,
                          color: DrTireColors.safeGreen.withOpacity(0.1),
                        ),
                      ),
                    ],
                  ),
                );
              }
            ),
          ),

          const SizedBox(height: 40),

          // Fuel Efficiency
          const GlassCard(
             child: Row(
               children: [
                 Icon(Icons.local_gas_station_rounded, color: DrTireColors.accentBlue, size: 32),
                 SizedBox(width: 16),
                 Column(
                   crossAxisAlignment: CrossAxisAlignment.start,
                   children: [
                     Text("Fuel Efficiency", style: TextStyle(color: DrTireColors.textSecondary)),
                     Text("98% Optimal", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: DrTireColors.textPrimary)),
                   ],
                 )
               ],
             ),
          )
        ],
      ),
    );
  }
}
