import 'package:flutter/material.dart';
import 'package:flutter_overlay_window/flutter_overlay_window.dart'; // 1. Thêm thư viện này
// 2. Để đảm bảo file kia được liên kết

void main() {
  runApp(const StudyLockApp());
}

class StudyLockApp extends StatelessWidget {
  const StudyLockApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Study Lock',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Study Lock"),
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.lock_clock, size: 80, color: Colors.blue),
            const SizedBox(height: 20),
            const Text(
              "Sẵn sàng tập trung?",
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            
            // 👇 NÚT BẤM QUAN TRỌNG NHẤT 👇
            ElevatedButton(
              onPressed: () async {
                // Bước 1: Kiểm tra xem đã có quyền "Vẽ đè" chưa?
                final bool status = await FlutterOverlayWindow.isPermissionGranted();

                if (!status) {
                  // Nếu chưa, mở cài đặt để người dùng cấp quyền
                  print("Chưa có quyền, đang xin...");
                  await FlutterOverlayWindow.requestPermission();
                  return;
                }

                // Bước 2: Nếu có quyền rồi -> Hiện màn hình khóa (Overlay)
                print("Đã có quyền, bắt đầu khóa!");
                await FlutterOverlayWindow.showOverlay(
                  enableDrag: false, // Không cho người dùng di chuyển khung
                  flag: OverlayFlag.defaultFlag, // Chế độ mặc định
                );
              },
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
              ),
              child: const Text("BẮT ĐẦU KHÓA MÁY"),
            ),
          ],
        ),
      ),
    );
  }
}