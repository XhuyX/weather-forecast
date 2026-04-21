import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'services/notification_service.dart';

// --- 1. MODEL DỮ LIỆU ---
class WeatherData {
  final double currentTemp;
  final double feelsLikeTemp; // Cảm giác thực
  final int dailyWeatherCode; // Mã thời tiết hôm nay
  final double maxTemp; // Nhiệt độ cao nhất hôm nay
  final double minTemp; // Nhiệt độ thấp nhất hôm nay
  final int? aqi; // Chỉ số chất lượng không khí (AQI)
  final double? uvIndex; // Chỉ số UV
  final double? humidity; // Độ ẩm (%)
  final DateTime? sunrise; // Giờ mặt trời mọc
  final DateTime? sunset; // Giờ mặt trời lặn
  final List<double> hourlyTemp; // Nhiệt độ theo giờ (24h)
  final List<double> hourlyPrecipitation; // Lượng mưa theo giờ (24h)
  final List<int> hourlyWeatherCode; // Mã thời tiết theo giờ
  final List<double> hourlyHumidity; // Độ ẩm theo giờ
  final List<double> hourlyUVIndex; // UV index theo giờ
  final List<String> hourlyTime; // Thời gian theo giờ
  final DateTime currentTime; // Thời gian hiện tại
  final List<DailyForecast> dailyForecast; // Dự báo 7 ngày
  final String? locationName; // Tên địa điểm

  WeatherData({
    required this.currentTemp,
    required this.feelsLikeTemp,
    required this.dailyWeatherCode,
    required this.maxTemp,
    required this.minTemp,
    this.aqi,
    this.uvIndex,
    this.humidity,
    this.sunrise,
    this.sunset,
    required this.hourlyTemp,
    required this.hourlyPrecipitation,
    required this.hourlyWeatherCode,
    required this.hourlyHumidity,
    required this.hourlyUVIndex,
    required this.hourlyTime,
    required this.currentTime,
    required this.dailyForecast,
    this.locationName,
  });

  // Factory từ JSON API response
  factory WeatherData.fromJson(
    Map<String, dynamic> json, {
    String? locationName,
  }) {
    final current =
        json['current'] ?? {}; // Sử dụng current thay vì current_weather
    final daily = json['daily'] ?? {};
    final hourly = json['hourly'] ?? {};

    // Parse daily forecast (7 ngày)
    List<DailyForecast> dailyForecastList = [];
    if (daily['time'] != null && daily['time'].length > 0) {
      for (int i = 0; i < daily['time'].length && i < 7; i++) {
        dailyForecastList.add(
          DailyForecast(
            date: DateTime.parse(daily['time'][i]),
            maxTemp: daily['temperature_2m_max']?[i]?.toDouble() ?? 0,
            minTemp: daily['temperature_2m_min']?[i]?.toDouble() ?? 0,
            weatherCode: daily['weathercode']?[i] ?? 0,
            sunrise: daily['sunrise'] != null
                ? DateTime.parse(daily['sunrise'][i])
                : null,
            sunset: daily['sunset'] != null
                ? DateTime.parse(daily['sunset'][i])
                : null,
          ),
        );
      }
    }

    // Parse current time từ current hoặc hourly
    DateTime currentTime;
    try {
      if (current['time'] != null) {
        currentTime = DateTime.parse(current['time']);
      } else if (hourly['time'] != null && hourly['time'].length > 0) {
        currentTime = DateTime.parse(hourly['time'][0]);
      } else {
        currentTime = DateTime.now();
      }
    } catch (e) {
      currentTime = DateTime.now();
    }

    return WeatherData(
      currentTemp:
          current['temperature_2m']?.toDouble() ??
          current['temperature']?.toDouble() ??
          0,
      feelsLikeTemp:
          current['apparent_temperature']?.toDouble() ??
          current['temperature_2m']?.toDouble() ??
          0,
      dailyWeatherCode:
          daily['weathercode']?[0] ?? current['weather_code'] ?? 0,
      maxTemp: daily['temperature_2m_max']?[0]?.toDouble() ?? 0,
      minTemp: daily['temperature_2m_min']?[0]?.toDouble() ?? 0,
      uvIndex: current['uv_index']?.toDouble(),
      humidity: current['relative_humidity_2m']?.toDouble(),
      sunrise: daily['sunrise'] != null
          ? DateTime.parse(daily['sunrise'][0])
          : null,
      sunset: daily['sunset'] != null
          ? DateTime.parse(daily['sunset'][0])
          : null,
      hourlyTemp: List<double>.from(
        hourly['temperature_2m']?.map((e) => e.toDouble()) ?? [],
      ),
      hourlyPrecipitation: List<double>.from(
        hourly['precipitation']?.map((e) => e.toDouble()) ?? [],
      ),
      hourlyWeatherCode: List<int>.from(hourly['weathercode'] ?? []),
      hourlyHumidity: List<double>.from(
        hourly['relative_humidity_2m']?.map((e) => e.toDouble()) ?? [],
      ),
      hourlyUVIndex: List<double>.from(
        hourly['uv_index']?.map((e) => e.toDouble()) ?? [],
      ),
      hourlyTime: List<String>.from(hourly['time'] ?? []),
      currentTime: currentTime,
      dailyForecast: dailyForecastList,
      locationName: locationName,
    );
  }

