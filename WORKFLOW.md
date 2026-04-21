# WORKFLOW VÀ KIẾN TRÚC DỰ ÁN WEATHER APP

## 📋 TỔNG QUAN DỰ ÁN

Đây là một ứng dụng Flutter về thời tiết với các tính năng:
- Hiển thị thời tiết theo thời gian thực
- Offline-first với caching (Hive)
- Background service (WorkManager)
- Thông báo thông minh
- Theme động theo thời gian trong ngày
- Phân tích Heat Index và cảnh báo
- Tìm kiếm địa điểm

---

## 🏗️ KIẾN TRÚC TỔNG THỂ

Dự án sử dụng **Clean Architecture** với các lớp:

```
┌─────────────────────────────────────┐
│         UI Layer (Widgets)          │
│  - WeatherScreen, Cards, Charts    │
└──────────────┬──────────────────────┘
               │
┌──────────────▼──────────────────────┐
│      Business Logic Layer           │
│  - Services, Analyzers, Repositories│
└──────────────┬──────────────────────┘
               │
┌──────────────▼──────────────────────┐
│         Data Layer                   │
│  - WeatherService, Hive Cache        │
└─────────────────────────────────────┘
```

---

## 📁 CẤU TRÚC THƯ MỤC VÀ GIẢI THÍCH

### 1. **lib/main.dart** - Entry Point

**Công dụng:**
- Điểm khởi đầu của ứng dụng
- Quản lý state toàn cục
- Điều phối các service và repository
- Xử lý UI chính

**Lý do sử dụng các thành phần:**

#### `StatefulWidget` thay vì `StatelessWidget`
```dart
class WeatherScreen extends StatefulWidget
```
- **Lý do**: Cần quản lý state (weather data, location, cache info, offline status)
- State thay đổi khi: fetch data, refresh, chọn location mới, connectivity thay đổi

#### `Future<WeatherData>?` - Nullable Future
```dart
Future<WeatherData>? _weatherFuture;
```
- **Lý do**: 
  - Ban đầu chưa có data → `null`
  - Cho phép kiểm tra `null` trước khi dùng `FutureBuilder`
  - Tránh lỗi khi chưa khởi tạo

#### `FutureBuilder` trong `build()`
```dart
FutureBuilder<WeatherData>(
  future: _weatherFuture!,
  builder: (context, snapshot) { ... }
)
```
- **Lý do**: 
  - Xử lý async data một cách reactive
  - Tự động rebuild khi Future hoàn thành
  - Xử lý 3 trạng thái: loading, error, success

#### `RefreshIndicator`
```dart
RefreshIndicator(
  onRefresh: () async { ... }
)
```
- **Lý do**: 
  - UX chuẩn Material Design (pull-to-refresh)
  - User có thể refresh thủ công
  - Tích hợp sẵn animation

#### `SingleChildScrollView` với `Column`
```dart
SingleChildScrollView(
  child: Column(children: [...])
)
```
- **Lý do**: 
  - Nội dung dài (cards, charts, lists) cần scroll
  - Column để sắp xếp vertical
  - `physics: AlwaysScrollableScrollPhysics()` để luôn scroll được

#### `RealisticBackground` Widget
```dart
RealisticBackground(
  weatherCode: _currentWeatherCode ?? 0,
  child: ...
)
```
- **Lý do**: 
  - Tạo background động theo thời tiết
  - Tăng trải nghiệm người dùng
  - Tách riêng logic background để tái sử dụng

---

### 2. **lib/weather_service.dart** - API Service

**Công dụng:**
- Gọi API Open-Meteo để lấy dữ liệu thời tiết
- Xử lý location (GPS, geocoding)
- Parse JSON response thành model
- Gửi thông báo

**Lý do sử dụng:**

#### Class `WeatherData` - Model
```dart
class WeatherData {
  final double currentTemp;
  final double feelsLikeTemp;
  final int dailyWeatherCode;
  // ...
}
```
- **Lý do**: 
  - Type-safe: Dart compiler kiểm tra type
  - Immutable: `final` fields → an toàn, không bị thay đổi ngoài ý muốn
  - Dễ test và maintain

