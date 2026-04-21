import 'dart:convert';
import 'package:http/http.dart' as http;

/// Model cho kết quả tìm kiếm địa điểm
class LocationResult {
  final String displayName;
  final double lat;
  final double lon;
  final String? country;
  final String? state;
  final String? city;

  LocationResult({
    required this.displayName,
    required this.lat,
    required this.lon,
    this.country,
    this.state,
    this.city,
  });

  factory LocationResult.fromJson(Map<String, dynamic> json) {
    final address = json['address'] ?? {};
    return LocationResult(
      displayName: json['display_name'] ?? '',
      lat: double.parse(json['lat'] ?? '0'),
      lon: double.parse(json['lon'] ?? '0'),
      country: address['country'],
      state: address['state'],
      city: address['city'] ?? address['town'] ?? address['village'],
    );
  }

  // Tên rút gọn để hiển thị
  String get shortName {
    if (city != null && country != null) {
      return '$city, $country';
    }
    if (state != null && country != null) {
      return '$state, $country';
    }
    if (country != null) {
      return country!;
    }
    return displayName.split(',').take(2).join(',');
  }
}

/// Service tìm kiếm địa điểm
class LocationSearchService {
  // Sử dụng Nominatim API (OpenStreetMap) - Miễn phí, không cần API key
  static const String _baseUrl = 'https://nominatim.openstreetmap.org';

  /// Tìm kiếm địa điểm theo từ khóa
  Future<List<LocationResult>> searchLocation(String query) async {
    if (query.isEmpty || query.length < 2) {
      return [];
    }

    try {
      final url = Uri.parse(
        '$_baseUrl/search?q=$query&format=json&addressdetails=1&limit=10',
      );

      final response = await http.get(
        url,
        headers: {
          'User-Agent': 'WeatherApp/1.0', // Required by Nominatim
          'Accept-Language': 'vi,en', // Ưu tiên tiếng Việt
        },
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => LocationResult.fromJson(json)).toList();
      } else {
        print('Lỗi tìm kiếm địa điểm: ${response.statusCode}');
        return [];
      }
    } catch (e) {
      print('Lỗi kết nối khi tìm kiếm: $e');
      return [];
    }
  }

  /// Reverse geocoding: Lấy tên địa điểm từ tọa độ
  Future<String?> getLocationName(double lat, double lon) async {
    try {
      final url = Uri.parse(
        '$_baseUrl/reverse?lat=$lat&lon=$lon&format=json&addressdetails=1',
      );

      final response = await http.get(
        url,
        headers: {
          'User-Agent': 'WeatherApp/1.0',
          'Accept-Language': 'vi,en',
        },
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final result = LocationResult.fromJson(data);
        return result.shortName;
      }
    } catch (e) {
      print('Lỗi reverse geocoding: $e');
    }
    return null;
  }
}




