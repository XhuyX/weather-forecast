import 'package:flutter/material.dart';
import '../weather_service.dart'; // Import AQICategory từ weather_service

/// Service quản lý theme và màu sắc theo thời gian
/// Đảm bảo tính nhất quán về mặt thẩm mỹ trong toàn bộ app
class ThemeService {
  /// Lấy theme colors dựa trên thời gian trong ngày
  static TimeBasedTheme getThemeByTime() {
    final hour = DateTime.now().hour;
    
    // Sáng sớm (5h - 8h): Xanh nhạt, vàng nhạt - tươi mát
    if (hour >= 5 && hour < 8) {
      return TimeBasedTheme(
        primaryGradient: [Color(0xFFBBDEFB), Color(0xFFFFF59D)], // Xanh sáng hơn -> Vàng
        primaryColor: Color(0xFF2196F3), // Xanh đậm hơn
        secondaryColor: Color(0xFFFFC107), // Vàng đậm
        cardColor: Colors.white,
        textColor: Color(0xFF0D47A1), // Xanh rất đậm - tương phản cao
        accentColor: Color(0xFF1976D2), // Xanh đậm
        name: 'Sáng sớm',
      );
    }
    // Sáng (8h - 11h): Vàng, cam nhạt - năng động
    else if (hour >= 8 && hour < 11) {
      return TimeBasedTheme(
        primaryGradient: [Color(0xFFFFEB3B), Color(0xFFFFCC80)], // Vàng đậm -> Cam
        primaryColor: Color(0xFFF57C00), // Cam đậm
        secondaryColor: Color(0xFFFF9800), // Cam
        cardColor: Colors.white,
        textColor: Color(0xFFBF360C), // Đỏ cam đậm - tương phản cao
        accentColor: Color(0xFFE65100),
        name: 'Buổi sáng',
      );
    }
    // Trưa (11h - 14h): Cam, vàng đậm - nắng nóng
    else if (hour >= 11 && hour < 14) {
      return TimeBasedTheme(
        primaryGradient: [Color(0xFFFF9800), Color(0xFFFFAB91)], // Cam đậm -> Đỏ nhạt
        primaryColor: Color(0xFFE65100), // Cam đỏ đậm
        secondaryColor: Color(0xFFFF5722), // Đỏ cam
        cardColor: Colors.white,
        textColor: Color(0xFFBF360C), // Đỏ đậm - tương phản cao
        accentColor: Color(0xFFD84315),
        name: 'Buổi trưa',
      );
    }
    // Chiều (14h - 17h): Cam đỏ, hồng - ấm áp
    else if (hour >= 14 && hour < 17) {
      return TimeBasedTheme(
        primaryGradient: [Color(0xFFFF7043), Color(0xFFF48FB1)], // Cam đỏ -> Hồng
        primaryColor: Color(0xFFD84315), // Đỏ cam đậm
        secondaryColor: Color(0xFFE91E63), // Hồng đậm
        cardColor: Colors.white,
        textColor: Color(0xFF880E4F), // Hồng đậm - tương phản cao
        accentColor: Color(0xFFC2185B),
        name: 'Buổi chiều',
      );
    }
    // Chiều tối (17h - 19h): Tím, xanh đậm - hoàng hôn
    else if (hour >= 17 && hour < 19) {
      return TimeBasedTheme(
        primaryGradient: [Color(0xFFBA68C8), Color(0xFF64B5F6)], // Tím -> Xanh
        primaryColor: Color(0xFF7B1FA2), // Tím đậm
        secondaryColor: Color(0xFF1976D2), // Xanh đậm
        cardColor: Colors.white,
        textColor: Color(0xFF4A148C), // Tím rất đậm - tương phản cao
        accentColor: Color(0xFF6A1B9A),
        name: 'Hoàng hôn',
      );
    }
    // Tối (19h - 22h): Xanh đậm, tím - đêm - Theme tối với gradient đẹp
    else if (hour >= 19 && hour < 22) {
      return TimeBasedTheme(
        primaryGradient: [
          Color(0xFF283593), // Xanh đậm
          Color(0xFF3949AB), // Xanh trung bình
          Color(0xFF5C6BC0), // Xanh nhạt hơn
        ],
        primaryColor: Color(0xFF283593), // Xanh đậm
        secondaryColor: Color(0xFF5C6BC0), // Xanh nhạt
        cardColor: Color(0xFF1E1E3E), // Xanh đen đậm nhưng sáng hơn một chút
        textColor: Colors.white, // Trắng - dễ đọc trên nền tối
        accentColor: Color(0xFF7986CB), // Xanh nhạt để làm accent
        name: 'Buổi tối',
      );
    }
    // Đêm khuya (22h - 5h): Đen, xanh đậm - tối với gradient mềm mại
    else {
      return TimeBasedTheme(
        primaryGradient: [
          Color(0xFF1A1A2E), // Xanh đen đậm
          Color(0xFF2D2D44), // Xanh đen trung bình
          Color(0xFF3D3D5C), // Xanh đen nhạt hơn
        ],
        primaryColor: Color(0xFF1A1A2E), // Xanh đen đậm
        secondaryColor: Color(0xFF3D3D5C), // Xanh đen nhạt
        cardColor: Color(0xFF1E1E2E), // Đen xám đậm nhưng sáng hơn một chút
        textColor: Colors.white, // Trắng - dễ đọc trên nền tối
        accentColor: Color(0xFF546E7A), // Xám xanh nhạt để làm accent
        name: 'Đêm khuya',
      );
    }
  }

  /// Lấy màu cho card dựa trên theme
  static Color getCardColor(TimeBasedTheme theme) {
    return theme.cardColor;
  }

  /// Lấy màu text dựa trên theme
  static Color getTextColor(TimeBasedTheme theme) {
    return theme.textColor;
  }

  /// Lấy màu cho icon thời tiết dựa trên weather code và theme
  static Color getWeatherIconColor(int weatherCode, TimeBasedTheme theme) {
    List<int> rainCodes = [51, 53, 55, 61, 63, 65, 80, 81, 82, 95, 96, 99];
    List<int> sunnyCodes = [0, 1];
    
    if (rainCodes.contains(weatherCode)) {
      return theme.accentColor.withOpacity(0.8);
    } else if (sunnyCodes.contains(weatherCode)) {
      return theme.secondaryColor;
    }
    return theme.primaryColor;
  }

  /// Lấy màu cho AQI card dựa trên category và theme
  static Color getAQICardColor(AQICategory category, TimeBasedTheme theme) {
    switch (category) {
      case AQICategory.good:
        return Color(0xFF4CAF50); // Xanh lá - giữ nguyên
      case AQICategory.moderate:
        return theme.secondaryColor.withOpacity(0.8); // Dùng màu theme
      case AQICategory.unhealthySensitive:
        return theme.accentColor; // Dùng màu accent
      case AQICategory.unhealthy:
        return Color(0xFFF44336); // Đỏ - giữ nguyên cho cảnh báo
      case AQICategory.veryUnhealthy:
        return Color(0xFF9C27B0); // Tím - giữ nguyên cho cảnh báo
      default:
        return theme.primaryColor.withOpacity(0.5);
    }
  }
}

/// Model cho theme theo thời gian
class TimeBasedTheme {
  final List<Color> primaryGradient;
  final Color primaryColor;
  final Color secondaryColor;
  final Color cardColor;
  final Color textColor;
  final Color accentColor;
  final String name;

  TimeBasedTheme({
    required this.primaryGradient,
    required this.primaryColor,
    required this.secondaryColor,
    required this.cardColor,
    required this.textColor,
    required this.accentColor,
    required this.name,
  });
}


