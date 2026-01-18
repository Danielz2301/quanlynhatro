import 'package:quanlychungcu/User/components/button.dart';
import 'package:quanlychungcu/User/components/required_textformf.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class MyAddCODE extends StatefulWidget {
  const MyAddCODE({super.key});

  @override
  State<MyAddCODE> createState() => _MyAddCODEState();
}

class _MyAddCODEState extends State<MyAddCODE> {
  final _formKey = GlobalKey<FormState>();
  final _codeController = TextEditingController();
  bool _isSubmitting = false;

  final String? _currentUserEmail = FirebaseAuth.instance.currentUser?.email;

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _addCode() async {
    if (_currentUserEmail == null) {
      _showErrorSnackBar('Không thể xác định người dùng hiện tại.');
      return;
    }
    // Dù không có validator, vẫn giữ để kiểm tra `validate()` của các custom widget nếu có
    if (!_formKey.currentState!.validate()) return;

    if (_codeController.text.trim().isEmpty) {
        _showErrorSnackBar("Vui lòng nhập mã mời");
        return;
    }

    setState(() => _isSubmitting = true);

    try {
      final code = _codeController.text.trim();
      final codeQuery = await FirebaseFirestore.instance.collection('ApartmentBuilding').where('CODE', isEqualTo: code).limit(1).get();

      if (codeQuery.docs.isEmpty) {
        throw Exception("Mã CODE bạn nhập không hợp lệ!");
      }

      await FirebaseFirestore.instance.collection('Users').doc(_currentUserEmail).update({'CODE': code});
      
      await _addNotificationToAdmin(code, _currentUserEmail!);
      
    } catch (e) {
      _showErrorSnackBar(e.toString().replaceFirst("Exception: ", ""));
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _addNotificationToAdmin(String code, String email) async {
    try {
      final adminQuery = await FirebaseFirestore.instance.collectionGroup('CODE').where('ApartmentBuildingCode', isEqualTo: code).limit(1).get();
      
      if (adminQuery.docs.isNotEmpty) {
        final adminRef = adminQuery.docs.first.reference.parent.parent!;
        await adminRef.collection('Notifications').add({
          'Title': 'Người dùng $email vừa tham gia!',
          'Content': 'Hãy mau sắp xếp chỗ ở cho người dùng $email',
          'UserEmail': email,
          'Status': false,
          'Timestamp': FieldValue.serverTimestamp(),
        });
      }
    } catch (e) {
      print("Lỗi khi gửi thông báo cho admin: $e");
    }
  }

  void _showErrorSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message), backgroundColor: Colors.red));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Thêm Mã Mời', style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 25.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),
                const Text(
                  "Thêm mã mời của tòa nhà",
                  style: TextStyle(fontFamily: 'Urbanist', color: Color(0xFF1E232C), fontSize: 30, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                const Text(
                  "Bạn vừa tạo tài khoản mới. Vui lòng nhập mã mời (CODE) do quản lý cung cấp để tham gia vào tòa nhà.",
                  style: TextStyle(fontFamily: 'Urbanist', color: Color(0xFF8391A1), fontSize: 16),
                ),
                const SizedBox(height: 30),
                RequiredTextForm(
                  controller: _codeController,
                  hintText: "Nhập mã mời...",
                  icon: const Icon(Icons.code),
                  obscureText: false,
                  maxLines: 1,
                ),
                const SizedBox(height: 30),
                _isSubmitting
                    ? const Center(child: CircularProgressIndicator())
                    : GestureDetector(
                        onTap: _addCode,
                        child: const MyButton(text: "Xác Nhận", color: Colors.black, colorText: Colors.white),
                      ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