  // Factory từ JSON đã cache (không có cấu trúc API)
  factory WeatherData.fromCacheJson(
    Map<String, dynamic> json, {
    String? locationName,
  }) {
    return WeatherData(
      currentTemp: json['currentTemp']?.toDouble() ?? 0,
      feelsLikeTemp: json['feelsLikeTemp']?.toDouble() ?? 0,
      dailyWeatherCode: json['dailyWeatherCode'] ?? 0,
      maxTemp: json['maxTemp']?.toDouble() ?? 0,
      minTemp: json['minTemp']?.toDouble() ?? 0,
      aqi: json['aqi']?.toInt(),
      uvIndex: json['uvIndex']?.toDouble(),
      humidity: json['humidity']?.toDouble(),
      sunrise: json['sunrise'] != null ? DateTime.parse(json['sunrise']) : null,
      sunset: json['sunset'] != null ? DateTime.parse(json['sunset']) : null,
      hourlyTemp: List<double>.from(
        json['hourlyTemp']?.map((e) => e.toDouble()) ?? [],
      ),
      hourlyPrecipitation: List<double>.from(
        json['hourlyPrecipitation']?.map((e) => e.toDouble()) ?? [],
      ),
      hourlyWeatherCode: List<int>.from(json['hourlyWeatherCode'] ?? []),
      hourlyHumidity: List<double>.from(
        json['hourlyHumidity']?.map((e) => e.toDouble()) ?? [],
      ),
      hourlyUVIndex: List<double>.from(
        json['hourlyUVIndex']?.map((e) => e.toDouble()) ?? [],
      ),
      hourlyTime: List<String>.from(json['hourlyTime'] ?? []),
      currentTime: json['currentTime'] != null
          ? DateTime.parse(json['currentTime'])
          : DateTime.now(),
      dailyForecast:
          (json['dailyForecast'] as List?)
              ?.map(
                (f) => DailyForecast(
                  date: DateTime.parse(f['date']),
                  maxTemp: f['maxTemp']?.toDouble() ?? 0,
                  minTemp: f['minTemp']?.toDouble() ?? 0,
                  weatherCode: f['weatherCode'] ?? 0,
                  sunrise: f['sunrise'] != null
                      ? DateTime.parse(f['sunrise'])
                      : null,
                  sunset: f['sunset'] != null
                      ? DateTime.parse(f['sunset'])
                      : null,
                ),
              )
              .toList() ??
          [],
      locationName: locationName,
    );
  }

  // Phân loại AQI theo màu sắc
  AQICategory get aqiCategory {
    if (aqi == null) return AQICategory.unknown;
    if (aqi! <= 50) return AQICategory.good;
    if (aqi! <= 100) return AQICategory.moderate;
    if (aqi! <= 150) return AQICategory.unhealthySensitive;
    if (aqi! <= 200) return AQICategory.unhealthy;
    return AQICategory.veryUnhealthy;
  }

