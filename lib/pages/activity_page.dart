import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../components/app_theme.dart';
import '../utils/shared_prefs.dart';

class ActivityPage extends StatefulWidget {
  final String email;

  const ActivityPage({
    super.key,
    required this.email,
  });

  @override
  State<ActivityPage> createState() => ActivityPageState();
}

class ActivityPageState extends State<ActivityPage> {
  List<int> weekData = List.filled(7, 0);

  @override
  void initState() {
    super.initState();
    loadActivity();
  }

  // Hàm này sẽ được gọi lại mỗi khi cần reload dữ liệu
  Future<void> loadActivity() async {
    final activity = await SharedPrefs.getReadingActivity(widget.email);
    final now = DateTime.now();
    List<int> data = List.filled(7, 0);
    for (int i = 0; i < 7; i++) {
      final date = now.subtract(Duration(days: 6 - i));
      final key = '${date.year}-${date.month}-${date.day}';
      data[i] = activity[key] ?? 0;
    }
    setState(() {
      weekData = data;
    });
  }

  @override
  Widget build(BuildContext context) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final now = DateTime.now();
    final weekDays = List.generate(7, (i) => days[(now.weekday - 7 + i + 7) % 7]);
    final total = weekData.fold(0, (a, b) => a + b);
    int maxIndex = 0;
    for (int i = 0; i < weekData.length; i++) {
      if (weekData[i] > weekData[maxIndex]) maxIndex = i;
    }

    final int maxValue = weekData.reduce((a, b) => a > b ? a : b);
    int interval = 1;
    if (maxValue >= 10 && maxValue < 20) {
      interval = 2;
    } else if (maxValue >= 20 && maxValue < 50) {
      interval = 5;
    } else if (maxValue >= 50) {
      interval = 10;
    }
    // Đảm bảo maxY là bội số của interval và lớn hơn maxValue
    int maxY = ((maxValue + interval) / interval).ceil() * interval;
    if (maxY < 5) maxY = 5;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Weekly Activity'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.backgroundGradient,
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Reading Activity',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.textPrimary.withAlpha(26),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: BarChart(
                    BarChartData(
                      alignment: BarChartAlignment.spaceAround,
                      maxY: maxY.toDouble(),
                      barTouchData: BarTouchData(
                        enabled: true,
                        touchTooltipData: BarTouchTooltipData(
                          tooltipBgColor: Colors.white,
                          tooltipRoundedRadius: 8,
                          getTooltipItem: (group, groupIndex, rod, rodIndex) {
                            return BarTooltipItem(
                              '${rod.toY.toInt()} books',
                              const TextStyle(
                                color: Colors.black,
                                fontWeight: FontWeight.bold,
                              ),
                            );
                          },
                        ),
                      ),
                      titlesData: FlTitlesData(
                        show: true,
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (value, meta) {
                              return Padding(
                                padding: const EdgeInsets.only(top: 8.0),
                                child: Text(
                                  weekDays[value.toInt()],
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            interval: interval.toDouble(),
                            getTitlesWidget: (value, meta) {
                              if (value % interval == 0 && value >= 0 && value <= maxY) {
                                return Text(
                                  value.toInt().toString(),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                  ),
                                );
                              }
                              return const SizedBox.shrink();
                            },
                          ),
                        ),
                        rightTitles: AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        topTitles: AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                      ),
                      borderData: FlBorderData(show: false),
                      gridData: FlGridData(show: false),
                      barGroups: List.generate(
                        7,
                        (i) => BarChartGroupData(
                          x: i,
                          barRods: [
                            BarChartRodData(
                              toY: weekData[i].toDouble(),
                              color: AppColors.textPrimary,
                              width: 22,
                              borderRadius: const BorderRadius.only(
                                topLeft: Radius.circular(6),
                                topRight: Radius.circular(6),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(26),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Weekly Summary',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Total Books Read: $total',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                      ),
                    ),
                    Text(
                      'Most Active Day: ${weekDays[maxIndex]}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}