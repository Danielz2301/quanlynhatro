import 'package:quanlychungcu/User/components/button.dart';
import 'package:quanlychungcu/User/components/email_textformf.dart';
import 'package:quanlychungcu/User/components/password_textformfield.dart';
import 'package:quanlychungcu/User/components/required_textformf.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class AdminRegisterPage extends StatefulWidget {
  final Function()? onTap;
  const AdminRegisterPage({super.key, this.onTap});

  @override
  State<AdminRegisterPage> createState() => _AdminRegisterPageState();
}

class _AdminRegisterPageState extends State<AdminRegisterPage> {
  final _formKey = GlobalKey<FormState>();
  bool _isSubmitting = false;

  // Controllers
  final _userNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  @override
  void dispose() {
    _userNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _signUp() async {
    if (_isSubmitting) return;
    if (!_formKey.currentState!.validate()) return;

    if (_passwordController.text != _confirmPasswordController.text) {
      _showErrorSnackBar("Mật khẩu không trùng nhau");
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final userCredential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );
      
      await FirebaseFirestore.instance.collection('Users').doc(userCredential.user!.email).set({
        'email': _emailController.text.trim(),
        'username': _userNameController.text.trim(),
        'idApartmentBuilding': "",
        'idApartmentFloor': "",
        'idApartment': "",
        'idApartmentName': 0,
        'role': "1", // Role for Admin
        'Sex': "1",
        'CODE': '' 
      });

    } on FirebaseAuthException catch (e) {
      _showErrorSnackBar(e.message ?? e.code);
    } catch (e) {
      _showErrorSnackBar("Đã có lỗi xảy ra: $e");
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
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
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 25.0, vertical: 15.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),
                // SỬA LỖI: Thêm khoảng cách và chỉnh maxLine
                RequiredTextForm(maxLines: 1, controller: _userNameController, hintText: "Tên Người dùng", icon: const Icon(Icons.person), obscureText: false),
                const SizedBox(height: 20),
                EmailTextForm(controller: _emailController, hintText: "Email", icon: const Icon(Icons.email)),
                const SizedBox(height: 20),
                PasswordTextForm(controller: _passwordController, hintText: "Mật khẩu", icon: const Icon(Icons.lock)),
                const SizedBox(height: 20),
                PasswordTextForm(controller: _confirmPasswordController, hintText: "Nhập lại mật khẩu", icon: const Icon(Icons.lock_reset_sharp)),
                const SizedBox(height: 25),
                _isSubmitting
                    ? const Center(child: CircularProgressIndicator())
                    : Center(
                        child: GestureDetector(
                          onTap: _signUp,
                          child: const MyButton(
                            text: "Đăng ký",
                            color: Colors.black,
                            colorText: Colors.white,
                          ),
                        ),
                      ),
                const SizedBox(height: 25),
                _LoginNow(onTap: widget.onTap),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LoginNow extends StatelessWidget {
  final Function()? onTap;
  const _LoginNow({this.onTap});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text("Bạn đã có tài khoản? ", style: TextStyle(fontFamily: 'Urbanist', fontSize: 15, color: Color(0xFF1E232C))),
        GestureDetector(
          onTap: onTap,
          child: const Text(" Đăng nhập, ngay!", style: TextStyle(fontFamily: 'Urbanist', fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF35C2C1))),
        ),
      ],
    );
  }
}