  String get aqiColor {
    switch (aqiCategory) {
      case AQICategory.good:
        return '#4CAF50'; // Xanh lá
      case AQICategory.moderate:
        return '#FFEB3B'; // Vàng
      case AQICategory.unhealthySensitive:
        return '#FF9800'; // Cam
      case AQICategory.unhealthy:
        return '#F44336'; // Đỏ
      case AQICategory.veryUnhealthy:
        return '#9C27B0'; // Tím
      default:
        return '#9E9E9E'; // Xám
    }
  }

  String get aqiLabel {
    switch (aqiCategory) {
      case AQICategory.good:
        return 'Tốt';
      case AQICategory.moderate:
        return 'Trung bình';
      case AQICategory.unhealthySensitive:
        return 'Không tốt cho nhóm nhạy cảm';
      case AQICategory.unhealthy:
        return 'Xấu';
      case AQICategory.veryUnhealthy:
        return 'Rất xấu';
      default:
        return 'Chưa có dữ liệu';
    }
  }

  // Mô tả thời tiết với lời khuyên
  String get weatherDescription {
    List<int> rainCodes = [51, 53, 55, 61, 63, 65, 80, 81, 82, 95, 96, 99];
    List<int> sunnyCodes = [0, 1];
    List<int> cloudyCodes = [2, 3, 45, 48];

    if (rainCodes.contains(dailyWeatherCode)) {
      return 'Mưa - Nhớ mang ô ';
    } else if (sunnyCodes.contains(dailyWeatherCode)) {
      return 'Nắng - Nhớ đội mũ ';
    } else if (cloudyCodes.contains(dailyWeatherCode)) {
      return 'Nhiều mây ';
    } else {
      return 'Thời tiết đẹp ';
    }
  }

  // Đánh giá UV index
  String get uvIndexLabel {
    if (uvIndex == null) return 'Chưa có dữ liệu';
    if (uvIndex! <= 2) return 'Thấp';
    if (uvIndex! <= 5) return 'Trung bình';
    if (uvIndex! <= 7) return 'Cao';
    if (uvIndex! <= 10) return 'Rất cao';
    return 'Cực kỳ cao';
  }

  Color get uvIndexColor {
    if (uvIndex == null) return Colors.grey;
    if (uvIndex! <= 2) return Colors.green;
    if (uvIndex! <= 5) return Colors.yellow;
    if (uvIndex! <= 7) return Colors.orange;
    if (uvIndex! <= 10) return Colors.red;
    return Colors.purple;
  }
}

// Model cho dự báo hàng ngày
class DailyForecast {
  final DateTime date;
  final double maxTemp;
  final double minTemp;
  final int weatherCode;
  final DateTime? sunrise;
  final DateTime? sunset;

  DailyForecast({
    required this.date,
    required this.maxTemp,
    required this.minTemp,
    required this.weatherCode,
    this.sunrise,
    this.sunset,
  });

  String get dayName {
    final days = ['CN', 'T2', 'T3', 'T4', 'T5', 'T6', 'T7'];
    return days[date.weekday % 7];
  }

  IconData get weatherIcon {
    if (weatherCode <= 3) return Icons.wb_sunny;
    if (weatherCode >= 45 && weatherCode <= 48) return Icons.foggy;
    if (weatherCode >= 51 && weatherCode <= 67) return Icons.grain;
    if (weatherCode >= 71 && weatherCode <= 77) return Icons.ac_unit;
    if (weatherCode >= 80 && weatherCode <= 99) return Icons.thunderstorm;
    return Icons.cloud;
  }
}

enum AQICategory {
  good,
  moderate,
  unhealthySensitive,
  unhealthy,
  veryUnhealthy,
  unknown,
}

// --- 2. SERVICE XỬ LÝ ---
class WeatherService {
  final NotificationService _notificationService = NotificationService();

  // Khởi tạo thông báo
  Future<void> initNotification() async {
    await _notificationService.initialize();
  }

  // Lấy vị trí hiện tại với request permission tự động
  Future<Position?> getCurrentLocation() async {
    try {
      // Kiểm tra và request permission
      LocationPermission permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          // Nếu user từ chối, trả về null
          return null;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        // Nếu user từ chối vĩnh viễn, cần mở settings
        return null;
      }

      // Kiểm tra location service có bật không
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        // Có thể mở settings để user bật location service
        return null;
      }