#### Factory Constructor `fromJson()`
```dart
factory WeatherData.fromJson(Map<String, dynamic> json, {String? locationName})
```
- **Lý do**: 
  - Tách logic parse khỏi constructor chính
  - Có thể tạo object từ nhiều nguồn (API, cache, mock)
  - Named parameter `locationName` để truyền thêm context

#### `http` package
```dart
import 'package:http/http.dart' as http;
```
- **Lý do**: 
  - Package chuẩn cho HTTP requests
  - Hỗ trợ async/await
  - Dễ test với mock

#### `geolocator` package
```dart
import 'package:geolocator/geolocator.dart';
```
- **Lý do**: 
  - Xử lý GPS và permissions tự động
  - Cross-platform (Android, iOS)
  - Có sẵn `checkPermission()`, `requestPermission()`

#### Enum `AQICategory`
```dart
enum AQICategory {
  good, moderate, unhealthySensitive, unhealthy, veryUnhealthy, unknown
}
```
- **Lý do**: 
  - Type-safe thay vì dùng string
  - Dễ switch-case
  - Compiler kiểm tra exhaustiveness

#### Computed Properties (Getters)
```dart
String get weatherDescription { ... }
Color get uvIndexColor { ... }
```
- **Lý do**: 
  - Tính toán dựa trên data hiện có
  - Không cần lưu thêm field
  - Tự động cập nhật khi data thay đổi

---

### 3. **lib/repositories/weather_repository.dart** - Repository Pattern

**Công dụng:**
- Tách biệt data access logic
- Implement offline-first strategy
- Quản lý cache với Hive

**Lý do sử dụng:**

#### Repository Pattern
```dart
class WeatherRepository {
  final WeatherService _weatherService;
  final Connectivity _connectivity;
}
```
- **Lý do**: 
  - **Separation of Concerns**: UI không biết về cache/API
  - **Single Responsibility**: Repository chỉ lo data access
  - **Dependency Injection**: Dễ test với mock
  - **Clean Architecture**: Tuân thủ nguyên tắc

#### Hive Database
```dart
import 'package:hive_flutter/hive_flutter.dart';
```
- **Lý do**: 
  - **Fast**: NoSQL database nhanh, lightweight
  - **No Code Generation**: Dùng `Map` thay vì `HiveObject` → không cần build_runner
  - **Offline-first**: Lưu data local, hoạt động offline
  - **Simple API**: Dễ dùng hơn SQLite

#### Offline-First Strategy
```dart
Future<WeatherData> getWeatherData() async {
  final hasInternet = await hasInternetConnection();
  
  if (hasInternet) {
    // Fetch API → Save cache → Return
  } else {
    // Get from cache → Return
  }
}
```
- **Lý do**: 
  - **User Experience**: App luôn có data, kể cả offline
  - **Performance**: Cache nhanh hơn API
  - **Reliability**: Không phụ thuộc mạng

#### `connectivity_plus` package
```dart
import 'package:connectivity_plus/connectivity_plus.dart';
```
- **Lý do**: 
  - Kiểm tra kết nối mạng
  - Listen connectivity changes
  - Cross-platform

#### Cache Key Strategy
```dart
String _getCacheKey(double? latitude, double? longitude) {
  return '${lat.toStringAsFixed(2)}_${lon.toStringAsFixed(2)}';
}
```
- **Lý do**: 
  - Cache theo location (mỗi location một cache)
  - Làm tròn tọa độ để cache gần nhau dùng chung
  - Dễ query và xóa

---

### 4. **lib/models/weather_cache.dart** - Cache Model

**Công dụng:**
- Model để lưu cache vào Hive
- Quản lý expiration time
- Format thời gian cache cho UI

**Lý do sử dụng:**

