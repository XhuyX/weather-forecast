import 'package:flutter/material.dart';
import 'dart:math';

/// Widget tạo hiệu ứng background động (mây bay, mưa rơi) - Version cải tiến
class BackgroundEffects extends StatefulWidget {
  final int weatherCode;
  final bool isDay;
  final Widget child;

  const BackgroundEffects({
    super.key,
    required this.weatherCode,
    required this.isDay,
    required this.child,
  });

  @override
  State<BackgroundEffects> createState() => _BackgroundEffectsState();
}

class _BackgroundEffectsState extends State<BackgroundEffects>
    with TickerProviderStateMixin {
  late AnimationController _cloudController;
  late AnimationController _rainController;
  late AnimationController _windController;
  late List<Cloud> _clouds;
  late List<RainDrop> _rainDrops;

  @override
  void initState() {
    super.initState();

    // Animation controller cho mây (chậm, êm ái)
    _cloudController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 30),
    )..repeat();

    // Animation controller cho mưa (nhanh hơn)
    _rainController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();

    // Animation controller cho gió (dao động)
    _windController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);

    // Tạo mây đa tầng (3 layers khác nhau)
    _clouds = [
      ...List.generate(2, (i) => Cloud.random(layer: 0)), // Xa nhất
      ...List.generate(3, (i) => Cloud.random(layer: 1)), // Giữa
      ...List.generate(2, (i) => Cloud.random(layer: 2)), // Gần nhất
    ];

    // Tạo hạt mưa nếu có mưa (tối ưu: 40 hạt thay vì 50)
    if (_shouldShowRain()) {
      _rainDrops = List.generate(40, (index) => RainDrop.random());
    } else {
      _rainDrops = [];
    }
  }

  bool _shouldShowRain() {
    List<int> rainCodes = [51, 53, 55, 61, 63, 65, 80, 81, 82, 95, 96, 99];
    return rainCodes.contains(widget.weatherCode);
  }

  double _getRainIntensity() {
    // Mưa nhẹ
    if ([51, 53, 61, 80].contains(widget.weatherCode)) return 0.3;
    // Mưa vừa
    if ([55, 63, 81].contains(widget.weatherCode)) return 0.5;
    // Mưa to / giông
    if ([65, 82, 95, 96, 99].contains(widget.weatherCode)) return 0.8;
    return 0.3;
  }

  @override
  void dispose() {
    _cloudController.dispose();
    _rainController.dispose();
    _windController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Background effects layer
        AnimatedBuilder(
          animation: Listenable.merge([
            _cloudController,
            _rainController,
            _windController,
          ]),
          builder: (context, child) {
            return CustomPaint(
              painter: BackgroundEffectsPainter(
                clouds: _clouds,
                rainDrops: _rainDrops,
                cloudProgress: _cloudController.value,
                rainProgress: _rainController.value,
                windProgress: _windController.value,
                showRain: _shouldShowRain(),
                rainIntensity: _getRainIntensity(),
                isDay: widget.isDay,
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

/// Custom painter cho background effects - Version cải tiến
class BackgroundEffectsPainter extends CustomPainter {
  final List<Cloud> clouds;
  final List<RainDrop> rainDrops;
  final double cloudProgress;
  final double rainProgress;
  final double windProgress;
  final bool showRain;
  final double rainIntensity;
  final bool isDay;

  // Cache paint objects để tối ưu performance
  late final Paint _cloudPaint;
  late final Paint _rainPaint;

  BackgroundEffectsPainter({
    required this.clouds,
    required this.rainDrops,
    required this.cloudProgress,
    required this.rainProgress,
    required this.windProgress,
    required this.showRain,
    required this.rainIntensity,
    required this.isDay,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Vẽ mây
    _drawClouds(canvas, size);

    // Vẽ mưa nếu có
    if (showRain) {
      _drawRain(canvas, size);
    }
  }

  void _drawClouds(Canvas canvas, Size size) {
    for (var cloud in clouds) {
      // Tính toán opacity dựa trên layer (xa mờ, gần rõ)
      double baseOpacity = isDay ? 0.15 : 0.08;
      double layerOpacity = baseOpacity * (0.5 + cloud.layer * 0.25);

      final paint = Paint()
        ..color = Colors.white.withOpacity(layerOpacity)
        ..style = PaintingStyle.fill;

      // Parallax effect: layer xa di chuyển chậm hơn
      final speedMultiplier = 0.5 + cloud.layer * 0.5;
      final x =
          (cloud.startX + cloudProgress * cloud.speed * speedMultiplier) %
              (size.width + 200) -
          100;
      final y = cloud.y;

      // Vẽ mây bằng nhiều hình tròn với kích thước ngẫu nhiên
      final circles = [
        (offset: Offset(0, 0), radius: cloud.size * 0.6),
        (offset: Offset(cloud.size * 0.5, 0), radius: cloud.size * 0.7),
        (offset: Offset(cloud.size, 0), radius: cloud.size * 0.6),
        (
          offset: Offset(cloud.size * 0.3, -cloud.size * 0.3),
          radius: cloud.size * 0.5,
        ),
        (
          offset: Offset(cloud.size * 0.7, -cloud.size * 0.3),
          radius: cloud.size * 0.5,
        ),
        (
          offset: Offset(cloud.size * 0.5, -cloud.size * 0.15),
          radius: cloud.size * 0.55,
        ),
      ];

      for (var circle in circles) {
        canvas.drawCircle(
          Offset(x + circle.offset.dx, y + circle.offset.dy),
          circle.radius * cloud.sizeVariation,
          paint,
        );
      }
    }
  }

  void _drawRain(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    // Hiệu ứng gió (dao động từ -1 đến 1)
    final windEffect = (windProgress * 2 - 1) * 3;

    for (var drop in rainDrops) {
      final y =
          (drop.startY + rainProgress * drop.speed * rainIntensity) %
          (size.height + 50);

      // Thêm windOffset để mưa không rơi thẳng đứng
      final x = (drop.x + drop.windOffset + windEffect).clamp(0.0, size.width);

      if (y >= 0 && y < size.height) {
        // Opacity dựa trên tốc độ (xa mờ, gần rõ) và intensity
        final depthOpacity = (drop.speed / 500).clamp(0.15, 0.4);
        final finalOpacity = depthOpacity * (0.7 + rainIntensity * 0.3);

        final paint = Paint()
          ..color = Colors.white.withOpacity(finalOpacity)
          ..strokeWidth = (drop.speed > 350 ? 2.5 : 1.8) * rainIntensity
          ..strokeCap = StrokeCap.round
          ..style = PaintingStyle.stroke;

        // Nghiêng nhiều hơn với mưa nhanh và gió mạnh
        final slantX = (drop.speed > 350 ? -5.0 : -3.0) + windEffect * 1.5;
        final length = 8 + rainIntensity * 4;

        canvas.drawLine(Offset(x, y), Offset(x + slantX, y + length), paint);

        // Thêm hiệu ứng splash nhẹ cho mưa to
        if (rainIntensity > 0.6 && drop.speed > 350 && y > size.height - 20) {
          final splashPaint = Paint()
            ..color = Colors.white.withOpacity(finalOpacity * 0.3)
            ..strokeWidth = 1.0
            ..style = PaintingStyle.stroke;

          canvas.drawCircle(Offset(x, size.height - 5), 2.0, splashPaint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(BackgroundEffectsPainter oldDelegate) {
    return oldDelegate.cloudProgress != cloudProgress ||
        oldDelegate.rainProgress != rainProgress ||
        oldDelegate.windProgress != windProgress ||
        oldDelegate.showRain != showRain ||
        oldDelegate.rainIntensity != rainIntensity ||
        oldDelegate.isDay != isDay;
  }
}

/// Class đại diện cho một đám mây - Version cải tiến
class Cloud {
  final double startX;
  final double y;
  final double size;
  final double speed;
  final int layer; // 0: xa, 1: giữa, 2: gần
  final double sizeVariation; // Random variation cho từng mây

  Cloud({
    required this.startX,
    required this.y,
    required this.size,
    required this.speed,
    required this.layer,
    required this.sizeVariation,
  });

  factory Cloud.random({required int layer}) {
    final random = Random();
    // Layer càng gần thì mây càng to và di chuyển nhanh
    final baseSize = 30.0 + layer * 15.0;
    final baseSpeed = 15.0 + layer * 10.0;

    return Cloud(
      startX: random.nextDouble() * 400 - 200,
      y: random.nextDouble() * 250 + 50 + layer * 50.0,
      size: baseSize + random.nextDouble() * 20,
      speed: baseSpeed + random.nextDouble() * 15,
      layer: layer,
      sizeVariation: 0.85 + random.nextDouble() * 0.3, // 0.85 - 1.15
    );
  }
}

/// Class đại diện cho một hạt mưa - Version cải tiến
class RainDrop {
  final double x;
  final double startY;
  final double speed;
  final double windOffset; // Độ lệch do gió

  RainDrop({
    required this.x,
    required this.startY,
    required this.speed,
    required this.windOffset,
  });

  factory RainDrop.random() {
    final random = Random();
    return RainDrop(
      x: random.nextDouble() * 500,
      startY: random.nextDouble() * 1000 - 1000,
      speed: random.nextDouble() * 350 + 200, // 200-550
      windOffset: random.nextDouble() * 30 - 15, // -15 đến 15
    );
  }
}
