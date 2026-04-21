import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../utils/weather_icons.dart';
import '../utils/weather_helpers.dart';

/// Widget hiển thị biểu đồ dự báo 24 giờ
class HourlyForecastChart extends StatelessWidget {
  final List<String> hourlyTime;
  final List<double> hourlyTemp;
  final List<int> hourlyWeatherCode;
  final List<double> hourlyPrecipitation;

  const HourlyForecastChart({
    super.key,
    required this.hourlyTime,
    required this.hourlyTemp,
    required this.hourlyWeatherCode,
    required this.hourlyPrecipitation,
  });

  IconData _getWeatherIcon(int weatherCode) {
    if (weatherCode <= 3) return Icons.wb_sunny;
    if (weatherCode >= 45 && weatherCode <= 48) return Icons.foggy;
    if (weatherCode >= 51 && weatherCode <= 67) return Icons.grain;
    if (weatherCode >= 71 && weatherCode <= 77) return Icons.ac_unit;
    if (weatherCode >= 80 && weatherCode <= 99) return Icons.thunderstorm;
    return Icons.cloud;
  }

  String _getWeatherDescription(int code) {
    return WeatherIcons.getWeatherDescription(code);
  }

  @override
  Widget build(BuildContext context) {
    if (hourlyTemp.isEmpty) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.25), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Dự báo 24 giờ",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              // Legend
              Row(
                children: [
                  // Temperature legend
                  Row(
                    children: [
                      Container(
                        width: 30,
                        height: 4,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Colors.blue, Colors.orange, Colors.red],
                          ),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Text(
                        '°C',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.white70,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 12),
                  // Rain legend
                  Row(
                    children: [
                      Container(
                        width: 15,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.lightBlueAccent,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Text(
                        'mm',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.white70,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Scrollable chart với padding để tránh bị cắt
          SizedBox(
            height: 340,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Padding(
                padding: const EdgeInsets.only(top: 10, bottom: 10, right: 16),
                child: SizedBox(
                  width: hourlyTemp.length * 60.0, // 60px per hour
                  child: LineChart(_buildChartData()),
                ),
              ),
            ),
          ),
          // Hourly forecast cards
          const SizedBox(height: 20),
          SizedBox(
            height: 100,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: hourlyTemp.length > 12 ? 12 : hourlyTemp.length,
              itemBuilder: (context, index) {
                if (index >= hourlyTime.length || index >= hourlyTemp.length) {
                  return const SizedBox.shrink();
                }

                final timeStr = hourlyTime[index];
                DateTime time;
                try {
                  time = DateTime.parse(timeStr);
                } catch (e) {
                  time = DateTime.now().add(Duration(hours: index));
                }
                final isNow = index == 0;

                return Container(
                  width: 70,
                  margin: const EdgeInsets.only(right: 10),
                  padding: const EdgeInsets.symmetric(
                    vertical: 6,
                    horizontal: 6,
                  ),
                  decoration: BoxDecoration(
                    color: isNow
                        ? Colors.white.withOpacity(0.25)
                        : Colors.white.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isNow
                          ? Colors.white.withOpacity(0.5)
                          : Colors.white.withOpacity(0.15),
                      width: isNow ? 2 : 1,
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        isNow ? 'Bây giờ' : DateFormat('HH:mm').format(time),
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Icon(
                        _getWeatherIcon(
                          (index < hourlyWeatherCode.length)
                              ? hourlyWeatherCode[index]
                              : 0,
                        ),
                        size: 24,
                        color: Colors.white,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${(index < hourlyTemp.length) ? hourlyTemp[index].toStringAsFixed(0) : '--'}°',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      if (index < hourlyPrecipitation.length &&
                          hourlyPrecipitation[index] > 0)
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.water_drop,
                                size: 8,
                                color: Colors.white70,
                              ),
                              const SizedBox(width: 2),
                              Text(
                                hourlyPrecipitation[index].toStringAsFixed(1),
                                style: const TextStyle(
                                  fontSize: 8,
                                  color: Colors.white70,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  LineChartData _buildChartData() {
    return LineChartData(
      gridData: FlGridData(
        show: true,
        drawVerticalLine: true,
        horizontalInterval: 5,
        verticalInterval: 1,
        getDrawingHorizontalLine: (value) {
          return FlLine(
            color: Colors.white.withOpacity(0.06),
            strokeWidth: 0.8,
            dashArray: [8, 4],
          );
        },
        getDrawingVerticalLine: (value) {
          // Chỉ vẽ vertical line mỗi 3 giờ
          final index = value.toInt();
          if (index % 3 == 0) {
            return FlLine(
              color: Colors.white.withOpacity(0.1),
              strokeWidth: 0.8,
              dashArray: [4, 4],
            );
          }
          return const FlLine(color: Colors.transparent);
        },
      ),
      titlesData: FlTitlesData(
        show: true,
        rightTitles: const AxisTitles(
          sideTitles: SideTitles(showTitles: false),
        ),
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 70,
            interval: 1,
            getTitlesWidget: (value, meta) {
              final index = value.toInt();
              if (index >= 0 && index < hourlyTime.length) {
                try {
                  final timeStr = hourlyTime[index];
                  final time = DateTime.parse(timeStr);

                  // Chỉ hiển thị icon mỗi 3 giờ
                  if (index % 3 == 0) {
                    final weatherIcon = _getWeatherIcon(
                      index < hourlyWeatherCode.length
                          ? hourlyWeatherCode[index]
                          : 0,
                    );
                    final temp = hourlyTemp[index];
                    final tempColor = WeatherHelpers.getTemperatureColor(temp);

                    return Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            weatherIcon,
                            size: 24,
                            color: tempColor.withOpacity(0.9),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            DateFormat('HH:mm').format(time),
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            '${temp.toStringAsFixed(0)}°',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: tempColor,
                            ),
                          ),
                        ],
                      ),
                    );
                  } else {
                    // Hiển thị chỉ giờ cho các điểm khác
                    return Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        DateFormat('HH').format(time),
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.white.withOpacity(0.5),
                        ),
                      ),
                    );
                  }
                } catch (e) {
                  return const SizedBox.shrink();
                }
              }
              return const SizedBox.shrink();
            },
          ),
        ),
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 50,
            interval: 5,
            getTitlesWidget: (value, meta) {
              return Padding(
                padding: const EdgeInsets.only(right: 4),
                child: Text(
                  '${value.toInt()}°',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.right,
                ),
              );
            },
          ),
        ),
      ),
      borderData: FlBorderData(
        show: true,
        border: Border.all(color: Colors.white.withOpacity(0.15), width: 1.5),
      ),
      lineTouchData: LineTouchData(
        enabled: true,
        touchTooltipData: LineTouchTooltipData(
          getTooltipColor: (touchedSpot) {
            return Colors.black.withOpacity(0.75);
          },
          tooltipPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 12,
          ),
          tooltipMargin: 12,
          tooltipBorder: BorderSide(
            color: Colors.white.withOpacity(0.5),
            width: 1.5,
          ),
          getTooltipItems: (touchedSpots) {
            return touchedSpots.map((spot) {
              final index = spot.x.toInt();
              if (index >= 0 && index < hourlyTime.length) {
                final timeStr = hourlyTime[index];
                final time = DateTime.parse(timeStr);
                final temp = hourlyTemp[index];
                final precipitation = index < hourlyPrecipitation.length
                    ? hourlyPrecipitation[index]
                    : 0.0;
                final weatherCode = index < hourlyWeatherCode.length
                    ? hourlyWeatherCode[index]
                    : 0;
                final tempColor = WeatherHelpers.getTemperatureColor(temp);

                // Giả lập độ ẩm
                final humidity = 60 + (temp / 2).round();

                return LineTooltipItem(
                  '${DateFormat('HH:mm, dd/MM').format(time)}\n\n',
                  const TextStyle(
                    color: Colors.white70,
                    fontWeight: FontWeight.w600,
                    fontSize: 11,
                  ),
                  children: [
                    TextSpan(
                      text: 'Nhiệt độ: ${temp.toStringAsFixed(1)}°C  ',
                      style: TextStyle(
                        color: tempColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        shadows: [
                          Shadow(
                            color: tempColor.withOpacity(0.8),
                            blurRadius: 6,
                          ),
                        ],
                      ),
                    ),
                    TextSpan(
                      text: 'Độ ẩm: $humidity%\n',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                    if (precipitation > 0)
                      TextSpan(
                        text: '${precipitation.toStringAsFixed(1)}mm\n',
                        style: const TextStyle(
                          color: Colors.lightBlueAccent,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    TextSpan(
                      text: '\n${_getWeatherDescription(weatherCode)}',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontWeight: FontWeight.w500,
                        fontSize: 10,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                );
              }
              return null;
            }).toList();
          },
        ),
        touchCallback: (FlTouchEvent event, LineTouchResponse? response) {},
        handleBuiltInTouches: true,
        getTouchedSpotIndicator: (barData, spotIndexes) {
          return spotIndexes.map((spotIndex) {
            final temp = hourlyTemp[spotIndex];
            final tempColor = WeatherHelpers.getTemperatureColor(temp);
            return TouchedSpotIndicatorData(
              FlLine(
                color: tempColor.withOpacity(0.6),
                strokeWidth: 3,
                dashArray: [6, 3],
              ),
              FlDotData(
                show: true,
                getDotPainter: (spot, percent, barData, index) {
                  return FlDotCirclePainter(
                    radius: 10,
                    color: Colors.white,
                    strokeWidth: 4,
                    strokeColor: tempColor,
                  );
                },
              ),
            );
          }).toList();
        },
      ),
      lineBarsData: [
        // Temperature line with gradient
        LineChartBarData(
          spots: List.generate(
            hourlyTemp.length,
            (index) => FlSpot(index.toDouble(), hourlyTemp[index]),
          ),
          isCurved: true,
          curveSmoothness: 0.45,
          preventCurveOverShooting: true,
          gradient: const LinearGradient(
            colors: [
              Colors.blue,
              Colors.cyan,
              Colors.amber,
              Colors.orange,
              Colors.deepOrange,
              Colors.red,
            ],
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
          ),
          barWidth: 5,
          isStrokeCapRound: true,
          isStrokeJoinRound: true,
          dotData: FlDotData(
            show: true,
            getDotPainter: (spot, percent, barData, index) {
              final temp = hourlyTemp[index];
              final tempColor = WeatherHelpers.getTemperatureColor(temp);
              return FlDotCirclePainter(
                radius: 6,
                color: Colors.white,
                strokeWidth: 3,
                strokeColor: tempColor,
              );
            },
          ),
          belowBarData: BarAreaData(
            show: true,
            gradient: LinearGradient(
              colors: [
                Colors.orange.withOpacity(0.4),
                Colors.orange.withOpacity(0.2),
                Colors.orange.withOpacity(0.05),
                Colors.transparent,
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: const [0.0, 0.3, 0.7, 1.0],
            ),
          ),
          shadow: const Shadow(
            color: Colors.orange,
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ),
      ],
      minY: (hourlyTemp.reduce((a, b) => a < b ? a : b) - 5).floorToDouble(),
      maxY: (hourlyTemp.reduce((a, b) => a > b ? a : b) + 5).ceilToDouble(),
    );
  }
}
