import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

// --- SIMULATION MODE CHO CẢNH BÁO LŨ LỤT ---
class FloodSimulation {
  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  // Kích hoạt chế độ mô phỏng cảnh báo lũ cấp 2
  Future<void> simulateFloodAlert() async {
    const AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
          'flood_channel',
          'Flood Alerts',
          channelDescription: 'Cảnh báo lũ lụt',
          importance: Importance.max,
          priority: Priority.high,
          color: Color(0xFFFF0000), // Màu đỏ
          enableVibration: true,
          playSound: true,
        );
    const NotificationDetails platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
    );

    await flutterLocalNotificationsPlugin.show(
      99999, // ID đặc biệt cho cảnh báo lũ
      'CẢNH BÁO LŨ CẤP 2',
      'Mực nước sông Hương vượt báo động 2. Đập Đá ngập sâu. Vui lòng di chuyển đến nơi an toàn!',
      platformChannelSpecifics,
    );
  }

  // Widget hiển thị màn hình cảnh báo lũ (Simulation Mode)
  Widget buildFloodAlertScreen() {
    return Scaffold(
      backgroundColor: Colors.red.shade900,
      body: SafeArea(
        child: Column(
          children: [
            // Header cảnh báo
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              color: Colors.red.shade700,
              child: Column(
                children: [
                  const Icon(Icons.warning, color: Colors.white, size: 80),
                  const SizedBox(height: 10),
                  const Text(
                    'CẢNH BÁO LŨ CẤP 2',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Mực nước sông Hương vượt báo động 2',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),

            // Nội dung cảnh báo
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Thông tin chi tiết
                    _buildInfoCard(
                      icon: Icons.location_on,
                      title: 'Khu vực bị ảnh hưởng',
                      content: 'Đập Đá ngập sâu\nCác khu vực ven sông Hương',
                    ),
                    const SizedBox(height: 15),
                    _buildInfoCard(
                      icon: Icons.water_drop,
                      title: 'Mực nước',
                      content: 'Vượt mức báo động 2\nNguy hiểm cao',
                    ),
                    const SizedBox(height: 15),
                    _buildInfoCard(
                      icon: Icons.info,
                      title: 'Hướng dẫn an toàn',
                      content:
                          '• Di chuyển đến nơi cao ráo\n'
                          '• Tắt các thiết bị điện\n'
                          '• Chuẩn bị đồ dùng cần thiết\n'
                          '• Theo dõi thông tin từ cơ quan chức năng',
                    ),
                    const SizedBox(height: 20),

                    // Ảnh mô phỏng (placeholder)
                    Container(
                      width: double.infinity,
                      height: 200,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade800,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.image,
                            size: 60,
                            color: Colors.grey.shade400,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            '[Ảnh: Cầu Đập Đá đang ngập]',
                            style: TextStyle(
                              color: Colors.grey.shade400,
                              fontSize: 14,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Nút đóng (chỉ trong simulation mode)
            Builder(
              builder: (context) => Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.red.shade900,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text(
                    'Đã hiểu - Đóng cảnh báo',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    required String content,
  }) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.white, size: 30),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  content,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.9),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
