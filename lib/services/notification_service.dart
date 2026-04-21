import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../weather_service.dart';
import '../utils/weather_icons.dart';

/// Service chuyên xử lý notifications với Icons thay vì emoji
class NotificationService {
  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  /// Khởi tạo notification service
  Future<void> initialize() async {
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    
    const InitializationSettings initSettings =
        InitializationSettings(android: androidSettings);
    
    await _notifications.initialize(initSettings);
    
    // Request permission cho Android 13+
    final AndroidFlutterLocalNotificationsPlugin? androidImplementation =
        _notifications.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    
    if (androidImplementation != null) {
      await androidImplementation.requestNotificationsPermission();
    }
  }

  /// Gửi notification ngay lập tức (khi user nhấn nút)
  Future<void> sendImmediateNotification(WeatherData data) async {
    final notification = _buildImmediateNotification(data);
    await _showNotification(notification);
  }

  /// Gửi notification thông minh (theo giờ và điều kiện)
  Future<void> sendSmartNotification(WeatherData data) async {
    final notification = _buildSmartNotification(data);
    if (notification != null) {
      await _showNotification(notification);
    }
  }

  /// Build notification cho immediate (khi nhấn nút)
  NotificationContent _buildImmediateNotification(WeatherData data) {
    final hour = DateTime.now().hour;
    
    // Kiểm tra các cảnh báo quan trọng trước
    if (data.aqi != null && data.aqi! > 150) {
      return NotificationContent(
        title: "Chất lượng không khí",
        body: "AQI ${data.aqi} (${data.aqiLabel}). ${data.aqi! > 200 ? 'Rất xấu - hạn chế ra ngoài!' : 'Nên đeo khẩu trang khi ra ngoài.'}",
        icon: WeatherIcons.getAlertIcon('air_quality'),
      );
    }
    
    if (data.maxTemp >= 35) {
      return NotificationContent(
        title: "Nhiệt độ cao",
        body: "Nắng nóng ${data.maxTemp.toStringAsFixed(0)}°C. Uống đủ nước và tránh nắng!",
        icon: WeatherIcons.getAlertIcon('high_temp'),
      );
    }
    
    if (_hasHighRainChance(data)) {
      return NotificationContent(
        title: "Khả năng mưa",
        body: "Có khả năng mưa hôm nay. Nhớ mang theo ô nhé!",
        icon: WeatherIcons.getAlertIcon('rain'),
      );
    }
    
    if (data.uvIndex != null && data.uvIndex! > 7) {
      return NotificationContent(
        title: "UV cao",
        body: "Chỉ số UV ${data.uvIndex!.toStringAsFixed(1)} (${data.uvIndexLabel}). Bôi kem chống nắng!",
        icon: WeatherIcons.getAlertIcon('uv'),
      );
    }
    
    // Thông báo tổng quan
    final tomorrow = data.dailyForecast.length > 1 ? data.dailyForecast[1] : null;
    final timeIcon = hour < 12 
        ? WeatherIcons.getAlertIcon('morning')
        : (hour < 18 
            ? Icons.wb_cloudy 
            : WeatherIcons.getAlertIcon('evening'));
    
    String title = hour < 12 
        ? "Thời tiết hôm nay" 
        : (hour < 18 ? "Thời tiết" : "Thời tiết tối nay");
    
    String body = "${data.weatherDescription}. Nhiệt độ: ${data.currentTemp.toStringAsFixed(0)}°C (${data.minTemp.toStringAsFixed(0)}°-${data.maxTemp.toStringAsFixed(0)}°C).";
    if (data.aqi != null) {
      body += " AQI: ${data.aqi} (${data.aqiLabel}).";
    }
    if (tomorrow != null) {
      body += " Ngày mai: ${WeatherIcons.getWeatherDescription(tomorrow.weatherCode)}.";
    }
    
    return NotificationContent(
      title: title,
      body: body,
      icon: timeIcon,
    );
  }

