// File: lib/screens/parent_screen.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'login_screen.dart'; // Import để quay lại màn hình đăng nhập
import 'manage_apps_screen.dart'; // Import màn hình quản lý App

class ParentScreen extends StatefulWidget {
  const ParentScreen({super.key});

  @override
  State<ParentScreen> createState() => _ParentScreenState();
}

class _ParentScreenState extends State<ParentScreen> {
  // Biến lưu giá trị thanh trượt (Mặc định 30 phút)
  double _sliderValue = 30; 

  // Hàm xử lý Đăng xuất
  void _handleLogout() async {
    await FirebaseAuth.instance.signOut();
    if (!mounted) return;
    
    // Quay về màn hình đăng nhập và xóa hết lịch sử trang cũ
    Navigator.pushAndRemoveUntil(
      context, 
      MaterialPageRoute(builder: (context) => const LoginScreen()),
      (route) => false
    );
  }

  // Hàm gửi lệnh khóa
  void _sendLockCommand() {
    int minutes = _sliderValue.toInt();
    if (minutes == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Vui lòng chọn thời gian lớn hơn 0 phút"))
      );
      return; 
    }

    // Tính thời gian mở khóa = Hiện tại + Số phút
    DateTime unlockTime = DateTime.now().add(Duration(minutes: minutes));
    
    FirebaseFirestore.instance.collection('commands').doc('device_1').set({
      'isLocked': true,
      'unlockTime': unlockTime.toIso8601String(), // Lưu dạng chuỗi ISO
      'timestamp': FieldValue.serverTimestamp(),
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Đã gửi lệnh khóa máy trong $minutes phút!"),
        backgroundColor: Colors.blue,
      )
    );
  }

  // Hàm mở khóa khẩn cấp
  void _sendUnlockCommand() {
    FirebaseFirestore.instance.collection('commands').doc('device_1').update({
      'isLocked': false,
      'unlockTime': null, // Xóa thời gian khóa
    });
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Đã mở khóa thiết bị ngay lập tức!"),
        backgroundColor: Colors.green,
      )
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text("Bảng Điều Khiển", style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 1,
        centerTitle: true,
        actions: [
          // Nút Đăng xuất
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.red),
            onPressed: _handleLogout,
            tooltip: "Đăng xuất",
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. THẺ TRẠNG THÁI (STATUS CARD)
            StreamBuilder<DocumentSnapshot>(
              stream: FirebaseFirestore.instance.collection('commands').doc('device_1').snapshots(),
              builder: (context, snapshot) {
                var data = snapshot.data?.data() as Map<String, dynamic>?;
                bool isLocked = data?['isLocked'] ?? false;
                
                return Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: isLocked ? [Colors.redAccent, Colors.red.shade900] : [Colors.green, Colors.teal],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: isLocked ? Colors.red.withOpacity(0.3) : Colors.green.withOpacity(0.3), 
                        blurRadius: 10, 
                        offset: const Offset(0, 5)
                      )
                    ],
                  ),
                  child: Row(
                    children: [
                      Icon(isLocked ? Icons.lock : Icons.lock_open, color: Colors.white, size: 50),
                      const SizedBox(width: 20),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text("Trạng thái thiết bị con", style: TextStyle(color: Colors.white70, fontSize: 14)),
                          Text(
                            isLocked ? "ĐANG KHÓA" : "ĐANG MỞ",
                            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
                          ),
                        ],
                      )
                    ],
                  ),
                );
              },
            ),
            
            const SizedBox(height: 25),

            // 2. NÚT QUẢN LÝ APP (WHITELIST)
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.apps_rounded, size: 28),
                label: const Text("CHỌN ỨNG DỤNG ĐƯỢC PHÉP", style: TextStyle(fontSize: 16)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.indigo,
                  foregroundColor: Colors.white,
                  elevation: 2,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => ManageAppsScreen()),
                  );
                },
              ),
            ),

            const SizedBox(height: 30),

            // 3. KHU VỰC CÀI ĐẶT THỜI GIAN
            const Text("Cài đặt thời gian khóa", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87)),
            const SizedBox(height: 15),

            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white, 
                borderRadius: BorderRadius.circular(20),
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 5, offset: const Offset(0, 2))],
              ),
              child: Column(
                children: [
                  // Hiển thị số phút to rõ
                  Text(
                    "${_sliderValue.toInt()} Phút",
                    style: const TextStyle(fontSize: 42, fontWeight: FontWeight.bold, color: Colors.blue),
                  ),
                  const Text("Kéo thanh trượt để điều chỉnh", style: TextStyle(color: Colors.grey)),
                  
                  const SizedBox(height: 20),

                  // --- SLIDER (THANH TRƯỢT) ---
                  SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      trackHeight: 10,
                      thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 15),
                      overlayShape: const RoundSliderOverlayShape(overlayRadius: 30),
                    ),
                    child: Slider(
                      value: _sliderValue,
                      min: 0,
                      max: 120, // Tối đa 120 phút (2 tiếng)
                      divisions: 24, // Mỗi nấc là 5 phút
                      activeColor: Colors.blue,
                      inactiveColor: Colors.blue.shade100,
                      label: "${_sliderValue.toInt()} phút",
                      onChanged: (value) {
                        setState(() {
                          _sliderValue = value;
                        });
                      },
                    ),
                  ),
                  
                  const SizedBox(height: 20),

                  // Nút GỬI LỆNH KHÓA
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 3,
                      ),
                      onPressed: _sendLockCommand, // Gọi hàm khóa
                      child: const Text("KHÓA MÁY NGAY", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            // 4. NÚT MỞ KHÓA KHẨN CẤP
            SizedBox(
              width: double.infinity,
              height: 50,
              child: OutlinedButton.icon(
                icon: const Icon(Icons.lock_open_rounded),
                label: const Text("MỞ KHÓA KHẨN CẤP", style: TextStyle(fontSize: 16)),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.green,
                  side: const BorderSide(color: Colors.green, width: 2),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: _sendUnlockCommand,
              ),
            ),
            
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}