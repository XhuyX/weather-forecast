import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../weather_service.dart';
import '../services/theme_service.dart';
import '../widgets/weather_info_card.dart'; // Import widget tái sử dụng

class WeatherInfoCards extends StatelessWidget {
  final WeatherData data;
  final double? heatIndex;
  final TimeBasedTheme theme;

  const WeatherInfoCards({
    super.key,
    required this.data,
    this.heatIndex,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start, // Căn hàng ngang đều nhau
        children: [
          // 1. UV Index
          Expanded(
            child: WeatherInfoCard(
              icon: Icons.wb_sunny_rounded,
              label: 'UV Index',
              value: data.uvIndex != null
                  ? data.uvIndex!.toStringAsFixed(1)
                  : '--',
              subtitle: data.uvIndex != null ? data.uvIndexLabel : null,
              iconColor: data.uvIndexColor, // Màu động theo mức độ UV
            ),
          ),

          const SizedBox(width: 12),

          // 2. Humidity
          Expanded(
            child: WeatherInfoCard(
              icon: Icons.water_drop_rounded,
              label: 'Độ ẩm',
              value: data.humidity != null
                  ? '${data.humidity!.toStringAsFixed(0)}%'
                  : '--',
              iconColor: Colors.blueAccent, // Màu cố định cho nước
            ),
          ),

          const SizedBox(width: 12),

          // 3. Heat Index HOẶC Sunrise (Logic thông minh)
          Expanded(
            child: heatIndex != null && heatIndex! > 32
                ? WeatherInfoCard(
                    icon: Icons.thermostat_rounded,
                    label: 'Heat Index',
                    value: heatIndex!.toStringAsFixed(1),
                    subtitle: 'Cảm nhận',
                    iconColor: Colors.redAccent,
                  )
                : WeatherInfoCard(
                    icon: Icons.wb_twilight_rounded,
                    label: 'Mọc lúc',
                    value: data.sunrise != null
                        ? DateFormat('HH:mm').format(data.sunrise!)
                        : '--',
                    iconColor: Colors.orangeAccent,
                  ),
          ),
        ],
      ),
    );
  }
}