#### Class thay vì Map trực tiếp
```dart
class WeatherCache {
  final String locationName;
  final DateTime cachedAt;
  final DateTime expiresAt;
}
```
- **Lý do**: 
  - **Type Safety**: Compiler kiểm tra type
  - **Validation**: Có thể validate trong constructor
  - **Methods**: Có thể thêm logic (như `isValid`, `cachedAtString`)

#### Computed Property `isValid`
```dart
bool get isValid => DateTime.now().isBefore(expiresAt);
```
- **Lý do**: 
  - Tự động kiểm tra cache còn hợp lệ
  - Không cần lưu thêm field
  - Dễ đọc và maintain

#### String Formatting Method
```dart
String get cachedAtString {
  final diff = now.difference(cachedAt);
  if (diff.inMinutes < 1) return 'Vừa cập nhật';
  // ...
}
```
- **Lý do**: 
  - Format thân thiện với user
  - Tự động cập nhật theo thời gian
  - Tách logic format khỏi UI

---

### 5. **lib/services/background_service.dart** - Background Service

**Công dụng:**
- Chạy task định kỳ trong background
- Kiểm tra thời tiết và gửi cảnh báo
- Sử dụng WorkManager

**Lý do sử dụng:**

#### `workmanager` package
```dart
import 'package:workmanager/workmanager.dart';
```
- **Lý do**: 
  - **Background Execution**: Chạy khi app đóng
  - **Battery Efficient**: OS quản lý, không drain battery
  - **Periodic Tasks**: Chạy định kỳ (mỗi 4 giờ)
  - **Constraints**: Chỉ chạy khi có mạng, không cần charging

#### Top-level Function `callbackDispatcher`
```dart
@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async { ... });
}
```
- **Lý do**: 
  - **Isolate**: Chạy trong isolate riêng (không phải main thread)
  - **@pragma('vm:entry-point')**: Dart compiler không tree-shake function này
  - **Top-level**: Phải là top-level để isolate có thể gọi

#### Constraints trong `registerPeriodicTask`
```dart
constraints: Constraints(
  networkType: NetworkType.connected,
  requiresBatteryNotLow: false,
  // ...
)
```
- **Lý do**: 
  - **NetworkType.connected**: Chỉ chạy khi có mạng (cần fetch API)
  - **requiresBatteryNotLow: false**: Cho phép chạy ngay cả pin thấp (quan trọng)
  - Tối ưu battery và performance

---

### 6. **lib/services/theme_service.dart** - Theme Management

**Công dụng:**
- Quản lý theme theo thời gian trong ngày
- Cung cấp màu sắc nhất quán
- Tự động thay đổi theo giờ

**Lý do sử dụng:**

#### Static Method `getThemeByTime()`
```dart
static TimeBasedTheme getThemeByTime() {
  final hour = DateTime.now().hour;
  if (hour >= 5 && hour < 8) { ... }
}
```
- **Lý do**: 
  - **No Instance Needed**: Không cần tạo object
  - **Utility Function**: Chỉ tính toán, không có state
  - **Easy to Call**: `ThemeService.getThemeByTime()`

#### Class `TimeBasedTheme`
```dart
class TimeBasedTheme {
  final List<Color> primaryGradient;
  final Color primaryColor;
  final Color secondaryColor;
  // ...
}
```
- **Lý do**: 
  - **Group Related Data**: Nhóm các màu liên quan
  - **Type Safety**: Compiler kiểm tra
  - **Reusable**: Có thể dùng ở nhiều nơi

#### Gradient Colors
```dart
primaryGradient: [Color(0xFFBBDEFB), Color(0xFFFFF59D)]
```
- **Lý do**: 
  - **Visual Appeal**: Gradient đẹp hơn solid color
  - **Smooth Transition**: Chuyển màu mượt
  - **Modern UI**: Phù hợp Material Design 3

#### Time-based Logic
```dart
if (hour >= 5 && hour < 8) { // Sáng sớm
  return TimeBasedTheme(...);
}
```
- **Lý do**: 
  - **User Experience**: Theme phù hợp thời gian (sáng → tối)
  - **Visual Feedback**: User biết thời gian trong ngày
  - **Aesthetic**: Đẹp hơn theme cố định

