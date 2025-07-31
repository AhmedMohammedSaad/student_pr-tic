import 'dart:math';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:student_prtec/core/colors.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:student_prtec/home_student/model/chart_model.dart';

LineChart buildLineChart(List<FlSpot> spots) {
  // حساب أقصى قيمة لإظهارها على المحور Y مع هامش بسيط
  final double maxYValue = spots.isEmpty
      ? 100
      : (spots.map((e) => e.y).reduce(max) * 1.1).ceilToDouble();

  // تحديد فاصل الشبكة والعناوين بشكل ديناميكي
  final double horizontalInterval = maxYValue <= 10
      ? 2
      : (maxYValue / 5).ceilToDouble();

  return LineChart(
    LineChartData(
      minY: 0,
      maxY: maxYValue,
      clipData: FlClipData.none(),
      gridData: FlGridData(
        show: true,
        drawVerticalLine: true,
        horizontalInterval: horizontalInterval,
        verticalInterval: 1,
        getDrawingHorizontalLine: (value) =>
            FlLine(color: Colors.white.withOpacity(0.1), strokeWidth: 1),
        getDrawingVerticalLine: (value) =>
            FlLine(color: Colors.white.withOpacity(0.05), strokeWidth: 1),
      ),
      titlesData: FlTitlesData(
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            interval: 20,
            reservedSize: 40,

            getTitlesWidget: (value, meta) => Padding(
              padding: const EdgeInsets.only(right: 6),
              child: Text(
                value.toInt().toString(),
                style: GoogleFonts.cairo(color: Colors.white70, fontSize: 12),
              ),
            ),
          ),
        ),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            interval: 1,
            reservedSize: 32,
            getTitlesWidget: (value, meta) => Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                'تاسك ${value.toInt() + 1}',
                style: GoogleFonts.cairo(color: Colors.white70, fontSize: 10),
              ),
            ),
          ),
        ),
        topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
      ),
      borderData: FlBorderData(
        show: true,
        border: const Border(
          left: BorderSide(color: Colors.white24),
          bottom: BorderSide(color: Colors.white24),
        ),
      ),
      lineBarsData: [
        LineChartBarData(
          spots: spots,
          isCurved: true,
          barWidth: 3,
          isStrokeCapRound: true,
          color: const Color(0xFF7B2CBF),
          belowBarData: BarAreaData(
            show: true,
            gradient: LinearGradient(
              colors: [
                const Color(0xFF7B2CBF).withOpacity(0.4),
                const Color(0xFF7B2CBF).withOpacity(0.0),
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          dotData: FlDotData(
            show: true,
            getDotPainter: (spot, _, __, ___) => FlDotCirclePainter(
              radius: 4,
              color: Colors.white,
              strokeWidth: 2,
              strokeColor: const Color(0xFF7B2CBF),
            ),
          ),
        ),
      ],
    ),
  );
}
