import 'package:quanlychungcu/User/components/button.dart';
import 'package:quanlychungcu/User/components/dialog_success.dart';
import 'package:quanlychungcu/User/components/email_textformf.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class ForgetPassword extends StatefulWidget {
  const ForgetPassword({super.key});

  @override
  State<ForgetPassword> createState() => _ForgetPasswordState();
}

class _ForgetPasswordState extends State<ForgetPassword> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _passwordReset() async {
    // Sửa lỗi: Bỏ validator và kiểm tra thủ công
    if (_emailController.text.trim().isEmpty) {
      _showErrorSnackBar("Vui lòng nhập email của bạn");
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: _emailController.text.trim());
      if (mounted) {
        showDialog(
          context: context,
          builder: (context) => const MyCustomDialog(),
        );
      }
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        _showErrorSnackBar(e.message ?? "Lỗi không xác định");
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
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
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.of(context).pop(),
        ),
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
                  "Quên mật khẩu?",
                  style: TextStyle(fontFamily: 'Urbanist', color: Color(0xFF1E232C), fontSize: 30, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 15),
                const Text(
                  "Đừng lo lắng! Nó xảy ra. Vui lòng nhập địa chỉ email được liên kết với tài khoản của bạn.",
                  style: TextStyle(fontFamily: 'Urbanist', color: Color(0xFF8391A1), fontSize: 16),
                ),
                const SizedBox(height: 30),
                EmailTextForm(
                  controller: _emailController,
                  hintText: "Nhập email",
                  icon: const Icon(Icons.email),
                ),
                const SizedBox(height: 30),
                _isSubmitting
                  ? const Center(child: CircularProgressIndicator())
                  : GestureDetector(
                      onTap: _passwordReset,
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