---

### 7. **lib/services/weather_analyzer.dart** - Business Logic

**Công dụng:**
- Tính toán Heat Index (nhiệt độ cảm nhận)
- Phân tích và đánh giá mức độ nguy hiểm
- Tạo cảnh báo thông minh

**Lý do sử dụng:**

#### Static Methods
```dart
class WeatherAnalyzer {
  static double calculateHeatIndex(double temperatureC, double humidity) { ... }
}
```
- **Lý do**: 
  - **Pure Functions**: Không có side effects, dễ test
  - **No State**: Không cần instance
  - **Reusable**: Có thể gọi từ bất kỳ đâu

#### Scientific Formula Implementation
```dart
final hi = -42.379 +
    2.04901523 * tempF +
    10.14333127 * humidity -
    // ... công thức NWS
```
- **Lý do**: 
  - **Accuracy**: Dùng công thức chuẩn từ NWS (National Weather Service)
  - **Real-world Application**: Áp dụng kiến thức thực tế
  - **Professional**: Chứng minh hiểu về domain knowledge

#### Enum `HeatDangerLevel`
```dart
enum HeatDangerLevel {
  safe, caution, danger, extreme, critical
}
```
- **Lý do**: 
  - **Categorization**: Phân loại rõ ràng
  - **Type Safety**: Thay vì dùng số hoặc string
  - **Easy to Compare**: `dangerLevel.index >= HeatDangerLevel.danger.index`

#### Method Chaining
```dart
final heatIndex = WeatherAnalyzer.calculateHeatIndex(temp, humidity);
final dangerLevel = WeatherAnalyzer.evaluateHeatDanger(heatIndex);
final warning = WeatherAnalyzer.generateHeatWarning(temp, humidity);
```
- **Lý do**: 
  - **Separation**: Mỗi method làm một việc
  - **Composable**: Có thể kết hợp
  - **Testable**: Dễ test từng phần

---

### 8. **lib/widgets/weather_main_card.dart** - Main Temperature Card

**Công dụng:**
- Hiển thị nhiệt độ chính, location, mô tả thời tiết
- Weather animation
- Heat Index warning

**Lý do sử dụng:**

#### `StatelessWidget`
```dart
class WeatherMainCard extends StatelessWidget
```
- **Lý do**: 
  - **No Internal State**: Chỉ hiển thị data từ parent
  - **Performance**: Không rebuild không cần thiết
  - **Simple**: Dễ maintain

#### `Container` với `BoxDecoration`
```dart
Container(
  decoration: BoxDecoration(
    color: Colors.white.withOpacity(0.15),
    borderRadius: BorderRadius.circular(20),
    border: Border.all(...),
    boxShadow: [...],
  ),
)
```
- **Lý do**: 
  - **Glassmorphism**: Hiệu ứng kính mờ (modern UI)
  - **Visual Hierarchy**: Card nổi bật so với background
  - **Consistency**: Cùng style với các card khác

#### Conditional Rendering
```dart
if (data.locationName != null)
  Row(children: [...])
```
- **Lý do**: 
  - **Null Safety**: Tránh lỗi khi `locationName` null
  - **Flexible**: Có thể ẩn/hiện theo data
  - **Clean Code**: Dễ đọc hơn ternary operator phức tạp

#### `Stack` cho Weather Animation
```dart
Stack(
  alignment: Alignment.center,
  children: [
    WeatherParticles(...), // Background particles
    WeatherAnimation(...), // Main icon
  ],
)
```
- **Lý do**: 
  - **Layering**: Xếp chồng các widget
  - **Visual Effect**: Particles tạo hiệu ứng mưa/tuyết
  - **Performance**: Stack nhẹ hơn nhiều widget riêng lẻ

---

### 9. **lib/widgets/hourly_forecast_chart.dart** - Chart Widget

**Công dụng:**
- Hiển thị biểu đồ nhiệt độ 24 giờ
- Interactive chart với tooltip
- Hourly forecast cards

**Lý do sử dụng:**

