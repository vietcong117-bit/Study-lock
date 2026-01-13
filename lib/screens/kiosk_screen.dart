// File: lib/screens/kiosk_screen.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dashboard_screen.dart';

class KioskScreen extends StatefulWidget {
  const KioskScreen({super.key});

  @override
  State<KioskScreen> createState() => _KioskScreenState();
}

class _KioskScreenState extends State<KioskScreen> {
  Timer? _timer;
  String _timeLeftString = "-- : --";

  // Hàm bắt đầu đếm ngược
  void _startCountdown(String isoTime) {
    DateTime endTime = DateTime.parse(isoTime);
    
    _timer?.cancel(); // Hủy timer cũ nếu có
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      DateTime now = DateTime.now();
      Duration difference = endTime.difference(now);

      if (difference.isNegative) {
        // Hết giờ -> Tự động mở khóa trên UI (Cần update lại Firestore nếu muốn đồng bộ hoàn hảo)
        timer.cancel();
        setState(() { _timeLeftString = "00 : 00"; });
      } else {
        // Cập nhật số phút : giây còn lại
        String minutes = difference.inMinutes.toString().padLeft(2, '0');
        String seconds = (difference.inSeconds % 60).toString().padLeft(2, '0');
        setState(() {
          _timeLeftString = "$minutes : $seconds";
        });
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance.collection('commands').doc('device_1').snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Scaffold(body: Center(child: CircularProgressIndicator()));

        var data = snapshot.data!.data() as Map<String, dynamic>?;
        bool isLocked = data?['isLocked'] ?? false;
        String? unlockTime = data?['unlockTime'];

        // Nếu đang khóa và có thời gian -> Bắt đầu đếm ngược
        if (isLocked && unlockTime != null) {
          // Chỉ gọi hàm đếm ngược nếu timer chưa chạy hoặc thời gian thay đổi (Logic đơn giản hóa)
          if (_timer == null || !_timer!.isActive) {
             _startCountdown(unlockTime);
          }
        }

        // --- GIAO DIỆN ---
        if (isLocked) {
          return Scaffold(
            backgroundColor: const Color(0xFFA81515),
            body: SizedBox(
              width: double.infinity,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.lock_clock, size: 80, color: Colors.white),
                  const SizedBox(height: 20),
                  const Text("THỜI GIAN HỌC BÀI", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
                  const SizedBox(height: 40),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
                    decoration: BoxDecoration(
                      color: Colors.black26,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.white24)
                    ),
                    child: Text(
                      _timeLeftString, // HIỂN THỊ ĐỒNG HỒ CHẠY
                      style: const TextStyle(fontSize: 50, fontWeight: FontWeight.bold, color: Colors.yellow, fontFamily: 'Courier'),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text("Cố lên! Hết giờ sẽ được chơi.", style: TextStyle(color: Colors.white70)),
                ],
              ),
            ),
          );
        }

        return const DashboardScreen();
      },
    );
  }
}