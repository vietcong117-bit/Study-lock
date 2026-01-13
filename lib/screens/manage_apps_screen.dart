// File: lib/screens/manage_apps_screen.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ManageAppsScreen extends StatelessWidget {
  const ManageAppsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Quản lý ứng dụng")),
      body: StreamBuilder<QuerySnapshot>(
        // Lấy danh sách app từ collection 'installed_apps' của device_1
        stream: FirebaseFirestore.instance
            .collection('devices')
            .doc('device_1')
            .collection('installed_apps')
            .orderBy('appName') // Sắp xếp theo tên A-Z
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          
          var docs = snapshot.data!.docs;
          if (docs.isEmpty) {
             return const Center(child: Text("Chưa có dữ liệu app từ máy con.\nHãy mở máy con lên trước!"));
          }

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, index) {
              var data = docs[index].data() as Map<String, dynamic>;
              String appName = data['appName'];
              String packageName = docs[index].id; // ID document chính là package name
              bool isAllowed = data['isAllowed'] ?? false;

              return SwitchListTile(
                title: Text(appName, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(packageName, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                value: isAllowed,
                activeColor: Colors.green,
                onChanged: (bool value) {
                  // Cập nhật trạng thái lên Firebase
                  FirebaseFirestore.instance
                      .collection('devices')
                      .doc('device_1')
                      .collection('installed_apps')
                      .doc(packageName)
                      .update({'isAllowed': value});
                },
              );
            },
          );
        },
      ),
    );
  }
}