#### `fl_chart` package
```dart
import 'package:fl_chart/fl_chart.dart';
```
- **Lý do**: 
  - **Beautiful Charts**: Chart đẹp, customizable
  - **Interactive**: Hỗ trợ touch, tooltip
  - **Performance**: Render nhanh, smooth
  - **Rich Features**: Gradient, animation, custom painters

#### `LineChart` với Gradient
```dart
LineChartBarData(
  gradient: LinearGradient(
    colors: [Colors.blue, Colors.cyan, Colors.amber, Colors.orange, Colors.red],
  ),
)
```
- **Lý do**: 
  - **Visual Appeal**: Gradient đẹp hơn solid line
  - **Temperature Mapping**: Màu sắc phản ánh nhiệt độ (xanh → đỏ)
  - **Modern UI**: Phù hợp Material Design

#### `SingleChildScrollView` với `Axis.horizontal`
```dart
SingleChildScrollView(
  scrollDirection: Axis.horizontal,
  child: SizedBox(
    width: hourlyTemp.length * 60.0,
    child: LineChart(...),
  ),
)
```
- **Lý do**: 
  - **Horizontal Scroll**: Chart dài cần scroll ngang
  - **Fixed Width**: Mỗi giờ 60px → dễ đọc
  - **Responsive**: Tự động điều chỉnh theo số lượng data

#### `ListView.builder` cho Hourly Cards
```dart
ListView.builder(
  scrollDirection: Axis.horizontal,
  itemCount: hourlyTemp.length > 12 ? 12 : hourlyTemp.length,
  itemBuilder: (context, index) { ... }
)
```
- **Lý do**: 
  - **Lazy Loading**: Chỉ render items visible
  - **Performance**: Không render tất cả items cùng lúc
  - **Horizontal Scroll**: Scroll ngang để xem nhiều giờ

#### `LineTouchData` với Custom Tooltip
```dart
LineTouchData(
  touchTooltipData: LineTouchTooltipData(
    getTooltipItems: (touchedSpots) { ... }
  ),
)
```
- **Lý do**: 
  - **User Interaction**: User có thể touch để xem chi tiết
  - **Rich Information**: Tooltip hiển thị nhiều thông tin (temp, humidity, rain)
  - **Customizable**: Có thể tùy chỉnh style, content

---

### 10. **lib/widgets/realistic_background.dart** - Background Widget

**Công dụng:**
- Tạo background động theo thời tiết
- Gradient và particles effects

**Lý do sử dụng:**

#### `CustomPaint` hoặc `Container` với Gradient
```dart
Container(
  decoration: BoxDecoration(
    gradient: LinearGradient(
      colors: _getWeatherGradient(weatherCode, theme),
    ),
  ),
)
```
- **Lý do**: 
  - **Dynamic Background**: Thay đổi theo thời tiết
  - **Performance**: Gradient render nhanh
  - **Smooth**: Chuyển màu mượt

---

## 🔄 WORKFLOW CHI TIẾT

### 1. **App Khởi Động (main.dart → initState)**

```
1. MyApp.build() → MaterialApp
   └─> home: WeatherScreen()

2. WeatherScreen.initState()
   └─> _initializeApp()
       ├─> _weatherRepository.init()          // Khởi tạo Hive
       ├─> _weatherService.initNotification() // Khởi tạo notifications
       ├─> _backgroundService.initialize()    // Khởi tạo WorkManager
       ├─> _checkConnectivity()               // Listen connectivity changes
       └─> _requestLocationAndLoad()          // Request GPS + Load data
```

**Lý do thứ tự:**
- Repository init trước → Cần Hive sẵn sàng
- Notification init → Cần sẵn sàng để gửi thông báo
- Background service → Không block UI, có thể fail trên web
- Connectivity check → Cần biết online/offline
- Location + Load → Cuối cùng, cần tất cả service sẵn sàng

---

### 2. **Load Weather Data (Repository Pattern)**

