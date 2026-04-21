import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../models/weather_cache.dart';
import '../weather_service.dart';
import '../services/weather_analyzer.dart';

/// Repository Pattern - Tách biệt logic data access
/// Chứng minh hiểu về Clean Architecture và Separation of Concerns
class WeatherRepository {
  final WeatherService _weatherService;
  final Connectivity _connectivity;
  static const String _cacheBoxName = 'weather_cache';

  WeatherRepository({
    WeatherService? weatherService,
    Connectivity? connectivity,
  })  : _weatherService = weatherService ?? WeatherService(),
        _connectivity = connectivity ?? Connectivity();

  /// Khởi tạo Hive database
  Future<void> init() async {
    await Hive.initFlutter();
    
    // Đăng ký adapter (cần chạy build_runner để generate)
    // Hive.registerAdapter(WeatherCacheAdapter());
    
    // Mở box để lưu cache
    if (!Hive.isBoxOpen(_cacheBoxName)) {
      await Hive.openBox<Map>(_cacheBoxName);
    }
  }

  /// Kiểm tra kết nối mạng
  Future<bool> hasInternetConnection() async {
    final connectivityResult = await _connectivity.checkConnectivity();
    return connectivityResult.contains(ConnectivityResult.mobile) ||
        connectivityResult.contains(ConnectivityResult.wifi) ||
        connectivityResult.contains(ConnectivityResult.ethernet);
  }

  /// Lấy dữ liệu thời tiết với chiến lược offline-first
  /// 1. Kiểm tra có mạng không
  /// 2. Nếu có mạng: Fetch API -> Lưu cache -> Trả về data
  /// 3. Nếu không có mạng: Lấy từ cache -> Trả về data cũ
  Future<WeatherData> getWeatherData({
    double? latitude,
    double? longitude,
    String? locationName,
  }) async {
    final hasInternet = await hasInternetConnection();
    final cacheKey = _getCacheKey(latitude, longitude);

    if (hasInternet) {
      // Có mạng: Fetch API và lưu cache
      try {
        final weatherData = await _weatherService.fetchWeather(
          latitude: latitude,
          longitude: longitude,
          locationName: locationName,
        );

        // Lưu vào cache
        await _saveToCache(
          latitude: latitude ?? 16.4637,
          longitude: longitude ?? 107.5909,
          locationName: weatherData.locationName ?? locationName ?? 'Huế',
          weatherData: weatherData,
        );

        return weatherData;
      } catch (e) {
        // Nếu API lỗi, thử lấy từ cache
        final cachedData = await _getFromCache(cacheKey);
        if (cachedData != null) {
          return cachedData;
        }
        rethrow;
      }
    } else {
      // Không có mạng: Lấy từ cache
      final cachedData = await _getFromCache(cacheKey);
      if (cachedData != null) {
        return cachedData;
      }
      throw Exception(
        'Không có kết nối mạng và không có dữ liệu cache. Vui lòng kết nối internet để tải dữ liệu.',
      );
    }
  }

  /// Lưu dữ liệu vào cache
  Future<void> _saveToCache({
    required double latitude,
    required double longitude,
    required String locationName,
    required WeatherData weatherData,
  }) async {
    try {
      final box = Hive.box<Map>(_cacheBoxName);
      final cacheKey = _getCacheKey(latitude, longitude);

      final cache = WeatherCache(
        locationName: locationName,
        latitude: latitude,
        longitude: longitude,
        weatherDataJson: jsonEncode(_weatherDataToJson(weatherData)),
        cachedAt: DateTime.now(),
      );

      // Lưu vào Hive box
      box.put(cacheKey, {
        'locationName': cache.locationName,
        'latitude': cache.latitude,
        'longitude': cache.longitude,
        'weatherDataJson': cache.weatherDataJson,
        'cachedAt': cache.cachedAt.toIso8601String(),
        'expiresAt': cache.expiresAt.toIso8601String(),
      });
    } catch (e) {
      // Nếu lỗi cache, không làm gián đoạn flow chính
      print('Lỗi khi lưu cache: $e');
    }
  }

