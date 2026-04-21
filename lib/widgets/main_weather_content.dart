import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../weather_service.dart';
import '../services/theme_service.dart';
import '../widgets/weather_animation.dart';
import '../widgets/weather_info_card.dart';
import '../utils/weather_helpers.dart'; // Đừng quên import file này!

/// Widget hiển thị nội dung thời tiết chính (nhiệt độ, info cards, AQI)
class MainWeatherContent extends StatelessWidget {
  final WeatherData data;
  final double? heatIndex;
  final String? heatWarning;
  final TimeBasedTheme theme;

  const MainWeatherContent({
    super.key,
    required this.data,
    this.heatIndex,
    this.heatWarning,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Card nhiệt độ chính
        _buildMainTemperatureCard(),

        const SizedBox(height: 16),

        // Card UV, Humidity, Sunrise
        _buildInfoCardsRow(),

        // Card AQI (Chỉ hiện khi có dữ liệu)
        if (data.aqi != null) ...[
          const SizedBox(height: 16), // Thêm khoảng cách cho thoáng
          _buildAQICard(),
        ],
      ],
    );
  }

  Widget _buildMainTemperatureCard() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(
        horizontal: 16,
      ), // Sửa margin thống nhất
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.3), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        // Căn đều các phần tử theo chiều dọc để card cân đối hơn
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          // Location
          if (data.locationName != null)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.location_on, color: Colors.white, size: 20),
                const SizedBox(width: 4),
                Text(
                  data.locationName!,
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white.withOpacity(0.9),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),

          if (data.locationName != null) const SizedBox(height: 12),

          // Weather description
          Text(
            data.weatherDescription,
            style: TextStyle(
              fontSize: 18,
              color: Colors.white.withOpacity(0.95),
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: 16),

          // Weather animation
          SizedBox(
            width: 200,
            height: 160, // Giảm chiều cao chút để icon trông đỡ lọt thỏm
            child: WeatherAnimation(
              weatherCode: data.dailyWeatherCode,
              size: 100, // Tăng kích thước icon lên chút cho cân đối
            ),
          ),

          const SizedBox(height: 16),

          // Temperature
          Text(
            "${data.currentTemp.toStringAsFixed(1)}°C",
            style: const TextStyle(
              fontSize: 64,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              height: 1.0, // Giảm height line để số không bị đẩy quá cao
            ),
          ),

          // Feels like và Heat Index
          if (heatIndex != null && heatIndex! > data.feelsLikeTemp)
            Column(
              children: [
                Text(
                  "Cảm giác như ${data.feelsLikeTemp.toStringAsFixed(1)}°C",
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white.withOpacity(0.85),
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.3), // Nền đỏ cảnh báo
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.white.withOpacity(0.2)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.whatshot, size: 16, color: Colors.white),
                      const SizedBox(width: 4),
                      Text(
                        "Heat Index: ${heatIndex!.toStringAsFixed(1)}°C",
                        style: const TextStyle(
                          fontSize: 13,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            )
          else
            Text(
              "Cảm giác như ${data.feelsLikeTemp.toStringAsFixed(1)}°C",
              style: TextStyle(
                fontSize: 14,
                color: Colors.white.withOpacity(0.85),
              ),
            ),

          const SizedBox(height: 16),

          // Min/Max temp
          Row(
            // Dùng Row thay vì Text nối chuỗi để dễ căn chỉnh hơn
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.arrow_upward, color: Colors.white70, size: 16),
              const SizedBox(width: 4),
              Text(
                "${data.maxTemp.toStringAsFixed(1)}°",
                style: const TextStyle(fontSize: 16, color: Colors.white),
              ),
              const SizedBox(width: 16),
              const Icon(Icons.arrow_downward, color: Colors.white70, size: 16),
              const SizedBox(width: 4),
              Text(
                "${data.minTemp.toStringAsFixed(1)}°",
                style: const TextStyle(fontSize: 16, color: Colors.white70),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCardsRow() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          // UV Index
          Expanded(
            child: WeatherInfoCard(
              icon: Icons.wb_sunny,
              label: 'UV Index',
              value: data.uvIndex != null
                  ? data.uvIndex!.toStringAsFixed(1)
                  : '--',
              iconColor: data.uvIndexColor,
            ),
          ),
          const SizedBox(width: 12),
          // Humidity
          Expanded(
            child: WeatherInfoCard(
              icon: Icons.water_drop,
              label: 'Độ ẩm',
              value: data.humidity != null
                  ? '${data.humidity!.toStringAsFixed(0)}%'
                  : '--',
              iconColor: Colors
                  .blueAccent, // Màu xanh nước biển hợp lý hơn accentColor
            ),
          ),
          const SizedBox(width: 12),
          // Logic thông minh: Nóng quá thì hiện Heat Index, Mát thì hiện Mặt trời mọc
          Expanded(
            child: heatIndex != null && heatIndex! > 32
                ? WeatherInfoCard(
                    icon: Icons.whatshot,
                    label: 'Heat Index',
                    value: heatIndex!.toStringAsFixed(1),
                    iconColor: Colors.red,
                  )
                : WeatherInfoCard(
                    icon: Icons.wb_twilight,
                    label: 'Mọc lúc',
                    value: data.sunrise != null
                        ? DateFormat('HH:mm').format(data.sunrise!)
                        : '--',
                    iconColor: Colors.orange,
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildAQICard() {
    // Sử dụng Helper để lấy màu và icon
    final aqiColor = WeatherHelpers.getAQIColor(data.aqiCategory);
    final aqiIcon = WeatherHelpers.getAQIIcon(data.aqiCategory);

    return Container(
      width: double.infinity,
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
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: aqiColor, // Dùng màu từ Helper
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              aqiIcon, // Dùng icon từ Helper
              size: 32,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Chất lượng không khí",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${data.aqi}',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        data.aqiLabel,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.white,
                          fontWeight: FontWeight.w500,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