```
_requestLocationAndLoad()
  └─> _loadWeatherData()
      └─> _weatherRepository.getWeatherData()
          ├─> hasInternetConnection()?
          │   ├─> YES: _weatherService.fetchWeather()
          │   │       ├─> getCurrentLocation() (nếu chưa có)
          │   │       ├─> http.get(Open-Meteo API)
          │   │       ├─> WeatherData.fromJson()
          │   │       ├─> fetchAQI() (API khác)
          │   │       └─> Return WeatherData
          │   │
          │   └─> _saveToCache() → Hive.box.put()
          │
          └─> NO: _getFromCache()
                  └─> Hive.box.get() → WeatherData.fromCacheJson()
```

**Lý do:**
- **Offline-first**: Ưu tiên cache, chỉ fetch khi cần
- **Fallback**: Nếu API lỗi, vẫn có cache
- **Performance**: Cache nhanh hơn API

---

### 3. **UI Rendering (FutureBuilder)**

```
FutureBuilder<WeatherData>(
  future: _weatherFuture,
  builder: (context, snapshot) {
    switch (snapshot.connectionState) {
      case ConnectionState.waiting:
        └─> CircularProgressIndicator()
      
      case ConnectionState.done:
        if (snapshot.hasError:
          └─> Error Widget + Retry Button
        else if (snapshot.hasData:
          └─> SingleChildScrollView(
                child: Column([
                  StatusBadge(),
                  HeatWarningCard() (nếu cần),
                  WeatherMainCard(),
                  WeatherInfoCards(),
                  AQICard(),
                  HourlyForecastChart(),
                  DailyForecastList(),
                  CheckWeatherButton(),
                ])
              )
    }
  }
)
```

**Lý do:**
- **Reactive**: Tự động rebuild khi Future thay đổi
- **Error Handling**: Xử lý lỗi rõ ràng
- **Loading State**: Hiển thị loading indicator

---

### 4. **Background Service (WorkManager)**

```
WorkManager.registerPeriodicTask()
  └─> Chạy mỗi 4 giờ
      └─> callbackDispatcher()
          ├─> WeatherRepository.getWeatherData()
          ├─> WeatherAnalyzer.calculateHeatIndex()
          ├─> WeatherAnalyzer.evaluateHeatDanger()
          └─> Nếu nguy hiểm:
              └─> _sendNotification()
```

**Lý do:**
- **Periodic**: Chạy định kỳ, không cần app mở
- **Smart**: Chỉ gửi thông báo khi cần (nguy hiểm)
- **Battery Efficient**: OS quản lý, không drain battery

---

### 5. **Theme Management**

```
ThemeService.getThemeByTime()
  └─> DateTime.now().hour
      ├─> 5-8h: Sáng sớm (xanh nhạt, vàng)
      ├─> 8-11h: Buổi sáng (vàng, cam)
      ├─> 11-14h: Buổi trưa (cam, đỏ)
      ├─> 14-17h: Buổi chiều (cam đỏ, hồng)
      ├─> 17-19h: Hoàng hôn (tím, xanh)
      ├─> 19-22h: Buổi tối (xanh đậm)
      └─> 22-5h: Đêm khuya (đen, xanh đậm)

_getCurrentTheme() → TimeBasedTheme
  └─> Dùng cho tất cả widgets (màu, gradient)
```

**Lý do:**
- **Dynamic**: Thay đổi theo thời gian
- **Consistent**: Tất cả widgets dùng cùng theme
- **Aesthetic**: Đẹp, phù hợp thời gian

---

## 🎨 LÝ DO SỬ DỤNG CÁC WIDGET/LAYOUT

### 1. **Column + SingleChildScrollView**

```dart
SingleChildScrollView(
  child: Column(children: [...])
)
```

**Lý do:**
- **Vertical Layout**: Nội dung xếp dọc (card → chart → list)
- **Scrollable**: Nội dung dài cần scroll
- **Simple**: Dễ implement, không cần phức tạp

---

### 2. **Container với BoxDecoration (Glassmorphism)**

```dart
Container(
  decoration: BoxDecoration(
    color: Colors.white.withOpacity(0.15),
    borderRadius: BorderRadius.circular(20),
    border: Border.all(...),
    boxShadow: [...],
  ),
)
```

