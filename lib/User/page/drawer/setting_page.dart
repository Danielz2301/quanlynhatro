import 'package:quanlychungcu/Auth/auth_page_optimized.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class MySettingsPage extends StatefulWidget {
  const MySettingsPage({super.key});

  @override
  State<MySettingsPage> createState() => _MySettingsPageState();
}

class _MySettingsPageState extends State<MySettingsPage> {
  // Tối ưu: Lấy email và theo dõi state một cách an toàn
  String? _userEmail;
  bool _isDeleting = false;

  @override
  void initState() {
    super.initState();
    _userEmail = FirebaseAuth.instance.currentUser?.email;
  }

  // Tối ưu: Tách logic xóa tài khoản ra hàm riêng
  Future<void> _deleteAccount() async {
    if (_userEmail == null) {
      _showErrorSnackBar("Không thể xác định người dùng để xóa.");
      return;
    }

    // Hiển thị dialog xác nhận
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Xóa Tài Khoản Vĩnh Viễn?"),
        content: const Text("Hành động này không thể hoàn tác. Tất cả dữ liệu của bạn sẽ bị xóa. Bạn có chắc chắn?"),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text("Hủy")),
          TextButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text("Xóa Vĩnh Viễn", style: TextStyle(color: Colors.red))),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _isDeleting = true);

    try {
      // Xóa tài liệu người dùng trong Firestore
      await FirebaseFirestore.instance.collection('Users').doc(_userEmail).delete();
      
      // Xóa tài khoản trong Firebase Authentication
      await FirebaseAuth.instance.currentUser?.delete();

      if (mounted) {
        // Điều hướng về trang xác thực và xóa tất cả các trang cũ
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const AuthPageOptimized()),
          (route) => false,
        );
      }
    } catch (e) {
      if (mounted) {
        _showErrorSnackBar("Lỗi khi xóa tài khoản: $e");
        setState(() => _isDeleting = false);
      }
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Cài đặt")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Khu vực nguy hiểm", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
            const Divider(color: Colors.red),
            const SizedBox(height: 10),
            // Hiển thị nút xóa hoặc loading
            _isDeleting
                ? const Center(child: CircularProgressIndicator(color: Colors.red))
                : ListTile(
                    leading: const Icon(Icons.delete_forever, color: Colors.red),
                    title: const Text("Xóa tài khoản vĩnh viễn"),
                    subtitle: const Text("Hành động này không thể hoàn tác."),
                    onTap: _userEmail != null ? _deleteAccount : null, // Vô hiệu hóa nếu không có email
                  ),
          ],
        ),
      ),
    );
  }
}