      return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.medium,
      );
    } catch (e) {
      return null;
    }
  }

  // Lấy tên địa điểm từ tọa độ (sử dụng reverse geocoding đơn giản)
  Future<String?> getLocationName(double lat, double lon) async {
    try {
      // Sử dụng Open-Meteo geocoding API
      final url = Uri.parse(
        'https://geocoding-api.open-meteo.com/v1/search?latitude=$lat&longitude=$lon&count=1',
      );
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        if (json['results'] != null && json['results'].length > 0) {
          return json['results'][0]['name'];
        }
      }
    } catch (e) {
      // Nếu không lấy được tên thì trả về null
    }
    return null;
  }

  // Gọi API lấy thời tiết với đầy đủ thông tin
  Future<WeatherData> fetchWeather({
    double? latitude,
    double? longitude,
    String? locationName,
  }) async {
    double lat;
    double lon;
    String? locName = locationName;

    // Nếu không có tọa độ, thử lấy từ GPS
    if (latitude == null || longitude == null) {
      final position = await getCurrentLocation();
      if (position != null) {
        lat = position.latitude;
        lon = position.longitude;
        if (locName == null) {
          locName = await getLocationName(lat, lon);
        }
      } else {
        // Mặc định là Huế
        lat = 16.4637;
        lon = 107.5909;
        locName = locName ?? 'Huế';
      }
    } else {
      lat = latitude;
      lon = longitude;
      if (locName == null) {
        locName = await getLocationName(lat, lon);
      }
    }

    // URL này lấy đầy đủ thông tin: nhiệt độ, UV, humidity, sunrise/sunset, hourly và daily forecast
    // Sử dụng current thay vì current_weather để lấy UV và humidity
    final url = Uri.parse(
      'https://api.open-meteo.com/v1/forecast?latitude=$lat&longitude=$lon&current=temperature_2m,apparent_temperature,relative_humidity_2m,uv_index,weather_code&daily=weathercode,temperature_2m_max,temperature_2m_min,sunrise,sunset&hourly=temperature_2m,precipitation,weathercode,relative_humidity_2m,uv_index&timezone=auto&forecast_days=7',
    );

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final jsonData = jsonDecode(response.body);
      final weatherData = WeatherData.fromJson(jsonData, locationName: locName);

      // Lấy AQI từ API khác (Open-Meteo Air Quality)
      final aqi = await fetchAQI(lat, lon);

      // Tạo WeatherData với AQI
      return WeatherData(
        currentTemp: weatherData.currentTemp,
        feelsLikeTemp: weatherData.feelsLikeTemp,
        dailyWeatherCode: weatherData.dailyWeatherCode,
        maxTemp: weatherData.maxTemp,
        minTemp: weatherData.minTemp,
        aqi: aqi,
        uvIndex: weatherData.uvIndex,
        humidity: weatherData.humidity,
        sunrise: weatherData.sunrise,
        sunset: weatherData.sunset,
        hourlyTemp: weatherData.hourlyTemp,
        hourlyPrecipitation: weatherData.hourlyPrecipitation,
        hourlyWeatherCode: weatherData.hourlyWeatherCode,
        hourlyHumidity: weatherData.hourlyHumidity,
        hourlyUVIndex: weatherData.hourlyUVIndex,
        hourlyTime: weatherData.hourlyTime,
        currentTime: weatherData.currentTime,
        dailyForecast: weatherData.dailyForecast,
        locationName: weatherData.locationName ?? locName,
      );
    } else {
      throw Exception('Không thể tải dữ liệu thời tiết');
    }
  }

  // Gọi API lấy AQI (Chất lượng không khí)
  Future<int?> fetchAQI(double latitude, double longitude) async {
    try {
      final url = Uri.parse(
        'https://air-quality-api.open-meteo.com/v1/air-quality?latitude=$latitude&longitude=$longitude&current=us_aqi&timezone=auto',
      );

      final response = await http.get(url);

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        final current = json['current'];
        return current?['us_aqi']?.toInt();
      }
    } catch (e) {
      // Nếu không lấy được AQI thì trả về null
      return null;
    }
    return null;
  }

  // Gửi notification NGAY LẬP TỨC (khi người dùng nhấn nút)
  Future<void> sendImmediateNotification(WeatherData data) async {
    await _notificationService.sendImmediateNotification(data);
  }

  // Logic phân tích và gửi thông báo THÔNG MINH (Theo giờ và điều kiện)
  Future<void> analyzeAndNotify(WeatherData data) async {
    await _notificationService.sendSmartNotification(data);
  }

  // Kiểm tra có mưa hôm nay không
  bool _hasRainToday(WeatherData data) {
    List<int> rainCodes = [51, 53, 55, 61, 63, 65, 80, 81, 82, 95, 96, 99];
    return rainCodes.contains(data.dailyWeatherCode);
  }

  // Kiểm tra khả năng mưa cao trong 24h
  bool _hasHighRainChance(WeatherData data) {
    // Kiểm tra mã thời tiết
    List<int> rainCodes = [51, 53, 55, 61, 63, 65, 80, 81, 82, 95, 96, 99];
    if (rainCodes.contains(data.dailyWeatherCode)) return true;

    // Kiểm tra lượng mưa trong 24h tới
    if (data.hourlyPrecipitation.isEmpty) return false;

    final now = DateTime.now();
    final currentHour = now.hour;
    final startIndex = currentHour < data.hourlyPrecipitation.length
        ? currentHour
        : 0;
    final endIndex = (startIndex + 24 < data.hourlyPrecipitation.length)
        ? startIndex + 24
        : data.hourlyPrecipitation.length;

    int rainHours = 0;
    for (int i = startIndex; i < endIndex; i++) {
      if (data.hourlyPrecipitation[i] > 0.5 ||
          (data.hourlyWeatherCode.length > i &&
              rainCodes.contains(data.hourlyWeatherCode[i]))) {
        rainHours++;
      }
    }

    // Nếu có mưa trong > 6 giờ thì coi là khả năng mưa cao
    return rainHours > 6;
  }

  // Kiểm tra khả năng nắng cao
  bool _hasHighSunChance(WeatherData data) {
    List<int> sunnyCodes = [0, 1];
    if (sunnyCodes.contains(data.dailyWeatherCode)) return true;

    // Kiểm tra UV index cao
    if (data.uvIndex != null && data.uvIndex! > 7) return true;

    // Kiểm tra nhiệt độ cao
    if (data.maxTemp >= 32) return true;

    return false;
  }

  // Kiểm tra có mưa chiều tối không (17h - 20h)
  bool _willRainThisEvening(WeatherData data) {
    final now = DateTime.now();
    final currentHour = now.hour;

    // Kiểm tra lượng mưa từ giờ hiện tại đến 20h
    if (data.hourlyPrecipitation.isEmpty) return false;

    final startIndex = currentHour < data.hourlyPrecipitation.length
        ? currentHour
        : 0;
    final endIndex = (startIndex + 3 < data.hourlyPrecipitation.length)
        ? startIndex + 3
        : data.hourlyPrecipitation.length;

    List<int> rainCodes = [51, 53, 55, 61, 63, 65, 80, 81, 82, 95, 96, 99];
    for (int i = startIndex; i < endIndex; i++) {
      if (data.hourlyPrecipitation[i] > 0.5 ||
          (data.hourlyWeatherCode.length > i &&
              rainCodes.contains(data.hourlyWeatherCode[i]))) {
        return true; // Có mưa (> 0.5mm) hoặc mã thời tiết mưa
      }
    }
    return false;
  }

  // Lấy mô tả thời tiết từ mã (không dùng emoji)
  String _getWeatherDescriptionFromCode(int code) {
    List<int> rainCodes = [51, 53, 55, 61, 63, 65, 80, 81, 82, 95, 96, 99];
    List<int> sunnyCodes = [0, 1];
    List<int> cloudyCodes = [2, 3, 45, 48];

    if (rainCodes.contains(code)) {
      return 'Mưa - Nhớ mang ô';
    } else if (sunnyCodes.contains(code)) {
      return 'Nắng - Nhớ đội mũ';
    } else if (cloudyCodes.contains(code)) {
      return 'Nhiều mây';
    } else {
      return 'Thời tiết đẹp';
    }
  }
}
