import 'package:flutter/material.dart';
import '../weather_service.dart';
import '../services/theme_service.dart';
import 'weather_animation.dart';

/// Widget hiển thị card nhiệt độ chính
/// Đã tối ưu layout và tích hợp WeatherAnimation mới
class WeatherMainCard extends StatelessWidget {
  final WeatherData data;
  final double? heatIndex;
  final String? heatWarning;
  final TimeBasedTheme theme;

  const WeatherMainCard({
    super.key,
    required this.data,
    this.heatIndex,
    this.heatWarning,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      // Giới hạn chiều cao tối thiểu để card không bị co lại quá mức
      constraints: const BoxConstraints(minHeight: 400),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(24),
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
        // Quan trọng: Căn đều khoảng cách giữa các phần tử
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          // 1. Location & Description
          Column(
            children: [
              if (data.locationName != null)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.location_on,
                      color: Colors.white,
                      size: 20,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      data.locationName!,
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.white.withOpacity(0.95),
                        fontWeight: FontWeight.w600,
                        shadows: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.3),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              const SizedBox(height: 8),
              Text(
                data.weatherDescription,
                style: TextStyle(
                  fontSize: 18,
                  color: Colors.white.withOpacity(0.9),
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),

          // 2. Weather Animation (Icon động)
          // Không cần WeatherParticles ở đây vì WeatherAnimation mới đã có hiệu ứng nội tại
          SizedBox(
            width: 200,
            height: 160,
            child: Center(
              child: WeatherAnimation(
                weatherCode: data.dailyWeatherCode,
                size: 110, // Kích thước icon lớn hơn chút cho cân đối
              ),
            ),
          ),

          // 3. Nhiệt độ chính
          Text(
            "${data.currentTemp.toStringAsFixed(0)}°", // Bỏ số thập phân cho gọn, giống Apple Weather
            style: TextStyle(
              fontSize: 80, // Font to hơn
              fontWeight: FontWeight.w300, // Mảnh hơn cho sang
              color: Colors.white,
              height: 1.0, // Fix lỗi padding font
              shadows: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
          ),

          // 4. Cảm giác thực / Heat Index
          if (heatIndex != null && heatIndex! > data.feelsLikeTemp)
            // Trường hợp Nóng nguy hiểm
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.25), // Nền đỏ cảnh báo
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.red.withOpacity(0.4)),
              ),
              child: Column(
                children: [
                  Text(
                    "Cảm giác thực: ${data.feelsLikeTemp.toStringAsFixed(1)}°",
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.white.withOpacity(0.9),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.warning_amber_rounded,
                        size: 16,
                        color: Colors.yellowAccent,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        "Heat Index: ${heatIndex!.toStringAsFixed(1)}°",
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            )
          else
            // Trường hợp bình thường
            Text(
              "Cảm giác như ${data.feelsLikeTemp.toStringAsFixed(1)}°",
              style: TextStyle(
                fontSize: 16,
                color: Colors.white.withOpacity(0.9),
                fontWeight: FontWeight.w500,
              ),
            ),

          // 5. Min/Max Temp Row (Thay cho text dài dòng)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Max
              Row(
                children: [
                  const Icon(
                    Icons.arrow_upward_rounded,
                    color: Colors.white,
                    size: 18,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    "${data.maxTemp.toStringAsFixed(0)}°",
                    style: const TextStyle(
                      fontSize: 18,
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              // Divider
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
                width: 1,
                height: 20,
                color: Colors.white.withOpacity(0.3),
              ),
              // Min
              Row(
                children: [
                  Icon(
                    Icons.arrow_downward_rounded,
                    color: Colors.white.withOpacity(0.7),
                    size: 18,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    "${data.minTemp.toStringAsFixed(0)}°",
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.white.withOpacity(0.7), // Min mờ hơn chút
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
