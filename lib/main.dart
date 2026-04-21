import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // Để chỉnh Status Bar
import 'package:connectivity_plus/connectivity_plus.dart';

// --- IMPORTS (Giữ nguyên các import của bạn) ---
import 'weather_service.dart';
import 'flood_simulation.dart';
import 'repositories/weather_repository.dart';
import 'services/weather_analyzer.dart';
import 'services/background_service.dart';
import 'services/theme_service.dart';
import 'services/location_search_service.dart';
import 'widgets/weather_animation.dart';
import 'widgets/realistic_background.dart';
import 'widgets/weather_app_bar.dart';
import 'widgets/location_search_sheet.dart';
import 'widgets/developer_settings_dialog.dart';
import 'widgets/weather_main_card.dart';
import 'widgets/weather_info_cards.dart';
import 'widgets/aqi_card.dart';
import 'widgets/hourly_forecast_chart.dart';
import 'widgets/daily_forecast_list.dart';
import 'widgets/status_badge.dart';
import 'widgets/heat_warning_card.dart';
import 'widgets/check_weather_button.dart';

void main() {
  // Đảm bảo binding được khởi tạo trước khi gọi native code
  WidgetsFlutterBinding.ensureInitialized();

  // Khóa màn hình dọc (Optional - tốt cho UI thời tiết)
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Weather Notify',
      debugShowCheckedModeBanner: false, // Tắt banner debug cho đẹp
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
        // Font chữ mặc định (nếu muốn)
        fontFamily: 'Roboto',
      ),
      home: const WeatherScreen(),
    );
  }
}

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  // Services
  final WeatherService _weatherService = WeatherService();
  final FloodSimulation _floodSimulation = FloodSimulation();
  final WeatherRepository _weatherRepository = WeatherRepository();
  final Connectivity _connectivity = Connectivity();
  final BackgroundWeatherService _backgroundService =
      BackgroundWeatherService();
  final LocationSearchService _locationSearchService = LocationSearchService();

  // State
  Future<WeatherData>? _weatherFuture;
  bool _isSimulationMode = false;
  String? _cacheInfo;
  bool _isOffline = false;
  bool _backgroundServiceEnabled = false;
  int? _currentWeatherCode;

  // Location
  LocationResult? _selectedLocation;
  String _currentLocationName = "Vị trí hiện tại";

  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    // 1. Khởi tạo Hive
    await _weatherRepository.init();

    // 2. Khởi tạo Notification
    await _weatherService.initNotification();

    // 3. Background Service
    try {
      await _backgroundService.initialize();
    } catch (e) {
      debugPrint('Background service error: $e');
    }

    // 4. Connectivity Listener
    _connectivity.onConnectivityChanged.listen((result) {
      if (!mounted) return;
      setState(() {
        _isOffline =
            !result.contains(ConnectivityResult.mobile) &&
            !result.contains(ConnectivityResult.wifi) &&
            !result.contains(ConnectivityResult.ethernet);
      });
    });

    // 5. Load Data
    _requestLocationAndLoad();
  }

  Future<void> _requestLocationAndLoad() async {
    try {
      await _weatherService.getCurrentLocation();
    } catch (_) {}

    if (mounted) {
      setState(() {
        _weatherFuture = _loadWeatherData();
      });
    }
  }

  Future<WeatherData> _loadWeatherData() async {
    try {
      final WeatherData data;

      if (_selectedLocation != null) {
        // Load theo địa điểm chọn
        data = await _weatherRepository.getWeatherData(
          latitude: _selectedLocation!.lat,
          longitude: _selectedLocation!.lon,
          locationName: _selectedLocation!.shortName,
        );

        if (mounted) {
          setState(() => _currentLocationName = _selectedLocation!.shortName);
        }

        final cacheInfo = await _weatherRepository.getCacheInfo(
          latitude: _selectedLocation!.lat,
          longitude: _selectedLocation!.lon,
        );
        if (mounted) setState(() => _cacheInfo = cacheInfo);
      } else {
        // Load vị trí hiện tại (GPS)
        data = await _weatherRepository.getWeatherData();

        if (mounted) {
          setState(
            () => _currentLocationName = data.locationName ?? "Vị trí hiện tại",
          );
        }

        final cacheInfo = await _weatherRepository.getCacheInfo();
        if (mounted) setState(() => _cacheInfo = cacheInfo);
      }

      return data;
    } catch (e) {
      // Fallback
      return await _weatherService.fetchWeather();
    }
  }

  void _checkWeather() {
    setState(() {
      _weatherFuture = _loadWeatherData();
    });

    _weatherFuture?.then((data) {
      _weatherService.sendImmediateNotification(data);
      _weatherRepository.getCacheInfo().then((info) {
        if (mounted) setState(() => _cacheInfo = info);
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _isOffline
                  ? "Đã tải dữ liệu từ cache. ${_cacheInfo ?? ''}"
                  : "Đã cập nhật dữ liệu mới nhất!",
            ),
            backgroundColor: Colors.blueAccent,
            behavior: SnackBarBehavior.floating, // Nổi lên cho đẹp
          ),
        );
      }
    });
  }

  void _showFloodAlert() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => _floodSimulation.buildFloodAlertScreen(),
      ),
    );
    _floodSimulation.simulateFloodAlert();
  }

  void _showLocationSearch() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => LocationSearchSheet(
        locationSearchService: _locationSearchService,
        onLocationSelected: (location) {
          setState(() {
            _selectedLocation = location;
            _weatherFuture = _loadWeatherData();
          });
          Navigator.pop(context);
        },
        onCurrentLocationSelected: () {
          setState(() {
            _selectedLocation = null;
            _currentLocationName = "Vị trí hiện tại";
            _weatherFuture = _loadWeatherData();
          });
          Navigator.pop(context);
        },
      ),
    );
  }

  void _showDeveloperSettings(BuildContext context) {
    DeveloperSettingsDialog.show(
      context,
      isSimulationMode: _isSimulationMode,
      backgroundServiceEnabled: _backgroundServiceEnabled,
      onSimulationModeChanged: (value) {
        setState(() => _isSimulationMode = value);
        if (value) _showFloodAlert();
      },
      onBackgroundServiceChanged: (value) async {
        setState(() => _backgroundServiceEnabled = value);
        if (value) {
          await _backgroundService.registerPeriodicTask();
        } else {
          await _backgroundService.cancelTask();
        }
      },
      onFloodAlertPressed: _showFloodAlert,
    );
  }

  @override
  Widget build(BuildContext context) {
    // Cấu hình Status Bar trong suốt để Background tràn lên
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light, // Icon màu trắng
      ),
    );

    return Scaffold(
      extendBodyBehindAppBar:
          true, // Quan trọng: Cho phép body tràn lên sau Appbar (nếu có)
      body: RealisticBackground(
        weatherCode: _currentWeatherCode ?? 0,
        child: SafeArea(
          child: Column(
            children: [
              // 1. App Bar
              WeatherAppBar(
                locationName: _currentLocationName,
                onSearchPressed: _showLocationSearch,
                onSettingsPressed: () => _showDeveloperSettings(context),
              ),

              // 2. Main Content (Refreshable)
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () async {
                    _checkWeather();
                    await _weatherFuture;
                  },
                  color: Colors.white,
                  backgroundColor: Colors.black.withOpacity(0.5),
                  child: _weatherFuture == null
                      ? const Center(
                          child: CircularProgressIndicator(color: Colors.white),
                        )
                      : FutureBuilder<WeatherData>(
                          future: _weatherFuture,
                          builder: (context, snapshot) {
                            if (snapshot.connectionState ==
                                ConnectionState.waiting) {
                              return const Center(
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                ),
                              );
                            } else if (snapshot.hasError) {
                              return _buildErrorView(snapshot.error);
                            } else if (snapshot.hasData) {
                              return _buildWeatherContent(snapshot.data!);
                            }
                            return const Center(
                              child: Text(
                                "Không có dữ liệu",
                                style: TextStyle(color: Colors.white),
                              ),
                            );
                          },
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- WIDGETS TÁCH RIÊNG (Clean Code) ---

  Widget _buildErrorView(Object? error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.cloud_off, size: 64, color: Colors.white70),
            const SizedBox(height: 16),
            Text(
              "Đã xảy ra lỗi:\n$error",
              style: const TextStyle(color: Colors.white, fontSize: 16),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () =>
                  setState(() => _weatherFuture = _loadWeatherData()),
              icon: const Icon(Icons.refresh),
              label: const Text("Thử lại"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white.withOpacity(0.2),
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Hàm này chứa toàn bộ logic hiển thị khi load thành công
  // Giúp hàm build() chính gọn gàng hơn
  Widget _buildWeatherContent(WeatherData data) {
    // 1. Cập nhật state (nhẹ)
    // Lưu ý: Trong thực tế nên tránh setState trong build,
    // nhưng ở đây dùng logic biến cục bộ thì ok
    if (_currentWeatherCode != data.dailyWeatherCode) {
      // Hack nhẹ để update background (chỉ chạy frame sau)
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted)
          setState(() => _currentWeatherCode = data.dailyWeatherCode);
      });
    }

    final theme = ThemeService.getThemeByTime();

    // 2. Logic xử lý dữ liệu (Heat Index, List...)
    final now = DateTime.now();

    // Tìm giờ hiện tại
    int currentHourIndex = 0;
    for (int i = 0; i < data.hourlyTime.length; i++) {
      // Logic: Lấy giờ gần nhất (trong vòng 30p)
      // Thêm DateTime.parse(...)
      if (DateTime.parse(
        data.hourlyTime[i],
      ).isAfter(now.subtract(const Duration(minutes: 30)))) {
        currentHourIndex = i;
        break;
      }
    }

    // Cắt dữ liệu 24h tới
    final endIndex = (currentHourIndex + 24 < data.hourlyTime.length)
        ? currentHourIndex + 24
        : data.hourlyTime.length;

    final futureHourlyTime = data.hourlyTime.sublist(
      currentHourIndex,
      endIndex,
    );
    final futureHourlyTemp = data.hourlyTemp.sublist(
      currentHourIndex,
      endIndex,
    );
    final futureHourlyWeatherCode = data.hourlyWeatherCode.sublist(
      currentHourIndex,
      endIndex,
    );
    final futureHourlyPrecipitation = data.hourlyPrecipitation.sublist(
      currentHourIndex,
      endIndex,
    );

    // Tính Heat Index
    double? heatIndex;
    String? heatWarning;
    if (data.humidity != null) {
      heatIndex = WeatherAnalyzer.calculateHeatIndex(
        data.currentTemp,
        data.humidity!,
      );
      heatWarning = WeatherAnalyzer.generateHeatWarning(
        data.currentTemp,
        data.humidity!,
      );
    }

    // 3. Trả về UI
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Column(
        children: [
          // Badge Offline
          StatusBadge(
            isOffline: _isOffline,
            cacheInfo: _cacheInfo,
            theme: theme,
          ),

          // Cảnh báo nhiệt độ (nếu có)
          if (heatIndex != null && heatIndex > 32)
            HeatWarningCard(heatWarning: heatWarning, theme: theme),

          // Card chính
          WeatherMainCard(
            data: data,
            heatIndex: heatIndex,
            heatWarning: heatWarning,
            theme: theme,
          ),

          // Card thông tin phụ
          WeatherInfoCards(data: data, heatIndex: heatIndex, theme: theme),

          // Card AQI
          const SizedBox(height: 16),
          AQICard(data: data),

          // Biểu đồ nhiệt độ
          const SizedBox(height: 16),
          if (futureHourlyTemp.isNotEmpty)
            HourlyForecastChart(
              hourlyTime: futureHourlyTime,
              hourlyTemp: futureHourlyTemp,
              hourlyWeatherCode: futureHourlyWeatherCode,
              hourlyPrecipitation: futureHourlyPrecipitation,
            ),

          // Dự báo 7 ngày
          const SizedBox(height: 16),
          DailyForecastList(dailyForecast: data.dailyForecast),

          // Nút cập nhật cuối trang
          const SizedBox(height: 24),
          CheckWeatherButton(onPressed: _checkWeather, theme: theme),
          const SizedBox(height: 40), // Padding đáy
        ],
      ),
    );
  }
}
