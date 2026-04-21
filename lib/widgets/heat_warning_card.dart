import 'package:flutter/material.dart';
import '../services/theme_service.dart';

/// Widget hiển thị cảnh báo Heat Index
class HeatWarningCard extends StatelessWidget {
  final String? heatWarning;
  final TimeBasedTheme theme;

  const HeatWarningCard({
    super.key,
    this.heatWarning,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    if (heatWarning == null || heatWarning!.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.accentColor.withOpacity(0.15),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: theme.accentColor,
          width: 2,
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.warning,
            color: theme.accentColor,
            size: 20,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              heatWarning!,
              style: TextStyle(
                fontSize: 12,
                color: theme.textColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

