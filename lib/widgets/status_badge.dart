import 'package:flutter/material.dart';
import '../services/theme_service.dart';

/// Widget hiển thị badge trạng thái (offline/cache info)
class StatusBadge extends StatelessWidget {
  final bool isOffline;
  final String? cacheInfo;
  final TimeBasedTheme theme;

  const StatusBadge({
    super.key,
    required this.isOffline,
    this.cacheInfo,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    if (!isOffline && cacheInfo == null) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: isOffline
            ? theme.secondaryColor.withOpacity(0.2)
            : theme.accentColor.withOpacity(0.2),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isOffline ? theme.secondaryColor : theme.accentColor,
          width: 1.5,
        ),
      ),
      child: Row(
        children: [
          Icon(
            isOffline ? Icons.wifi_off : Icons.cloud_done,
            size: 16,
            color: theme.textColor,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              isOffline
                  ? 'Chế độ offline - Dữ liệu từ cache'
                  : 'Dữ liệu cập nhật: ${cacheInfo ?? "Vừa cập nhật"}',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: theme.textColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

