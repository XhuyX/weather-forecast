import 'package:flutter/material.dart';
import 'dart:math';

/// Widget hiển thị icon động (Animated Icon) ở giữa màn hình
class WeatherAnimation extends StatelessWidget {
  final int weatherCode;
  final double size;

  const WeatherAnimation({
    super.key,
    required this.weatherCode,
    this.size = 150,
  });

  @override
  Widget build(BuildContext context) {
    // 0-3: Nắng / Ít mây
    if (weatherCode <= 1) {
      return SunAnimation(size: size);
    }
    // 2-3: Nhiều mây
    else if (weatherCode <= 3) {
      return CloudSunAnimation(size: size);
    }
    // 45-48: Sương mù
    else if (weatherCode >= 45 && weatherCode <= 48) {
      return FogAnimation(size: size);
    }
    // 51-67: Mưa / Mưa phùn
    else if (weatherCode >= 51 && weatherCode <= 67) {
      return RainAnimation(size: size, isHeavy: false);
    }
    // 80-82: Mưa rào
    else if (weatherCode >= 80 && weatherCode <= 82) {
      return RainAnimation(size: size, isHeavy: true);
    }
    // 71-77, 85-86: Tuyết
    else if (weatherCode >= 71 && weatherCode <= 86) {
      return SnowAnimation(size: size);
    }
    // 95-99: Dông bão
    else if (weatherCode >= 95 && weatherCode <= 99) {
      return ThunderAnimation(size: size);
    }

    // Mặc định: Mây trôi
    return CloudAnimation(size: size);
  }
}

// ==========================================
// CÁC WIDGET ANIMATION CON (PURE FLUTTER)
// ==========================================

/// 1. Mặt trời xoay nhẹ + Tỏa sáng (Pulse)
class SunAnimation extends StatefulWidget {
  final double size;
  const SunAnimation({super.key, required this.size});

  @override
  State<SunAnimation> createState() => _SunAnimationState();
}

class _SunAnimationState extends State<SunAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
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
      alignment: Alignment.center,
      children: [
        // Tia nắng xoay
        RotationTransition(
          turns: _controller,
          child: Icon(
            Icons.wb_sunny_outlined,
            size: widget.size,
            color: Colors.orangeAccent,
          ),
        ),
        // Mặt trời ở giữa (đứng yên hoặc pulse nhẹ)
        Icon(Icons.circle, size: widget.size * 0.6, color: Colors.orange),
      ],
    );
  }
}

/// 2. Mây trôi bồng bềnh (Bobbing effect)
class CloudAnimation extends StatefulWidget {
  final double size;
  final Color color;
  const CloudAnimation({
    super.key,
    required this.size,
    this.color = Colors.white,
  });

  @override
  State<CloudAnimation> createState() => _CloudAnimationState();
}

class _CloudAnimationState extends State<CloudAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _offsetAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true); // Lên rồi xuống

    _offsetAnimation = Tween<Offset>(
      begin: const Offset(0, 0.05),
      end: const Offset(0, -0.05),
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SlideTransition(
      position: _offsetAnimation,
      child: Icon(
        Icons.cloud,
        size: widget.size,
        color: widget.color,
        shadows: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
    );
  }
}

/// 3. Mây + Mặt trời (Sun hides behind cloud)
class CloudSunAnimation extends StatelessWidget {
  final double size;
  const CloudSunAnimation({super.key, required this.size});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          // Mặt trời phía sau
          Positioned(
            right: size * 0.1,
            top: size * 0.1,
            child: SunAnimation(size: size * 0.6),
          ),
          // Mây phía trước
          Positioned(
            left: 0,
            bottom: 0,
            child: CloudAnimation(size: size * 0.8),
          ),
        ],
      ),
    );
  }
}

/// 4. Mưa (Mây + Hạt mưa rơi)
class RainAnimation extends StatefulWidget {
  final double size;
  final bool isHeavy;
  const RainAnimation({super.key, required this.size, required this.isHeavy});

  @override
  State<RainAnimation> createState() => _RainAnimationState();
}

class _RainAnimationState extends State<RainAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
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
      alignment: Alignment.center,
      children: [
        // Hạt mưa rơi
        AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return CustomPaint(
              size: Size(widget.size, widget.size),
              painter: RainDropPainter(
                animationValue: _controller.value,
                isHeavy: widget.isHeavy,
                color: Colors.blueAccent,
              ),
            );
          },
        ),
        // Mây xám
        CloudAnimation(size: widget.size, color: Colors.grey.shade300),
      ],
    );
  }
}

/// 5. Sấm sét (Rung lắc + Chớp)
class ThunderAnimation extends StatefulWidget {
  final double size;
  const ThunderAnimation({super.key, required this.size});

  @override
  State<ThunderAnimation> createState() => _ThunderAnimationState();
}

class _ThunderAnimationState extends State<ThunderAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    // Chớp nhanh và ngẫu nhiên
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        // Logic rung lắc (Shake)
        final shake = sin(_controller.value * 20 * pi) * 3;
        // Logic chớp (Flash) - chỉ chớp 1 khoảng ngắn
        final isFlashing = _controller.value > 0.8 && _controller.value < 0.9;

        return Transform.translate(
          offset: Offset(shake, 0),
          child: Stack(
            alignment: Alignment.center,
            children: [
              CloudAnimation(
                size: widget.size,
                color: isFlashing
                    ? Colors.yellow.shade100
                    : Colors.grey.shade600,
              ),
              if (isFlashing)
                Icon(
                  Icons.bolt,
                  size: widget.size * 0.8,
                  color: Colors.yellowAccent,
                ),
            ],
          ),
        );
      },
    );
  }
}

/// 6. Tuyết rơi
class SnowAnimation extends StatelessWidget {
  final double size;
  const SnowAnimation({super.key, required this.size});

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Icon(
          Icons.ac_unit,
          size: size * 0.4,
          color: Colors.lightBlueAccent.withOpacity(0.5),
        ),
        CloudAnimation(size: size, color: Colors.white),
      ],
    );
  }
}

/// 7. Sương mù (Mờ ảo)
class FogAnimation extends StatelessWidget {
  final double size;
  const FogAnimation({super.key, required this.size});

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Icon(Icons.waves, size: size, color: Colors.grey.withOpacity(0.5)),
        CloudAnimation(size: size * 0.8, color: Colors.grey.withOpacity(0.8)),
      ],
    );
  }
}

// ==========================================
// PAINTERS (Vẽ tay các hạt mưa)
// ==========================================

class RainDropPainter extends CustomPainter {
  final double animationValue;
  final bool isHeavy;
  final Color color;

  RainDropPainter({
    required this.animationValue,
    required this.isHeavy,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeCap = StrokeCap.round
      ..strokeWidth = isHeavy ? 3 : 2;

    final drops = isHeavy ? 10 : 5; // Số lượng giọt

    // Vẽ các giọt mưa rơi xuống
    for (int i = 0; i < drops; i++) {
      // Tạo độ lệch pha để mưa không rơi đều tăm tắp
      final shift = i * 0.2;
      final currentProgress = (animationValue + shift) % 1.0;

      // Tọa độ X phân bố đều dưới đám mây
      final dx = size.width * 0.2 + (size.width * 0.6 * (i / drops));
      // Tọa độ Y rơi từ giữa mây xuống dưới
      final dy = size.height * 0.4 + (currentProgress * size.height * 0.5);

      // Nếu chưa rơi hết quãng đường thì vẽ
      if (currentProgress < 1.0) {
        canvas.drawLine(
          Offset(dx, dy),
          Offset(dx, dy + (isHeavy ? 15 : 10)),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
