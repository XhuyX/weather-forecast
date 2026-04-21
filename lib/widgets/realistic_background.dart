import 'package:flutter/material.dart';
import 'dart:math';

/// Widget tạo background chân thực như ảnh chụp, thay đổi theo thời gian
/// Hoạt động offline vì chỉ dựa vào DateTime.now()
class RealisticBackground extends StatefulWidget {
  final int weatherCode;
  final Widget child;

  const RealisticBackground({
    super.key,
    required this.weatherCode,
    required this.child,
  });

  @override
  State<RealisticBackground> createState() => _RealisticBackgroundState();
}

class _RealisticBackgroundState extends State<RealisticBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 30),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Background sky với animation
        AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return CustomPaint(
              painter: RealisticSkyPainter(
                weatherCode: widget.weatherCode,
                animationValue: _controller.value,
              ),
              size: Size.infinite,
            );
          },
        ),
        // Content layer
        widget.child,
      ],
    );
  }
}

/// Custom painter vẽ sky chân thực
class RealisticSkyPainter extends CustomPainter {
  final int weatherCode;
  final double animationValue;

  RealisticSkyPainter({
    required this.weatherCode,
    required this.animationValue,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    final now = DateTime.now();
    final hour = now.hour;
    final minute = now.minute;
    final timeOfDay = hour + minute / 60.0;

    // Xác định thời điểm trong ngày
    final isNight = hour >= 20 || hour < 6;
    final isDawn = hour >= 5 && hour < 7;
    final isDusk = hour >= 18 && hour < 20;
    final isDay = hour >= 7 && hour < 18;

    // Vẽ sky gradient với ánh sáng tự nhiên
    _drawSky(canvas, size, timeOfDay, isNight, isDawn, isDusk, isDay);

    // Vẽ mây phía sau mặt trời/trăng (tầng xa)
    _drawClouds(canvas, size, animationValue, isNight, isBackground: true);

    // Vẽ mặt trời/mặt trăng
    _drawSunOrMoon(canvas, size, timeOfDay, isNight);

    // Vẽ mây phía trước (tầng gần)
    _drawClouds(canvas, size, animationValue, isNight, isBackground: false);

    // Vẽ mưa với hiệu ứng 3D parallax
    if (_shouldShowRain()) {
      _drawRain(canvas, size, animationValue);
    }

    // Vẽ sao nếu đêm
    if (isNight) {
      _drawStars(canvas, size, animationValue);
    }

    // Vẽ vignette (viền tối viền màn hình) cho độ sâu
    _drawVignette(canvas, size);
  }

  // ============ NÂNG CẤP: Vẽ trời với ánh sáng tự nhiên (Radial + Linear) ============
  void _drawSky(
    Canvas canvas,
    Size size,
    double timeOfDay,
    bool isNight,
    bool isDawn,
    bool isDusk,
    bool isDay,
  ) {
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);

    // 1. Vẽ nền Linear Gradient cơ bản
    Gradient baseGradient;

    if (isNight) {
      baseGradient = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFF0B1026),
          Color(0xFF1A1A3E),
          Color(0xFF2C2C54),
          Color(0xFF1F1F3D),
          Color(0xFF0F0F23),
        ],
        stops: [0.0, 0.25, 0.5, 0.75, 1.0],
      );
    } else if (isDawn) {
      final dawnProgress = (timeOfDay - 5) / 2;
      baseGradient = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color.lerp(Color(0xFF1A1A3E), Color(0xFF4A5F8F), dawnProgress)!,
          Color.lerp(Color(0xFF6B5B95), Color(0xFF8FA3C4), dawnProgress)!,
          Color.lerp(Color(0xFFFFA07A), Color(0xFFFFE5B4), dawnProgress)!,
          Color.lerp(Color(0xFFFFB347), Color(0xFFFFE8CC), dawnProgress)!,
          Color(0xFFFFE8CC),
        ],
        stops: [0.0, 0.25, 0.5, 0.75, 1.0],
      );
    } else if (isDusk) {
      final duskProgress = (timeOfDay - 18) / 2;
      baseGradient = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color.lerp(Color(0xFF4A5F8F), Color(0xFF2C3E5E), duskProgress)!,
          Color.lerp(Color(0xFFE8735D), Color(0xFF9B4F6F), duskProgress)!,
          Color.lerp(Color(0xFFFFA07A), Color(0xFFB565A7), duskProgress)!,
          Color.lerp(Color(0xFFFFB347), Color(0xFF5D3FD3), duskProgress)!,
          Color.lerp(Color(0xFF4A5568), Color(0xFF1A1A2E), duskProgress)!,
        ],
        stops: [0.0, 0.2, 0.4, 0.7, 1.0],
      );
    } else {
      final dayProgress = (timeOfDay - 7) / 11;
      baseGradient = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color.lerp(Color(0xFF5B9BD5), Color(0xFF0077BE), dayProgress)!,
          Color.lerp(Color(0xFF87CEEB), Color(0xFF4A9FDB), dayProgress)!,
          Color.lerp(Color(0xFFA8D8EA), Color(0xFF7CB9E8), dayProgress)!,
          Color.lerp(Color(0xFFD4E6F1), Color(0xFFB0D4E8), dayProgress)!,
          Color(0xFFE8F4F8),
        ],
        stops: [0.0, 0.3, 0.6, 0.85, 1.0],
      );
    }

    canvas.drawRect(rect, Paint()..shader = baseGradient.createShader(rect));

    // 2. [MỚI] Vẽ lớp ánh sáng mặt trời/trăng (Radial Gradient)
    final sunPos = _calculateSunPosition(size, timeOfDay, isNight);

    List<Color> glowColors;
    double glowRadius;

    if (isNight) {
      glowColors = [
        Colors.white.withOpacity(0.08),
        Color(0xFF2C3E50).withOpacity(0.03),
        Colors.transparent,
      ];
      glowRadius = 1.2;
    } else if (isDawn) {
      glowColors = [
        Color(0xFFFFE5B4).withOpacity(0.5),
        Color(0xFFFFB347).withOpacity(0.3),
        Color(0xFFFFA07A).withOpacity(0.15),
        Colors.transparent,
      ];
      glowRadius = 1.8;
    } else if (isDusk) {
      glowColors = [
        Color(0xFFFFB347).withOpacity(0.6),
        Color(0xFFFFA07A).withOpacity(0.4),
        Color(0xFFE8735D).withOpacity(0.2),
        Colors.transparent,
      ];
      glowRadius = 1.8;
    } else {
      glowColors = [
        Colors.white.withOpacity(0.35),
        Color(0xFFFFFFCC).withOpacity(0.2),
        Color(0xFFFFE5B4).withOpacity(0.1),
        Colors.transparent,
      ];
      glowRadius = 1.5;
    }

    final glowGradient = RadialGradient(
      center: Alignment(
        (sunPos.dx / size.width) * 2 - 1,
        (sunPos.dy / size.height) * 2 - 1,
      ),
      radius: glowRadius,
      colors: glowColors,
    );

    final glowPaint = Paint()
      ..shader = glowGradient.createShader(rect)
      ..blendMode = BlendMode.screen; // Blend mode tự nhiên

    canvas.drawRect(rect, glowPaint);
  }

  // ============ Tính vị trí mặt trời/trăng ============
  Offset _calculateSunPosition(Size size, double timeOfDay, bool isNight) {
    double sunProgress;

    if (isNight) {
      sunProgress = 0.7;
    } else {
      if (timeOfDay < 6) {
        sunProgress = 0.0;
      } else if (timeOfDay > 18) {
        sunProgress = 1.0;
      } else {
        sunProgress = (timeOfDay - 6) / 12;
      }
    }

    final yPosition =
        size.height * 0.25 - (sin(sunProgress * pi) * size.height * 0.15);
    final xPosition = size.width * 0.2 + (sunProgress * size.width * 0.6);

    return Offset(xPosition, yPosition);
  }

  void _drawSunOrMoon(
    Canvas canvas,
    Size size,
    double timeOfDay,
    bool isNight,
  ) {
    final position = _calculateSunPosition(size, timeOfDay, isNight);

    if (isNight) {
      // Vẽ mặt trăng với hào quang mềm mại hơn
      final moonGlowPaint = Paint()
        ..color = Colors.white.withOpacity(0.2)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 45);
      canvas.drawCircle(position, 55, moonGlowPaint);

      final moonGlowPaint2 = Paint()
        ..color = Colors.white.withOpacity(0.15)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 25);
      canvas.drawCircle(position, 35, moonGlowPaint2);

      // Mặt trăng chính với gradient
      final moonGradient = RadialGradient(
        colors: [Color(0xFFFAFAFA), Color(0xFFF4F6F8)],
      );
      final moonPaint = Paint()
        ..shader = moonGradient.createShader(
          Rect.fromCircle(center: position, radius: 28),
        );
      canvas.drawCircle(position, 28, moonPaint);

      // Phần tối mặt trăng
      final shadowPaint = Paint()
        ..color = Color(0xFF1A1A3E).withOpacity(0.6)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(
        Offset(position.dx - 10, position.dy - 10),
        24,
        shadowPaint,
      );

      // Miệng núi
      final craterPaint = Paint()
        ..color = Color(0xFFE0E4E8)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(
        Offset(position.dx + 8, position.dy + 5),
        4,
        craterPaint,
      );
      canvas.drawCircle(
        Offset(position.dx - 5, position.dy + 10),
        3,
        craterPaint,
      );
      canvas.drawCircle(
        Offset(position.dx + 2, position.dy - 8),
        2.5,
        craterPaint,
      );
    } else {
      // Hào quang mặt trời (nhiều lớp mượt hơn)
      final outerGlowPaint = Paint()
        ..color = Color(0xFFFFE5B4).withOpacity(0.25)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 70);
      canvas.drawCircle(position, 90, outerGlowPaint);

      final midGlowPaint = Paint()
        ..color = Color(0xFFFFD700).withOpacity(0.35)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 40);
      canvas.drawCircle(position, 60, midGlowPaint);

      final innerGlowPaint = Paint()
        ..color = Color(0xFFFFA500).withOpacity(0.45)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 22);
      canvas.drawCircle(position, 42, innerGlowPaint);

      // Mặt trời chính với gradient đẹp hơn
      final sunGradient = RadialGradient(
        colors: [Color(0xFFFFFFF0), Color(0xFFFFFACD), Color(0xFFFFD700)],
        stops: [0.0, 0.5, 1.0],
      );
      final sunPaint = Paint()
        ..shader = sunGradient.createShader(
          Rect.fromCircle(center: position, radius: 32),
        );
      canvas.drawCircle(position, 32, sunPaint);
    }
  }

  // ============ NÂNG CẤP: Mây có tầng sâu (parallax) ============
  void _drawClouds(
    Canvas canvas,
    Size size,
    double animationValue,
    bool isNight, {
    required bool isBackground,
  }) {
    final clouds = isBackground
        ? [
            // Tầng xa (nhỏ, mờ, chậm)
            {
              'x': 0.15,
              'y': 0.08,
              'size': 50.0,
              'speed': 0.08,
              'opacity': 0.15,
            },
            {'x': 0.5, 'y': 0.12, 'size': 55.0, 'speed': 0.06, 'opacity': 0.12},
            {'x': 0.75, 'y': 0.1, 'size': 45.0, 'speed': 0.09, 'opacity': 0.18},
          ]
        : [
            // Tầng gần (to, rõ, nhanh hơn)
            {'x': 0.1, 'y': 0.15, 'size': 75.0, 'speed': 0.15, 'opacity': 0.45},
            {'x': 0.35, 'y': 0.22, 'size': 95.0, 'speed': 0.12, 'opacity': 0.4},
            {'x': 0.6, 'y': 0.18, 'size': 68.0, 'speed': 0.18, 'opacity': 0.35},
            {'x': 0.2, 'y': 0.32, 'size': 85.0, 'speed': 0.14, 'opacity': 0.3},
            {
              'x': 0.75,
              'y': 0.28,
              'size': 78.0,
              'speed': 0.16,
              'opacity': 0.35,
            },
            {'x': 0.45, 'y': 0.38, 'size': 62.0, 'speed': 0.2, 'opacity': 0.25},
          ];

    for (var cloud in clouds) {
      final x =
          ((cloud['x'] as double) * size.width +
                  animationValue * (cloud['speed'] as double) * size.width) %
              (size.width + 200) -
          100;
      final y = size.height * (cloud['y'] as double);
      final cloudSize = cloud['size'] as double;
      final opacity = (cloud['opacity'] as double) * (isNight ? 0.25 : 1.0);

      _drawCloudShape(
        canvas,
        Offset(x, y),
        cloudSize,
        opacity,
        isNight,
        isBackground,
      );
    }
  }

  void _drawCloudShape(
    Canvas canvas,
    Offset center,
    double size,
    double opacity,
    bool isNight,
    bool isBackground,
  ) {
    final cloudColor = isNight
        ? Colors.white.withOpacity(opacity * 0.35)
        : Colors.white.withOpacity(opacity);
    final shadowColor = isNight
        ? Colors.black.withOpacity(opacity * 0.08)
        : Colors.grey.withOpacity(opacity * 0.15);

    // Blur mạnh hơn cho tầng xa
    final blurAmount = isBackground ? 5.0 : 3.0;

    // Shadow layer
    final shadowPaint = Paint()
      ..color = shadowColor
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, blurAmount + 5);

    canvas.drawCircle(
      Offset(center.dx + 2, center.dy + 2),
      size * 0.6,
      shadowPaint,
    );

    // Main cloud
    final cloudPaint = Paint()
      ..color = cloudColor
      ..style = PaintingStyle.fill
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, blurAmount);

    // Vẽ nhiều hình tròn tạo hình mây tự nhiên
    canvas.drawCircle(Offset(center.dx, center.dy), size * 0.55, cloudPaint);
    canvas.drawCircle(
      Offset(center.dx + size * 0.4, center.dy - size * 0.1),
      size * 0.65,
      cloudPaint,
    );
    canvas.drawCircle(
      Offset(center.dx + size * 0.8, center.dy),
      size * 0.5,
      cloudPaint,
    );
    canvas.drawCircle(
      Offset(center.dx + size * 0.2, center.dy - size * 0.25),
      size * 0.45,
      cloudPaint,
    );
    canvas.drawCircle(
      Offset(center.dx + size * 0.6, center.dy - size * 0.28),
      size * 0.48,
      cloudPaint,
    );
    canvas.drawCircle(
      Offset(center.dx - size * 0.2, center.dy + size * 0.1),
      size * 0.4,
      cloudPaint,
    );
  }

  // ============ NÂNG CẤP: Mưa 3D Parallax ============
  void _drawRain(Canvas canvas, Size size, double animationValue) {
    final random = Random(42);

    // Lớp 1: Mưa xa (mờ, chậm, nhỏ)
    _drawRainLayer(
      canvas,
      size,
      animationValue,
      random,
      count: 80,
      speed: 300,
      length: 10,
      width: 1.0,
      opacity: 0.2,
    );

    // Lớp 2: Mưa vừa (vừa phải)
    _drawRainLayer(
      canvas,
      size,
      animationValue,
      random,
      count: 40,
      speed: 500,
      length: 15,
      width: 2.0,
      opacity: 0.4,
    );

    // Lớp 3: Mưa gần (rõ, nhanh, to - hiệu ứng tạt vào mặt)
    _drawRainLayer(
      canvas,
      size,
      animationValue,
      random,
      count: 15,
      speed: 800,
      length: 25,
      width: 3.0,
      opacity: 0.7,
    );
  }

  void _drawRainLayer(
    Canvas canvas,
    Size size,
    double animationValue,
    Random random, {
    required int count,
    required double speed,
    required double length,
    required double width,
    required double opacity,
  }) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(opacity)
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    for (int i = 0; i < count; i++) {
      final x = random.nextDouble() * size.width;
      final startY = random.nextDouble() * size.height;
      final currentY =
          (startY + animationValue * speed) % (size.height + length) - length;

      // Góc nghiêng tự nhiên hơn (gió)
      final windOffset = width * 2.5;

      canvas.drawLine(
        Offset(x, currentY),
        Offset(x - windOffset, currentY + length),
        paint,
      );
    }
  }

  void _drawStars(Canvas canvas, Size size, double animationValue) {
    final starPaint = Paint()..style = PaintingStyle.fill;

    final random = Random(123);
    for (int i = 0; i < 60; i++) {
      final x = (i * 73.0) % size.width;
      final y = (i * 47.0) % (size.height * 0.6);

      // Hiệu ứng lấp lánh
      final twinkle = (sin(animationValue * 2 * pi + i) + 1) / 2;
      final starSize = 1.2 + (random.nextDouble() * 0.8);

      starPaint.color = Colors.white.withOpacity(0.4 + twinkle * 0.5);

      // Vẽ sao với hào quang nhẹ
      starPaint.maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.5);
      canvas.drawCircle(Offset(x, y), starSize, starPaint);
    }
  }

  // ============ MỚI: Vignette (viền tối) cho độ sâu ============
  void _drawVignette(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);

    final vignetteGradient = RadialGradient(
      center: Alignment.center,
      radius: 1.2,
      colors: [
        Colors.transparent,
        Colors.black.withOpacity(0.15),
        Colors.black.withOpacity(0.3),
      ],
      stops: [0.0, 0.7, 1.0],
    );

    final vignettePaint = Paint()
      ..shader = vignetteGradient.createShader(rect)
      ..blendMode = BlendMode.multiply;

    canvas.drawRect(rect, vignettePaint);
  }

  bool _shouldShowRain() {
    List<int> rainCodes = [51, 53, 55, 61, 63, 65, 80, 81, 82, 95, 96, 99];
    return rainCodes.contains(weatherCode);
  }

  @override
  bool shouldRepaint(RealisticSkyPainter oldDelegate) {
    return oldDelegate.weatherCode != weatherCode ||
        oldDelegate.animationValue != animationValue;
  }
}
