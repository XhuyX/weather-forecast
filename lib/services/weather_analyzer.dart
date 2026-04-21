import 'dart:math';

/// Service phân tích và tính toán các chỉ số thời tiết phức tạp
/// Chứng minh khả năng xử lý logic nghiệp vụ và biến dữ liệu thô thành insight
class WeatherAnalyzer {
  /// Tính toán Heat Index (Chỉ số nhiệt độ cảm nhận)
  /// Công thức từ National Weather Service (NWS)
  /// Input: Nhiệt độ (°C) và Độ ẩm (%)
  /// Output: Nhiệt độ cảm nhận thực tế (°C) hoặc null nếu nhiệt độ quá thấp
  /// Lưu ý: Heat Index chỉ chính xác khi nhiệt độ >= 27°C (80°F)
  static double? calculateHeatIndex(double temperatureC, double humidity) {
    // Heat Index chỉ áp dụng khi nhiệt độ >= 27°C (80°F)
    // Với nhiệt độ thấp hơn, công thức này không chính xác
    if (temperatureC < 27.0) {
      return null;
    }

    // Chuyển đổi từ Celsius sang Fahrenheit (công thức NWS dùng Fahrenheit)
    final tempF = (temperatureC * 9 / 5) + 32;

    // Công thức Heat Index của NWS
    // HI = -42.379 + 2.04901523*T + 10.14333127*RH - 0.22475541*T*RH
    //      - 6.83783e-3*T² - 5.481717e-2*RH² + 1.22874e-3*T²*RH
    //      + 8.5282e-4*T*RH² - 1.99e-6*T²*RH²

    final hi =
        -42.379 +
        2.04901523 * tempF +
        10.14333127 * humidity -
        0.22475541 * tempF * humidity -
        6.83783e-3 * pow(tempF, 2) -
        5.481717e-2 * pow(humidity, 2) +
        1.22874e-3 * pow(tempF, 2) * humidity +
        8.5282e-4 * tempF * pow(humidity, 2) -
        1.99e-6 * pow(tempF, 2) * pow(humidity, 2);

    // Chuyển đổi lại về Celsius
    return (hi - 32) * 5 / 9;
  }

  /// Tính toán Wind Chill (Cảm giác lạnh do gió)
  /// Công thức từ NWS
  static double calculateWindChill(double temperatureC, double windSpeedKmh) {
    // Chuyển đổi sang Fahrenheit và mph
    final tempF = (temperatureC * 9 / 5) + 32;
    final windMph = windSpeedKmh * 0.621371;

    // Công thức Wind Chill
    // WC = 35.74 + 0.6215*T - 35.75*V^0.16 + 0.4275*T*V^0.16
    final wc =
        35.74 +
        0.6215 * tempF -
        35.75 * pow(windMph, 0.16) +
        0.4275 * tempF * pow(windMph, 0.16);

    return (wc - 32) * 5 / 9;
  }

  /// Đánh giá mức độ nguy hiểm của nhiệt độ
  static HeatDangerLevel evaluateHeatDanger(double heatIndex) {
    if (heatIndex < 27) return HeatDangerLevel.safe;
    if (heatIndex < 32) return HeatDangerLevel.caution;
    if (heatIndex < 41) return HeatDangerLevel.danger;
    if (heatIndex < 54) return HeatDangerLevel.extreme;
    return HeatDangerLevel.critical;
  }

  /// Tạo cảnh báo dựa trên Heat Index
  static String generateHeatWarning(double temperature, double humidity) {
    final heatIndex = calculateHeatIndex(temperature, humidity);
    if (heatIndex == null) {
      return 'Thời tiết dễ chịu';
    }
    final dangerLevel = evaluateHeatDanger(heatIndex);

    switch (dangerLevel) {
      case HeatDangerLevel.safe:
        return 'Thời tiết dễ chịu';
      case HeatDangerLevel.caution:
        return 'Nhiệt độ cảm nhận ${heatIndex.toStringAsFixed(1)}°C. Cẩn thận khi hoạt động ngoài trời';
      case HeatDangerLevel.danger:
        return 'Cảnh báo sốc nhiệt! Nhiệt độ thực tế ${heatIndex.toStringAsFixed(1)}°C. Hạn chế ra ngoài';
      case HeatDangerLevel.extreme:
        return 'Nguy hiểm! Nhiệt độ $heatIndex°C. Không ra đường khung giờ này';
      case HeatDangerLevel.critical:
        return 'CỰC KỲ NGUY HIỂM! Nhiệt độ $heatIndex°C. Ở trong nhà ngay!';
    }
  }

