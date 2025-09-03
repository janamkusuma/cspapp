import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../constants.dart';

class TrackScreen extends StatelessWidget {
  final List<FlSpot> data = [
    FlSpot(0, 6),
    FlSpot(1, 5),
    FlSpot(2, 4),
    FlSpot(3, 5),
    FlSpot(4, 3),
    FlSpot(5, 4),
    FlSpot(6, 3),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kPrimaryGreen,
      appBar: AppBar(backgroundColor: kPrimaryGreen, elevation: 0, iconTheme: IconThemeData(color: kDarkGreen)),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text('Track Usage', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: kDarkGreen)),
            SizedBox(height: 12),
            Container(
              height: 220,
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
              padding: EdgeInsets.all(12),
              child: LineChart(LineChartData(
                lineBarsData: [LineChartBarData(spots: data, isCurved: true, barWidth: 3)],
                gridData: FlGridData(show: true),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true)),
                  bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, getTitlesWidget: (v, meta) {
                    const days = ['M','T','W','T','F','S','S'];
                    return Text(days[v.toInt()]);
                  })),
                ),
              )),
            ),
            SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
              padding: EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Eco Tips', style: TextStyle(fontWeight: FontWeight.bold)),
                  SizedBox(height: 8),
                  Text('Choose reusable bags instead of plastic bags.'),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}