  /// Build notification thông minh (theo giờ)
  NotificationContent? _buildSmartNotification(WeatherData data) {
    final now = DateTime.now();
    final hour = now.hour;
    final highRainChance = _hasHighRainChance(data);
    final highSunChance = _hasHighSunChance(data);

    // Sáng sớm (7h - 8h)
    if (hour >= 7 && hour <= 8) {
      if (data.aqi != null && data.aqi! > 100) {
        return NotificationContent(
          title: "Cảnh báo chất lượng không khí",
          body: "Hôm nay AQI ${data.aqi} (${data.aqiLabel}). Nhớ đeo khẩu trang chống bụi mịn khi ra ngoài!",
          icon: WeatherIcons.getAlertIcon('air_quality'),
        );
      } else if (highRainChance) {
        return NotificationContent(
          title: "Dự báo mưa",
          body: "Hôm nay có khả năng mưa cao. Nhớ mang theo ô khi đi làm/đi học nhé!",
          icon: WeatherIcons.getAlertIcon('rain'),
        );
      } else if (data.uvIndex != null && data.uvIndex! > 7) {
        return NotificationContent(
          title: "Cảnh báo UV cao",
          body: "Chỉ số UV ${data.uvIndex!.toStringAsFixed(1)} (${data.uvIndexLabel}). Nhớ đội mũ và bôi kem chống nắng!",
          icon: WeatherIcons.getAlertIcon('uv'),
        );
      } else if (highSunChance) {
        return NotificationContent(
          title: "Dự báo nắng",
          body: "Hôm nay trời nắng. Nhớ đội mũ và uống đủ nước!",
          icon: WeatherIcons.getAlertIcon('uv'),
        );
      } else {
        return NotificationContent(
          title: "Chào buổi sáng",
          body: "${data.weatherDescription}. Nhiệt độ: ${data.maxTemp.toStringAsFixed(0)}°C / ${data.minTemp.toStringAsFixed(0)}°C. Chúc bạn một ngày tốt lành!",
          icon: WeatherIcons.getAlertIcon('morning'),
        );
      }
    }
    
    // Chiều (16h - 17h)
    else if (hour >= 16 && hour <= 17) {
      if (_willRainThisEvening(data)) {
        return NotificationContent(
          title: "Dự báo mưa chiều tối",
          body: "Dự báo ${hour + 1}h có mưa. Mang áo mưa về nhé!",
          icon: WeatherIcons.getAlertIcon('rain'),
        );
      } else if (data.aqi != null && data.aqi! > 150) {
        return NotificationContent(
          title: "Chất lượng không khí xấu",
          body: "AQI hiện tại ${data.aqi} (${data.aqiLabel}). Hạn chế ra ngoài nếu không cần thiết.",
          icon: WeatherIcons.getAlertIcon('air_quality'),
        );
      } else if (highSunChance && data.uvIndex != null && data.uvIndex! > 5) {
        return NotificationContent(
          title: "Nhắc nhở",
          body: "Trời vẫn nắng, UV ${data.uvIndex!.toStringAsFixed(1)}. Nhớ đội mũ khi ra ngoài!",
          icon: WeatherIcons.getAlertIcon('uv'),
        );
      }
    }
    
    // Tối (20h - 21h)
    else if (hour >= 20 && hour <= 21) {
      final tomorrow = data.dailyForecast.length > 1 ? data.dailyForecast[1] : null;
      final tomorrowDesc = tomorrow != null 
          ? WeatherIcons.getWeatherDescription(tomorrow.weatherCode) 
          : '';
      return NotificationContent(
        title: "Tổng kết ngày",
        body: "Hôm nay: ${data.currentTemp.toStringAsFixed(0)}°C. ${data.aqi != null ? 'AQI: ${data.aqi} (${data.aqiLabel}). ' : ''}${tomorrow != null ? 'Ngày mai: $tomorrowDesc. ' : ''}Ngủ ngon nhé!",
        icon: WeatherIcons.getAlertIcon('summary'),
      );
    }
    
    // Các giờ khác: Chỉ thông báo nếu có cảnh báo nghiêm trọng
    else {
      List<int> rainCodes = [51, 53, 55, 61, 63, 65, 80, 81, 82, 95, 96, 99];
      
      if (rainCodes.contains(data.dailyWeatherCode) || highRainChance) {
        return NotificationContent(
          title: "Cảnh báo mưa",
          body: "Trời đang có mưa hoặc khả năng mưa cao. Nhớ mang theo ô khi ra ngoài nhé!",
          icon: WeatherIcons.getAlertIcon('rain'),
        );
      } else if (data.maxTemp >= 35) {
        return NotificationContent(
          title: "Cảnh báo nắng nóng",
          body: "Trời nắng nóng gay gắt (${data.maxTemp.toStringAsFixed(0)}°C). Nhớ uống đủ nước và tránh nắng!",
          icon: WeatherIcons.getAlertIcon('high_temp'),
        );
      } else if (data.aqi != null && data.aqi! > 200) {
        return NotificationContent(
          title: "Cảnh báo chất lượng không khí",
          body: "AQI ${data.aqi} (Rất xấu). Hạn chế ra ngoài!",
          icon: WeatherIcons.getAlertIcon('air_quality'),
        );
      } else if (highSunChance && data.uvIndex != null && data.uvIndex! > 7) {
        return NotificationContent(
          title: "Cảnh báo UV cao",
          body: "Chỉ số UV ${data.uvIndex!.toStringAsFixed(1)} (${data.uvIndexLabel}). Nhớ đội mũ và bôi kem chống nắng!",
          icon: WeatherIcons.getAlertIcon('uv'),
        );
      }
    }
    
    return null;
  }

  /// Hiển thị notification
  Future<void> _showNotification(NotificationContent content) async {
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'weather_channel',
      'Weather Alerts',
      channelDescription: 'Thông báo thời tiết và chất lượng không khí',
      importance: Importance.max,
      priority: Priority.high,
      showWhen: true,
    );
    
    const NotificationDetails platformDetails = NotificationDetails(
      android: androidDetails,
    );

    await _notifications.show(
      DateTime.now().millisecondsSinceEpoch % 100000,
      content.title,
      content.body,
      platformDetails,
    );
  }

  // Helper methods từ WeatherService
  bool _hasHighRainChance(WeatherData data) {
    if (data.hourlyPrecipitation.isEmpty) return false;
    int rainHours = 0;
    for (var precip in data.hourlyPrecipitation.take(12)) {
      if (precip > 0.5) rainHours++;
    }
    return rainHours >= 3;
  }

  bool _hasHighSunChance(WeatherData data) {
    if (data.hourlyWeatherCode.isEmpty) return false;
    int sunHours = 0;
    for (var code in data.hourlyWeatherCode.take(12)) {
      if (code <= 3) sunHours++;
    }
    return sunHours >= 6;
  }

  bool _willRainThisEvening(WeatherData data) {
    if (data.hourlyPrecipitation.isEmpty) return false;
    final currentHour = DateTime.now().hour;
    final endIndex = (currentHour + 4 < data.hourlyPrecipitation.length)
        ? currentHour + 4
        : data.hourlyPrecipitation.length;
    
    for (int i = currentHour; i < endIndex; i++) {
      if (data.hourlyPrecipitation[i] > 0.5) return true;
    }
    return false;
  }
}

/// Model cho notification content
class NotificationContent {
  final String title;
  final String body;
  final IconData icon;

  NotificationContent({
    required this.title,
    required this.body,
    required this.icon,
  });
}

