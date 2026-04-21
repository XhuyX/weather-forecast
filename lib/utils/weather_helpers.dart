import 'package:flutter/material.dart';
import '../weather_service.dart';

/// Helper utilities cho Weather Screen
class WeatherHelpers {
  /// Lấy icon AQI
  static IconData getAQIIcon(AQICategory category) {
    switch (category) {
      case AQICategory.good:
        return Icons.check_circle;
      case AQICategory.moderate:
        return Icons.info;
      case AQICategory.unhealthySensitive:
        return Icons.warning_amber;
      case AQICategory.unhealthy:
        return Icons.warning;
      case AQICategory.veryUnhealthy:
        return Icons.dangerous;
      default:
        return Icons.error;
    }
  }

  /// Lấy màu AQI
  static Color getAQIColor(AQICategory category) {
    switch (category) {
      case AQICategory.good:
        return Colors.green;
      case AQICategory.moderate:
        return Colors.yellow.shade700;
      case AQICategory.unhealthySensitive:
        return Colors.orange;
      case AQICategory.unhealthy:
        return Colors.red;
      case AQICategory.veryUnhealthy:
        return Colors.purple;
      default:
        return Colors.brown.shade900;
    }
  }

  /// Lấy màu nhiệt độ
  static Color getTemperatureColor(double temp) {
    if (temp < 10) return Colors.blue.shade300;
    if (temp < 20) return Colors.cyan;
    if (temp < 25) return Colors.amber;
    if (temp < 30) return Colors.orange;
    if (temp < 35) return Colors.deepOrange;
    return Colors.red;
  }

  /// Tạo gradient colors từ danh sách nhiệt độ
  static List<Color> getTemperatureGradient(List<double> temps) {
    if (temps.isEmpty) return [Colors.orange, Colors.red];
    
    final minTemp = temps.reduce((a, b) => a < b ? a : b);
    final maxTemp = temps.reduce((a, b) => a > b ? a : b);
    
    List<Color> colors = [];
    if (minTemp < 15) colors.add(Colors.blue);
    if (minTemp < 20 || maxTemp >= 15) colors.add(Colors.cyan);
    if (minTemp < 25 || maxTemp >= 20) colors.add(Colors.amber);
    if (minTemp < 30 || maxTemp >= 25) colors.add(Colors.orange);
    if (maxTemp >= 30) colors.add(Colors.deepOrange);
    if (maxTemp >= 35) colors.add(Colors.red);
    
    if (colors.isEmpty) {
      colors = [Colors.amber, Colors.orange];
    }
    
    return colors;
  }
}
