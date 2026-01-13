// File: lib/screens/dashboard_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:device_apps/device_apps.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {

  @override
  void initState() {
    super.initState();
    // Vẫn giữ tính năng đồng bộ danh sách lên cho Phụ huynh xem
    if (!kIsWeb) {
      _syncAppsToFirebase();
    }
  }

  // Hàm quét App trong máy và gửi lên Firebase (để Phụ huynh biết máy có gì)
  Future<void> _syncAppsToFirebase() async {
    List<Application> apps = await DeviceApps.getInstalledApplications(
      includeSystemApps: true, 
      onlyAppsWithLaunchIntent: true,
    );

    final batch = FirebaseFirestore.instance.batch();
    final collection = FirebaseFirestore.instance
        .collection('devices')
        .doc('device_1')
        .collection('installed_apps');

    for (var app in apps) {
      batch.set(collection.doc(app.packageName), {
        'appName': app.appName,
        'packageName': app.packageName,
      }, SetOptions(merge: true)); 
    }
    
    await batch.commit();
    print("Đã đồng bộ xong danh sách App lên Firebase!");
  }

  void _openApp(String packageName) {
    DeviceApps.openApp(packageName);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Góc Học Tập"),
        automaticallyImplyLeading: false, // Không hiện nút back
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh), 
            onPressed: () {
              setState(() {}); // Load lại màn hình
              _syncAppsToFirebase();
            },
          )
        ],
      ),
      body: Column(
        children: [
           Container(
            padding: const EdgeInsets.all(15),
            color: Colors.blue.shade50,
            width: double.infinity,
            child: const Text(
              "Danh sách toàn bộ ứng dụng trên máy.",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            // Logic: Nếu là Web thì hiện giả, Android thì hiện hết
            child: kIsWeb ? _buildWebFakeApps() : _buildAllAndroidApps(),
          ),
        ],
      ),
    );
  }

  // --- HÀM HIỂN THỊ TẤT CẢ APP (KHÔNG CẦN LỌC) ---
  Widget _buildAllAndroidApps() {
    return FutureBuilder<List<Application>>(
      // Lấy trực tiếp toàn bộ App trong máy
      future: DeviceApps.getInstalledApplications(
        includeSystemApps: true, // Ẩn app hệ thống cho đỡ rối
        includeAppIcons: true,    // Lấy icon
        onlyAppsWithLaunchIntent: true, // Chỉ lấy app mở được
      ),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Text("Không tìm thấy ứng dụng nào."));
        }

        List<Application> apps = snapshot.data!;

        return GridView.builder(
          padding: const EdgeInsets.all(20),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4, // 4 cột
            childAspectRatio: 0.75, // Tỷ lệ khung hình
            crossAxisSpacing: 15, 
            mainAxisSpacing: 20,
          ),
          itemCount: apps.length,
          itemBuilder: (context, index) {
            // Ép kiểu để lấy icon
            ApplicationWithIcon app = apps[index] as ApplicationWithIcon;
            
            return GestureDetector(
              onTap: () => _openApp(app.packageName),
              child: Column(
                children: [
                  // Icon App
                  Container(
                    decoration: BoxDecoration(
                      boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 5, offset: Offset(0, 2))]
                    ),
                    child: Image.memory(app.icon, width: 55, height: 55)
                  ),
                  const SizedBox(height: 8),
                  // Tên App
                  Text(
                    app.appName,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // (Phần Fake cho Web giữ nguyên)
  Widget _buildWebFakeApps() {
    return const Center(child: Text("Đang chạy trên Web (Giả lập)"));
  }
}