import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../utils/weather_icons.dart';

/// Widget hiển thị các card dự báo theo giờ
class HourlyForecastCards extends StatelessWidget {
  final List<String> hourlyTime;
  final List<double> hourlyTemp;
  final List<int> hourlyWeatherCode;

  const HourlyForecastCards({
    super.key,
    required this.hourlyTime,
    required this.hourlyTemp,
    required this.hourlyWeatherCode,
  });

  @override
  Widget build(BuildContext context) {
    if (hourlyTemp.isEmpty) return const SizedBox.shrink();

    final displayCount = hourlyTemp.length > 12 ? 12 : hourlyTemp.length;

    return SizedBox(
      height: 100,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: displayCount,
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
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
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
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 6),
                Icon(
                  WeatherIcons.getWeatherIcon(
                    (index < hourlyWeatherCode.length)
                        ? hourlyWeatherCode[index]
                        : 0,
                  ),
                  size: 26,
                  color: Colors.white,
                ),
                const SizedBox(height: 6),
                Text(
                  '${hourlyTemp[index].toStringAsFixed(0)}°',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

