import 'package:flutter/material.dart';
import '../services/theme_service.dart';

/// Widget nút kiểm tra thời tiết
class CheckWeatherButton extends StatelessWidget {
  final VoidCallback onPressed;
  final TimeBasedTheme theme;

  const CheckWeatherButton({
    super.key,
    required this.onPressed,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: const Icon(Icons.notifications_active),
        label: const Text(
          "Kiểm tra & Nhắc nhở ngay",
          style: TextStyle(fontSize: 16),
        ),
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(
            horizontal: 30,
            vertical: 16,
          ),
          backgroundColor: theme.accentColor,
          foregroundColor: theme.cardColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }
}

