/// Model để lưu cache dữ liệu thời tiết vào Hive
/// Chứng minh hiểu về offline-first architecture
/// Sử dụng Map thay vì HiveObject để tránh code generation
class WeatherCache {
  final String locationName;
  final double latitude;
  final double longitude;
  final String weatherDataJson; // Lưu JSON string của WeatherData
  final DateTime cachedAt; // Thời gian cache
  final DateTime expiresAt; // Thời gian hết hạn (mặc định 1 giờ)

  WeatherCache({
    required this.locationName,
    required this.latitude,
    required this.longitude,
    required this.weatherDataJson,
    required this.cachedAt,
    DateTime? expiresAt,
  }) : expiresAt = expiresAt ?? cachedAt.add(const Duration(hours: 1));

  /// Kiểm tra cache còn hợp lệ không
  bool get isValid => DateTime.now().isBefore(expiresAt);

  /// Kiểm tra cache đã cũ chưa (quá 1 giờ)
  bool get isStale => DateTime.now().difference(cachedAt).inHours > 1;

  /// Lấy thời gian cache dạng string
  String get cachedAtString {
    final now = DateTime.now();
    final diff = now.difference(cachedAt);
    
    if (diff.inMinutes < 1) {
      return 'Vừa cập nhật';
    } else if (diff.inMinutes < 60) {
      return 'Cập nhật ${diff.inMinutes} phút trước';
    } else if (diff.inHours < 24) {
      return 'Cập nhật ${diff.inHours} giờ trước';
    } else {
      return 'Cập nhật ${diff.inDays} ngày trước';
    }
  }
}