  /// Lấy dữ liệu từ cache
  Future<WeatherData?> _getFromCache(String cacheKey) async {
    try {
      final box = Hive.box<Map>(_cacheBoxName);
      final cacheData = box.get(cacheKey);

      if (cacheData == null) return null;

      final cache = WeatherCache(
        locationName: cacheData['locationName'] as String,
        latitude: cacheData['latitude'] as double,
        longitude: cacheData['longitude'] as double,
        weatherDataJson: cacheData['weatherDataJson'] as String,
        cachedAt: DateTime.parse(cacheData['cachedAt'] as String),
        expiresAt: DateTime.parse(cacheData['expiresAt'] as String),
      );

      // Kiểm tra cache còn hợp lệ không
      if (!cache.isValid) {
        // Cache đã hết hạn, xóa đi
        await box.delete(cacheKey);
        return null;
      }

      // Parse JSON và trả về WeatherData (từ cache)
      final jsonData = jsonDecode(cache.weatherDataJson) as Map<String, dynamic>;
      return WeatherData.fromCacheJson(jsonData, locationName: cache.locationName);
    } catch (e) {
      print('Lỗi khi đọc cache: $e');
      return null;
    }
  }

  /// Lấy thông tin cache (để hiển thị "Dữ liệu cập nhật lúc...")
  Future<String?> getCacheInfo({
    double? latitude,
    double? longitude,
  }) async {
    final cacheKey = _getCacheKey(latitude, longitude);
    try {
      final box = Hive.box<Map>(_cacheBoxName);
      final cacheData = box.get(cacheKey);

      if (cacheData == null) return null;

      final cachedAt = DateTime.parse(cacheData['cachedAt'] as String);
      final cache = WeatherCache(
        locationName: cacheData['locationName'] as String,
        latitude: cacheData['latitude'] as double,
        longitude: cacheData['longitude'] as double,
        weatherDataJson: cacheData['weatherDataJson'] as String,
        cachedAt: cachedAt,
      );

      return cache.cachedAtString;
    } catch (e) {
      return null;
    }
  }

  /// Tạo key cho cache dựa trên tọa độ
  String _getCacheKey(double? latitude, double? longitude) {
    final lat = latitude ?? 16.4637;
    final lon = longitude ?? 107.5909;
    return '${lat.toStringAsFixed(2)}_${lon.toStringAsFixed(2)}';
  }

  /// Chuyển WeatherData thành JSON để lưu cache
  Map<String, dynamic> _weatherDataToJson(WeatherData data) {
    return {
      'currentTemp': data.currentTemp,
      'feelsLikeTemp': data.feelsLikeTemp,
      'dailyWeatherCode': data.dailyWeatherCode,
      'maxTemp': data.maxTemp,
      'minTemp': data.minTemp,
      'aqi': data.aqi,
      'uvIndex': data.uvIndex,
      'humidity': data.humidity,
      'sunrise': data.sunrise?.toIso8601String(),
      'sunset': data.sunset?.toIso8601String(),
      'hourlyTemp': data.hourlyTemp,
      'hourlyPrecipitation': data.hourlyPrecipitation,
      'hourlyWeatherCode': data.hourlyWeatherCode,
      'hourlyHumidity': data.hourlyHumidity,
      'hourlyUVIndex': data.hourlyUVIndex,
      'hourlyTime': data.hourlyTime,
      'currentTime': data.currentTime.toIso8601String(),
      'dailyForecast': data.dailyForecast.map((f) => {
            'date': f.date.toIso8601String(),
            'maxTemp': f.maxTemp,
            'minTemp': f.minTemp,
            'weatherCode': f.weatherCode,
            'sunrise': f.sunrise?.toIso8601String(),
            'sunset': f.sunset?.toIso8601String(),
          }).toList(),
    };
  }

  /// Xóa cache cũ (quá 24 giờ)
  Future<void> clearOldCache() async {
    try {
      final box = Hive.box<Map>(_cacheBoxName);
      final now = DateTime.now();
      final keysToDelete = <String>[];

      box.toMap().forEach((key, value) {
        try {
          final cachedAt = DateTime.parse(value['cachedAt'] as String);
          if (now.difference(cachedAt).inHours > 24) {
            keysToDelete.add(key.toString());
          }
        } catch (e) {
          // Nếu parse lỗi, xóa luôn
          keysToDelete.add(key.toString());
        }
      });

      for (final key in keysToDelete) {
        await box.delete(key);
      }
    } catch (e) {
      print('Lỗi khi xóa cache cũ: $e');
    }
  }
}