**Lý do:**
- **Modern UI**: Glassmorphism trend (2020-2024)
- **Visual Hierarchy**: Card nổi bật
- **Aesthetic**: Đẹp, professional

---

### 3. **Row cho Info Cards**

```dart
Row(
  children: [
    Expanded(child: WeatherInfoCard(...)),
    Expanded(child: WeatherInfoCard(...)),
    Expanded(child: WeatherInfoCard(...)),
  ],
)
```

**Lý do:**
- **Horizontal Layout**: 3 cards ngang nhau
- **Expanded**: Chia đều không gian
- **Responsive**: Tự động điều chỉnh theo màn hình

---

### 4. **Stack cho Weather Animation**

```dart
Stack(
  children: [
    WeatherParticles(...), // Background
    WeatherAnimation(...), // Foreground
  ],
)
```

**Lý do:**
- **Layering**: Particles ở sau, icon ở trước
- **Visual Effect**: Tạo hiệu ứng mưa/tuyết
- **Performance**: Stack nhẹ, render nhanh

---

### 5. **ListView.builder cho Daily Forecast**

```dart
ListView.builder(
  itemCount: dailyForecast.length,
  itemBuilder: (context, index) => DailyForecastItem(...),
)
```

**Lý do:**
- **Lazy Loading**: Chỉ render items visible
- **Performance**: Không render tất cả cùng lúc
- **Dynamic**: Tự động điều chỉnh theo số lượng items

---

## 📦 LÝ DO SỬ DỤNG CÁC PACKAGE

### 1. **http** - HTTP Requests
- **Lý do**: Package chuẩn, async/await, dễ test

### 2. **hive + hive_flutter** - Local Database
- **Lý do**: Fast, no code generation, offline-first

### 3. **geolocator** - GPS Location
- **Lý do**: Cross-platform, tự động xử lý permissions

### 4. **connectivity_plus** - Network Status
- **Lý do**: Kiểm tra kết nối, listen changes

### 5. **workmanager** - Background Tasks
- **Lý do**: Chạy background, battery efficient

### 6. **flutter_local_notifications** - Notifications
- **Lý do**: Local notifications, không cần server

### 7. **fl_chart** - Charts
- **Lý do**: Đẹp, interactive, customizable

### 8. **intl** - Internationalization
- **Lý do**: Format date/time, số, currency

### 9. **lottie** - Animations
- **Lý do**: Animation đẹp, nhẹ, dễ dùng

---

## 🎯 TÓM TẮT KIẾN TRÚC

1. **Clean Architecture**: Tách biệt UI, Business Logic, Data
2. **Repository Pattern**: Tách data access, offline-first
3. **Service Layer**: Tách business logic (analyzer, theme, notification)
4. **Widget Composition**: Tách UI thành widgets nhỏ, reusable
5. **State Management**: StatefulWidget + FutureBuilder (đơn giản, đủ dùng)
6. **Offline-First**: Cache với Hive, hoạt động offline
7. **Background Service**: WorkManager cho periodic tasks
8. **Theme System**: Dynamic theme theo thời gian

---

## ✅ BEST PRACTICES ĐƯỢC ÁP DỤNG

1. **Separation of Concerns**: Mỗi class/file làm một việc
2. **DRY (Don't Repeat Yourself)**: Tái sử dụng widgets, services
3. **Type Safety**: Dùng type, enum thay vì string
4. **Error Handling**: Try-catch, null safety
5. **Performance**: Lazy loading, caching, efficient rendering
6. **User Experience**: Loading states, error states, offline support
7. **Code Organization**: Thư mục rõ ràng (models, services, widgets, repositories)
8. **Documentation**: Comments giải thích logic phức tạp

---

**Kết luận**: Dự án sử dụng Clean Architecture với Repository Pattern, offline-first strategy, và các best practices của Flutter để tạo một ứng dụng thời tiết hoàn chỉnh, đẹp, và hiệu quả.



