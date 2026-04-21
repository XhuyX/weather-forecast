import 'dart:async';
import 'package:workmanager/workmanager.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../repositories/weather_repository.dart';
import '../weather_service.dart';
import '../services/weather_analyzer.dart';

/// Background Service sử dụng WorkManager
/// Chạy định kỳ để kiểm tra thời tiết và gửi cảnh báo
class BackgroundWeatherService {
  static const String taskName = "weatherCheckTask";
  static const String notificationChannelId = 'background_weather_channel';
  
  final WeatherRepository _weatherRepository = WeatherRepository();
  final WeatherService _weatherService = WeatherService();
  final FlutterLocalNotificationsPlugin _notifications = 
      FlutterLocalNotificationsPlugin();

  /// Khởi tạo background service
  Future<void> initialize() async {
    // Khởi tạo notification
    await _initNotifications();
    
    // Khởi tạo WorkManager
    await Workmanager().initialize(
      callbackDispatcher,
      isInDebugMode: false, // Set true để debug
    );
  }

  /// Khởi tạo notifications cho background service
  Future<void> _initNotifications() async {
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    
    const InitializationSettings initSettings =
        InitializationSettings(android: androidSettings);
    
    await _notifications.initialize(initSettings);

    // Tạo notification channel cho Android
    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      notificationChannelId,
      'Weather Background Alerts',
      description: 'Thông báo thời tiết từ background service',
      importance: Importance.high,
    );

    await _notifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);
  }

  /// Đăng ký periodic task (chạy mỗi 4 giờ)
  Future<void> registerPeriodicTask() async {
    await Workmanager().registerPeriodicTask(
      taskName,
      taskName,
      frequency: const Duration(hours: 4),
      constraints: Constraints(
        networkType: NetworkType.connected,
        requiresBatteryNotLow: false,
        requiresCharging: false,
        requiresDeviceIdle: false,
        requiresStorageNotLow: false,
      ),
      initialDelay: const Duration(minutes: 15), // Chờ 15 phút sau khi đăng ký
    );
  }

  /// Hủy đăng ký task
  Future<void> cancelTask() async {
    await Workmanager().cancelByUniqueName(taskName);
  }

  /// Gửi thông báo cảnh báo
  Future<void> _sendNotification({
    required String title,
    required String body,
    int notificationId = 0,
  }) async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      notificationChannelId,
      'Weather Alerts',
      channelDescription: 'Cảnh báo thời tiết quan trọng',
      importance: Importance.high,
      priority: Priority.high,
      showWhen: true,
      enableVibration: true,
      playSound: true,
    );

    const NotificationDetails notificationDetails =
        NotificationDetails(android: androidDetails);

    await _notifications.show(
      notificationId,
      title,
      body,
      notificationDetails,
    );
  }
}

/// Callback function chạy trong background
/// Được gọi bởi WorkManager
@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    try {
      final service = BackgroundWeatherService();
      await service._initNotifications();
      
      final repository = WeatherRepository();
      await repository.init();
      
      // Lấy dữ liệu thời tiết
      final weatherData = await repository.getWeatherData();
      
      // Phân tích và gửi cảnh báo nếu cần
      final now = DateTime.now();
      final hour = now.hour;
      
      // Kiểm tra khả năng mưa cao trong 4 giờ tới
      bool shouldNotify = false;
      String title = '';
      String body = '';
      
      // Kiểm tra Heat Index nguy hiểm
      if (weatherData.humidity != null) {
        final heatIndex = WeatherAnalyzer.calculateHeatIndex(
          weatherData.currentTemp,
          weatherData.humidity!,
        );
        if (heatIndex != null) {
          final dangerLevel = WeatherAnalyzer.evaluateHeatDanger(heatIndex);
          
          if (dangerLevel.index >= HeatDangerLevel.danger.index) {
            shouldNotify = true;
            title = 'Cảnh báo sốc nhiệt';
            body = WeatherAnalyzer.generateHeatWarning(
              weatherData.currentTemp,
              weatherData.humidity!,
            );
          }
        }
      }
      
      // Kiểm tra mưa trong 4 giờ tới
      if (!shouldNotify && weatherData.hourlyPrecipitation.isNotEmpty) {
        final currentHour = hour;
        final endIndex = (currentHour + 4 < weatherData.hourlyPrecipitation.length)
            ? currentHour + 4
            : weatherData.hourlyPrecipitation.length;
        
        int rainHours = 0;
        for (int i = currentHour; i < endIndex; i++) {
          if (weatherData.hourlyPrecipitation[i] > 0.5) {
            rainHours++;
          }
        }
        
        if (rainHours >= 2) {
          shouldNotify = true;
          title = 'Dự báo mưa';
          body = 'Có khả năng mưa trong 4 giờ tới. Nhớ mang theo ô!';
        }
      }
      
      // Kiểm tra UV cao vào buổi trưa
      if (!shouldNotify && 
          hour >= 11 && 
          hour <= 14 && 
          weatherData.uvIndex != null && 
          weatherData.uvIndex! > 7) {
        shouldNotify = true;
        title = 'Cảnh báo UV cao';
        body = 'Chỉ số UV ${weatherData.uvIndex!.toStringAsFixed(1)}. Nhớ đội mũ và bôi kem chống nắng!';
      }
      
      // Gửi thông báo nếu cần
      if (shouldNotify) {
        await service._sendNotification(
          title: title,
          body: body,
          notificationId: now.millisecondsSinceEpoch % 100000,
        );
      }
      
      return Future.value(true);
    } catch (e) {
      print('Lỗi trong background task: $e');
      return Future.value(false);
    }
  });
}








