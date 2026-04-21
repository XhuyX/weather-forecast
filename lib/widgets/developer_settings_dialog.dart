import 'package:flutter/material.dart';

/// Developer Settings Dialog Widget
class DeveloperSettingsDialog extends StatelessWidget {
  final bool isSimulationMode;
  final bool backgroundServiceEnabled;
  final ValueChanged<bool> onSimulationModeChanged;
  final ValueChanged<bool> onBackgroundServiceChanged;
  final VoidCallback onFloodAlertPressed;

  const DeveloperSettingsDialog({
    super.key,
    required this.isSimulationMode,
    required this.backgroundServiceEnabled,
    required this.onSimulationModeChanged,
    required this.onBackgroundServiceChanged,
    required this.onFloodAlertPressed,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Row(
        children: [
          Icon(Icons.settings, color: Colors.blue.shade700),
          const SizedBox(width: 8),
          const Text('Developer Settings'),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SwitchListTile(
              title: const Text('Simulation Mode'),
              subtitle: const Text('Chế độ mô phỏng cảnh báo lũ'),
              value: isSimulationMode,
              onChanged: (value) {
                Navigator.pop(context);
                onSimulationModeChanged(value);
              },
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              title: const Text('Background Service'),
              subtitle: const Text('Kiểm tra thời tiết mỗi 4 giờ'),
              value: backgroundServiceEnabled,
              onChanged: (value) {
                Navigator.pop(context);
                onBackgroundServiceChanged(value);
              },
            ),
            const SizedBox(height: 8),
            ListTile(
              leading: const Icon(Icons.warning, color: Colors.red),
              title: const Text('Kích hoạt cảnh báo lũ'),
              subtitle: const Text('Mô phỏng cảnh báo lũ cấp 2'),
              onTap: () {
                Navigator.pop(context);
                onFloodAlertPressed();
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Đóng'),
        ),
      ],
    );
  }

  /// Show dialog helper
  static void show(
    BuildContext context, {
    required bool isSimulationMode,
    required bool backgroundServiceEnabled,
    required ValueChanged<bool> onSimulationModeChanged,
    required ValueChanged<bool> onBackgroundServiceChanged,
    required VoidCallback onFloodAlertPressed,
  }) {
    showDialog(
      context: context,
      builder: (context) => DeveloperSettingsDialog(
        isSimulationMode: isSimulationMode,
        backgroundServiceEnabled: backgroundServiceEnabled,
        onSimulationModeChanged: onSimulationModeChanged,
        onBackgroundServiceChanged: onBackgroundServiceChanged,
        onFloodAlertPressed: onFloodAlertPressed,
      ),
    );
  }
}
