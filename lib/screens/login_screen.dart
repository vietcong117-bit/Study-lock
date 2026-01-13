// File: lib/screens/login_screen.dart
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart'; // Thư viện xác thực
import 'parent_screen.dart';
import 'kiosk_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _isParentMode = true; 
  final _emailController = TextEditingController();
  final _passController = TextEditingController();
  bool _isLoading = false; // Để hiện vòng xoay khi đang đăng nhập

  // Hàm xử lý Đăng nhập thật với Firebase
  Future<void> _handleLogin() async {
    // 1. Nếu là Học sinh -> Vào thẳng (hoặc sau này làm mã PIN)
    if (!_isParentMode) {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const KioskScreen()));
      return;
    }

    // 2. Nếu là Phụ huynh -> Check Firebase Auth
    setState(() => _isLoading = true);
    
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passController.text.trim(),
      );

      // Đăng nhập thành công -> Vào màn hình Phụ huynh
      if (!mounted) return;
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const ParentScreen()));
      
    } on FirebaseAuthException catch (e) {
      // Xử lý lỗi (sai pass, không tìm thấy email...)
      String message = "Lỗi đăng nhập!";
      if (e.code == 'user-not-found') message = "Không tìm thấy tài khoản này.";
      if (e.code == 'wrong-password') message = "Sai mật khẩu.";
      
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message), backgroundColor: Colors.red));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Logo App
              Icon(_isParentMode ? Icons.admin_panel_settings : Icons.school, 
                   size: 80, color: _isParentMode ? Colors.blue : Colors.orange),
              const SizedBox(height: 20),
              
              Text(
                "STUDY LOCK", 
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.grey[800])
              ),
              const SizedBox(height: 40),

              // Switcher chọn vai trò (Giữ nguyên cái cũ vì nó đẹp rồi)
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(25)),
                child: Row(
                  children: [
                    _buildTab("Phụ Huynh", true),
                    _buildTab("Học Sinh", false),
                  ],
                ),
              ),
              const SizedBox(height: 30),

              // Form nhập liệu
              if (_isParentMode) ...[
                TextField(
                  controller: _emailController,
                  decoration: const InputDecoration(
                    labelText: "Email", prefixIcon: Icon(Icons.email_outlined),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 15),
                TextField(
                  controller: _passController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: "Mật khẩu", prefixIcon: Icon(Icons.lock_outline),
                    border: OutlineInputBorder(),
                  ),
                ),
              ] else ...[
                 Container(
                   padding: const EdgeInsets.all(15),
                   decoration: BoxDecoration(color: Colors.orange[50], borderRadius: BorderRadius.circular(10)),
                   child: const Text("Chế độ Học sinh không cần mật khẩu. Nhấn nút bên dưới để vào.", textAlign: TextAlign.center),
                 )
              ],

              const SizedBox(height: 30),

              // Nút Đăng nhập
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _isParentMode ? Colors.blue : Colors.orange,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: _isLoading ? null : _handleLogin,
                  child: _isLoading 
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(_isParentMode ? "ĐĂNG NHẬP" : "BẮT ĐẦU HỌC", style: const TextStyle(color: Colors.white, fontSize: 16)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTab(String title, bool isParent) {
    bool isActive = _isParentMode == isParent;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _isParentMode = isParent),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isActive ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
            boxShadow: isActive ? [BoxShadow(color: Colors.black12, blurRadius: 4)] : null,
          ),
          child: Center(
            child: Text(title, style: TextStyle(fontWeight: FontWeight.bold, color: isActive ? Colors.black : Colors.grey)),
          ),
        ),
      ),
    );
  }
}