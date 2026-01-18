import 'package:quanlychungcu/Auth/google_login.dart';
import 'package:quanlychungcu/User/components/email_textformf.dart';
import 'package:quanlychungcu/User/components/password_textformfield.dart';
import 'package:quanlychungcu/User/components/square_tile.dart';
import 'package:quanlychungcu/Auth/forget_password_page.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class LoginPage extends StatefulWidget {
  final Function()? onTap;
  const LoginPage({super.key, this.onTap});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    if (_emailController.text.trim().isEmpty || _passwordController.text.trim().isEmpty) {
      _showErrorSnackBar("Vui lòng nhập đầy đủ email và mật khẩu");
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );
    } on FirebaseAuthException catch (e) {
      _showErrorSnackBar(_getErrorMessage(e.code));
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  String _getErrorMessage(String errorCode) {
    switch (errorCode) {
      case 'user-not-found':
        return "Tài khoản không tồn tại.";
      case 'wrong-password':
        return "Bạn đã nhập sai mật khẩu.";
      case 'invalid-email':
        return "Email không hợp lệ.";
      case 'user-disabled':
        return "Tài khoản đã bị vô hiệu hóa.";
      case 'too-many-requests':
        return "Quá nhiều yêu cầu. Vui lòng thử lại sau.";
      default:
        return "Đã xảy ra lỗi không xác định.";
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 25.0, vertical: 20.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const _Header(),
                const SizedBox(height: 30),
                EmailTextForm(
                  controller: _emailController,
                  hintText: "Nhập email",
                  icon: const Icon(Icons.email),
                ),
                const SizedBox(height: 20),
                PasswordTextForm(
                  controller: _passwordController,
                  hintText: "Nhập mật khẩu",
                  icon: const Icon(Icons.lock),
                ),
                const SizedBox(height: 15),
                const _ForgotPasswordButton(),
                const SizedBox(height: 25),
                _isSubmitting
                    ? const Center(child: CircularProgressIndicator())
                    : SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _signIn,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.black,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          )
                        ),
                        child: const Text("Đăng nhập", style: TextStyle(fontSize: 16, fontFamily: 'Urbanist')),
                      ),
                    ),
                const SizedBox(height: 40),
                const _SocialLoginSection(),
                const SizedBox(height: 30),
                _RegisterNow(onTap: widget.onTap),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();
  @override
  Widget build(BuildContext context) {
    return const Text(
      "Chào mừng trở lại!\nRất vui khi thấy bạn!",
      style: TextStyle(fontFamily: 'Urbanist', color: Color(0xFF1E232C), fontSize: 30, fontWeight: FontWeight.bold),
    );
  }
}

class _ForgotPasswordButton extends StatelessWidget {
  const _ForgotPasswordButton();
  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerRight,
      child: GestureDetector(
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ForgetPassword())),
        child: const Text(
          "Quên mật khẩu?",
          style: TextStyle(fontFamily: 'Urbanist', fontWeight: FontWeight.bold, color: Color(0xFF35C2C1)),
        ),
      ),
    );
  }
}

class _SocialLoginSection extends StatelessWidget {
  const _SocialLoginSection();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Row(
          children: [
            Expanded(child: Divider(thickness: 0.5)),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 10),
              child: Text("Hoặc đăng nhập với", style: TextStyle(fontFamily: 'Urbanist', fontSize: 14, color: Color(0xFF6A707C))),
            ),
            Expanded(child: Divider(thickness: 0.5)),
          ],
        ),
        const SizedBox(height: 40),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SquareTile(imagePath: 'assets/icons/icon_google.png', onTap: () => AuthService().signInWithGoogle()),
            const SizedBox(width: 20),
            SquareTile(
              imagePath: 'assets/icons/icon_phone.png',
              onTap: () => showDialog(
                context: context,
                builder: (_) => AlertDialog(
                  title: const Text("Chức Năng Chưa Hoàn Thiện"),
                  content: const Text("Bạn vui lòng thử lại sau, chức năng hiện tại chưa hoàn thiện"),
                  actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text("Đóng"))],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _RegisterNow extends StatelessWidget {
  final Function()? onTap;
  const _RegisterNow({this.onTap});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text("Bạn đã có tài khoản? ", style: TextStyle(fontFamily: 'Urbanist', fontSize: 15, color: Color(0xFF1E232C))),
        GestureDetector(
          onTap: onTap,
          child: const Text(
            " Đăng ký ngay",
            style: TextStyle(fontFamily: 'Urbanist', fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF35C2C1)),
          ),
        )
      ],
    );
  }
}
