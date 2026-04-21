import 'package:flutter/material.dart';

/// Utility class để map weather code và conditions thành Material Icons
class WeatherIcons {
  /// Lấy icon dựa trên weather code
  static IconData getWeatherIcon(int weatherCode) {
    if (weatherCode <= 3) return Icons.wb_sunny;
    if (weatherCode >= 45 && weatherCode <= 48) return Icons.foggy;
    if (weatherCode >= 51 && weatherCode <= 67) return Icons.grain;
    if (weatherCode >= 71 && weatherCode <= 77) return Icons.ac_unit;
    if (weatherCode >= 80 && weatherCode <= 99) return Icons.thunderstorm;
    return Icons.cloud;
  }

  /// Lấy icon cho mô tả thời tiết
  static IconData getWeatherDescriptionIcon(int code) {
    if (code == 0) return Icons.wb_sunny;
    if (code == 1) return Icons.wb_cloudy;
    if (code == 2) return Icons.cloud;
    if (code == 3) return Icons.cloud_queue;
    if (code >= 45 && code <= 48) return Icons.foggy;
    if (code >= 51 && code <= 55) return Icons.grain;
    if (code >= 61 && code <= 65) return Icons.grain;
    if (code >= 71 && code <= 77) return Icons.ac_unit;
    if (code >= 80 && code <= 82) return Icons.grain;
    if (code >= 85 && code <= 86) return Icons.ac_unit;
    if (code >= 95 && code <= 99) return Icons.thunderstorm;
    return Icons.wb_cloudy;
  }

  /// Lấy icon cho cảnh báo
  static IconData getAlertIcon(String alertType) {
    switch (alertType) {
      case 'air_quality':
        return Icons.air;
      case 'high_temp':
        return Icons.whatshot;
      case 'rain':
        return Icons.umbrella;
      case 'uv':
        return Icons.wb_sunny;
      case 'morning':
        return Icons.wb_twilight;
      case 'evening':
        return Icons.nightlight;
      case 'summary':
        return Icons.nightlight_round;
      default:
        return Icons.notifications;
    }
  }

  /// Lấy mô tả thời tiết với icon name (không dùng emoji)
  static String getWeatherDescription(int code) {
    if (code == 0) return 'Trời quang đãng';
    if (code == 1) return 'Trời ít mây';
    if (code == 2) return 'Trời có mây';
    if (code == 3) return 'Trời nhiều mây';
    if (code >= 45 && code <= 48) return 'Có sương mù';
    if (code >= 51 && code <= 55) return 'Mưa phùn';
    if (code >= 61 && code <= 65) return 'Mưa';
    if (code >= 71 && code <= 77) return 'Tuyết';
    if (code >= 80 && code <= 82) return 'Mưa rào';
    if (code >= 85 && code <= 86) return 'Tuyết rào';
    if (code >= 95 && code <= 99) return 'Giông bão';
    return 'Thời tiết bình thường';
  }
}