  /// Tính toán chỉ số thoải mái (Comfort Index)
  /// Kết hợp nhiệt độ, độ ẩm, gió để đánh giá mức độ thoải mái
  static double calculateComfortIndex({
    required double temperature,
    required double humidity,
    double windSpeed = 0,
  }) {
    // Heat Index component (chỉ tính khi nhiệt độ đủ cao)
    final heatIndex = calculateHeatIndex(temperature, humidity);
    final heatComponent = heatIndex != null
        ? (heatIndex - temperature).abs()
        : 0.0;

    // Humidity component (độ ẩm quá cao hoặc quá thấp đều không thoải mái)
    final idealHumidity = 50.0;
    final humidityComponent = (humidity - idealHumidity).abs() / 10;

    // Wind component (gió nhẹ làm mát, gió mạnh làm lạnh)
    final windComponent = windSpeed > 20 ? (windSpeed - 20) / 10 : 0;

    // Tính điểm thoải mái (0-100, càng cao càng thoải mái)
    final baseScore = 100.0;
    final discomfort = heatComponent + humidityComponent + windComponent;
    final comfortIndex = (baseScore - discomfort * 5).clamp(0.0, 100.0);

    return comfortIndex.toDouble();
  }

  /// Phân tích và đưa ra lời khuyên dựa trên điều kiện thời tiết
  static String generateWeatherAdvice({
    required double temperature,
    required double humidity,
    required int uvIndex,
    required int weatherCode,
    DateTime? currentTime,
  }) {
    final hour = currentTime?.hour ?? DateTime.now().hour;
    final heatIndex = calculateHeatIndex(temperature, humidity);
    final dangerLevel = heatIndex != null
        ? evaluateHeatDanger(heatIndex)
        : HeatDangerLevel.safe;

    List<String> advices = [];

    // Cảnh báo nhiệt độ
    if (dangerLevel.index >= HeatDangerLevel.danger.index) {
      advices.add(generateHeatWarning(temperature, humidity));
    }

    // Cảnh báo UV
    if (uvIndex > 7) {
      advices.add(
        'UV cực cao (${uvIndex}). Bắt buộc đội mũ và bôi kem chống nắng SPF 50+',
      );
    } else if (uvIndex > 5) {
      advices.add('UV cao (${uvIndex}). Nên đội mũ và bôi kem chống nắng');
    }

    // Cảnh báo mưa
    List<int> rainCodes = [51, 53, 55, 61, 63, 65, 80, 81, 82, 95, 96, 99];
    if (rainCodes.contains(weatherCode)) {
      advices.add('Có mưa. Nhớ mang ô và áo mưa');
    }

    // Khung giờ nguy hiểm
    if (hour >= 11 &&
        hour <= 15 &&
        dangerLevel.index >= HeatDangerLevel.danger.index) {
      advices.add(
        ' Khung giờ 11h-15h là nóng nhất. Tránh ra ngoài nếu không cần thiết',
      );
    }

    // Độ ẩm cao
    if (humidity > 80) {
      advices.add(
        ' Độ ẩm cao (${humidity.toStringAsFixed(0)}%). Cảm giác oi bức, khó chịu',
      );
    }

    return advices.isEmpty
        ? 'Thời tiết dễ chịu. Tận hưởng ngày đẹp trời!'
        : advices.join('\n');
  }
}

enum HeatDangerLevel {
  safe, // < 27°C
  caution, // 27-32°C
  danger, // 32-41°C
  extreme, // 41-54°C
  critical, // > 54°C
}
