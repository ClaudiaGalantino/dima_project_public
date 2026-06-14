import 'package:dima_project/home/home_provider.dart';
import 'package:dima_project/models/phone_plan_model.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class BarChartWidget extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    HomeProvider homeProvider = Provider.of<HomeProvider>(context);
    ThemeData theme = Theme.of(context);

    PhonePlan? phonePlan = homeProvider.plan;

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: 1100,
        barGroups: [
          _buildBarChartGroup(0, phonePlan!.minutes.toDouble(), Colors.blue,
              "${phonePlan.minutes} Min"),
          _buildBarChartGroup(1, phonePlan!.sms.toDouble(), Colors.green,
              "${phonePlan.sms} SMS"),
          _buildBarChartGroup(2, phonePlan!.gb.toDouble(),
              theme.colorScheme.secondary, "${phonePlan.gb} GB"),
        ],
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (double value, TitleMeta meta) {
                switch (value.toInt()) {
                  case 0:
                    return Text("${phonePlan.minutes} Min",
                        style: TextStyle(color: theme.colorScheme.tertiary));
                  case 1:
                    return Text("${phonePlan.sms} SMS",
                        style: TextStyle(color: theme.colorScheme.tertiary));
                  case 2:
                    return Text("${phonePlan.gb} GB",
                        style: TextStyle(color: theme.colorScheme.tertiary));
                  default:
                    return Text("");
                }
              },
            ),
          ),
        ),
        borderData: FlBorderData(show: false),
        gridData: FlGridData(show: false),
      ),
    );
  }

  BarChartGroupData _buildBarChartGroup(
      int x, double value, Color color, String title) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: value,
          color: color,
          width: 20,
          borderRadius: BorderRadius.circular(4),
        ),
      ],
    );
  }
}
