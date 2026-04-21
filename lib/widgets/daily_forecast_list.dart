import 'package:flutter/material.dart';
import '../weather_service.dart';

/// Widget hiển thị danh sách dự báo 7 ngày
class DailyForecastList extends StatelessWidget {
  final List<DailyForecast> dailyForecast;

  const DailyForecastList({
    super.key,
    required this.dailyForecast,
  });

  @override
  Widget build(BuildContext context) {
    if (dailyForecast.isEmpty) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withOpacity(0.25),
          width: 1,
        ),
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
          const Text(
            "Dự báo 7 ngày",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          ...dailyForecast.asMap().entries.map((entry) {
            final index = entry.key;
            final forecast = entry.value;
            final isToday = index == 0;

            return Container(
              margin: EdgeInsets.only(
                bottom: index < dailyForecast.length - 1 ? 12 : 0,
              ),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isToday
                    ? Colors.white.withOpacity(0.2)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
                border: isToday
                    ? Border.all(
                        color: Colors.white.withOpacity(0.4),
                        width: 2,
                      )
                    : null,
              ),
              child: Row(
                children: [
                  SizedBox(
                    width: 60,
                    child: Text(
                      isToday ? 'Hôm nay' : forecast.dayName,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Icon(
                    forecast.weatherIcon,
                    size: 32,
                    color: Colors.white,
                  ),
                  const Spacer(),
                  Row(
                    children: [
                      const Icon(Icons.arrow_upward,
                          size: 14, color: Colors.white70),
                      const SizedBox(width: 2),
                      Text(
                        '${forecast.maxTemp.toStringAsFixed(0)}°',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 12),
                  Row(
                    children: [
                      const Icon(Icons.arrow_downward,
                          size: 14, color: Colors.white70),
                      const SizedBox(width: 2),
                      Text(
                        '${forecast.minTemp.toStringAsFixed(0)}°',
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
