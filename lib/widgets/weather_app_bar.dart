import 'package:flutter/material.dart';

/// AppBar widget cho Weather Screen
class WeatherAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String locationName;
  final VoidCallback onSearchPressed;
  final VoidCallback onSettingsPressed;

  const WeatherAppBar({
    super.key,
    required this.locationName,
    required this.onSearchPressed,
    required this.onSettingsPressed,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(Icons.wb_cloudy, size: 20, color: Colors.white),
              const SizedBox(width: 8),
              const Text(
                'Trợ lý thời tiết',
                style: TextStyle(fontSize: 16),
              ),
            ],
          ),
          Text(
            locationName,
            style: TextStyle(
              fontSize: 12,
              color: Colors.white.withOpacity(0.8),
              fontWeight: FontWeight.normal,
            ),
          ),
        ],
      ),
      backgroundColor: Colors.transparent,
      elevation: 0,
      actions: [
        IconButton(
          icon: const Icon(Icons.search),
          onPressed: onSearchPressed,
          tooltip: 'Tìm kiếm địa điểm',
        ),
        IconButton(
          icon: const Icon(Icons.settings),
          onPressed: onSettingsPressed,
          tooltip: 'Developer Settings',
        ),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

