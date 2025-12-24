import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../../../core/constants/colors.dart';
import '../../expenses/expense_model.dart';

class ExpenseChart extends StatelessWidget {
  final List<Expense> expenses;

  const ExpenseChart({super.key, required this.expenses});

  @override
  Widget build(BuildContext context) {
    // Group expenses by day for the last 7 days
    final Map<int, double> weeklySpending = {};
    // Normalize to midnight for accurate day comparison
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    for (int i = 0; i < 7; i++) {
      weeklySpending[i] = 0;
    }

    for (var expense in expenses) {
      final expenseDate = DateTime(
        expense.date.year,
        expense.date.month,
        expense.date.day,
      );
      final difference = today.difference(expenseDate).inDays;

      if (difference < 7 && difference >= 0) {
        // 0 = today -> index 6
        // 6 = 6 days ago -> index 0
        final index = 6 - difference;
        weeklySpending[index] = (weeklySpending[index] ?? 0) + expense.amount;
      }
    }

    List<FlSpot> spots = [];
    for (int i = 0; i < 7; i++) {
      spots.add(FlSpot(i.toDouble(), weeklySpending[i] ?? 0));
    }

    // Find Max Y for scaling
    double maxY = 100;
    if (spots.isNotEmpty) {
      double maxInSpots = spots.map((e) => e.y).reduce((a, b) => a > b ? a : b);
      if (maxInSpots > maxY) maxY = maxInSpots * 1.2;
    }

    return AspectRatio(
      aspectRatio: 1.70,
      child: Container(
        decoration: const BoxDecoration(
          borderRadius: BorderRadius.all(Radius.circular(18)),
          color: Color(0xFF232C33), // Dark card background for contrast
        ),
        child: Padding(
          padding: const EdgeInsets.only(
            right: 18,
            left: 12,
            top: 24,
            bottom: 12,
          ),
          child: LineChart(
            LineChartData(
              gridData: FlGridData(
                show: true,
                drawVerticalLine: true,
                getDrawingHorizontalLine: (value) =>
                    const FlLine(color: Color(0xff37434d), strokeWidth: 1),
                getDrawingVerticalLine: (value) =>
                    const FlLine(color: Color(0xff37434d), strokeWidth: 1),
              ),
              titlesData: FlTitlesData(
                show: true,
                rightTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                topTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 30,
                    interval: 1,
                    getTitlesWidget: (value, meta) {
                      // 6 = Today.
                      final today = DateTime(now.year, now.month, now.day);
                      final date = today.subtract(
                        Duration(days: 6 - value.toInt()),
                      );
                      return SideTitleWidget(
                        axisSide: meta.axisSide,
                        child: Text(
                          "${date.day}",
                          style: const TextStyle(
                            color: Color(0xff68737d),
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      );
                    },
                  ),
                ),
                leftTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
              ),
              borderData: FlBorderData(
                show: true,
                border: Border.all(color: const Color(0xff37434d)),
              ),
              minX: 0,
              maxX: 6,
              minY: 0,
              maxY: maxY,
              lineBarsData: [
                LineChartBarData(
                  spots: spots,
                  isCurved: true,
                  gradient: AppColors.primaryGradient,
                  barWidth: 5,
                  isStrokeCapRound: true,
                  dotData: const FlDotData(show: false),
                  belowBarData: BarAreaData(
                    show: true,
                    gradient: LinearGradient(
                      colors: AppColors.primaryGradient.colors
                          .map((color) => color.withValues(alpha: 0.3))
                          .toList(),
                    ),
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
