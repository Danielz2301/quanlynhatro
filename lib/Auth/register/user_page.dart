import 'package:quanlychungcu/Auth/google_login.dart';
import 'package:quanlychungcu/User/components/button.dart';
import 'package:quanlychungcu/User/components/email_textformf.dart';
import 'package:quanlychungcu/User/components/password_textformfield.dart';
import 'package:quanlychungcu/User/components/required_textformf.dart';
import 'package:quanlychungcu/User/components/sex_textformf.dart';
import 'package:quanlychungcu/User/components/square_tile.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class UserRegisterPage extends StatefulWidget {
  final Function()? onTap;
  const UserRegisterPage({super.key, this.onTap});

  @override
  State<UserRegisterPage> createState() => _UserRegisterPageState();
}

class _UserRegisterPageState extends State<UserRegisterPage> {
  final _formKey = GlobalKey<FormState>();
  bool _isSubmitting = false;

  // Controllers
  final _userNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _codeController = TextEditingController();
  final _sexController = TextEditingController();
  final _phoneController = TextEditingController();
  final _cccdController = TextEditingController();
  final _addressController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  @override
  void dispose() {
    _userNameController.dispose();
    _emailController.dispose();
    _codeController.dispose();
    _sexController.dispose();
    _phoneController.dispose();
    _cccdController.dispose();
    _addressController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _addNotificationToAdmin(String code, String email) async {
    final wrappedEmail = email.replaceAll('@', '@\u200B');
    try {
      final adminQuery = await FirebaseFirestore.instance.collectionGroup('CODE').where('ApartmentBuildingCode', isEqualTo: code).limit(1).get();

      if (adminQuery.docs.isNotEmpty) {
        final adminRef = adminQuery.docs.first.reference.parent.parent!;
        await adminRef.collection('Notifications').add({
          'Title': 'Người dùng $wrappedEmail vừa đăng ký tài khoản!',
          'Content': 'Hãy mau sắp xếp chỗ ở cho người dùng $wrappedEmail',
          'UserEmail': email,
          'Status': false,
          'Timestamp': Timestamp.now(),
        });
      }
    } catch (e) {
      print("Lỗi khi gửi thông báo cho admin: $e");
    }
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
      final code = _codeController.text.trim();
      final querySnapshot = await FirebaseFirestore.instance.collection('ApartmentBuilding').where('CODE', isEqualTo: code).limit(1).get();

      if (querySnapshot.docs.isEmpty) {
        throw Exception("Mã CODE bạn nhập không tồn tại!");
      }

      final cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );

      await FirebaseFirestore.instance.collection("Users").doc(cred.user!.email).set({
        'email': _emailController.text.trim(),
        'username': _userNameController.text.trim().isNotEmpty ? _userNameController.text.trim() : 'Người dùng',
        'idApartmentBuilding': "", 'idApartmentFloor': "", 'idApartment': "", 'idApartmentName': 0,
        'role': "2",
        'CODE': code,
        'Phone': _phoneController.text.trim(),
        'CCCD': _cccdController.text.trim(),
        'Address': _addressController.text.trim(),
        'Sex': _sexController.text.trim().isNotEmpty ? _sexController.text.trim() : '1',
      });

      await _addNotificationToAdmin(code, _emailController.text.trim());
      
      if(mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Đăng ký thành công!")));

    } on FirebaseAuthException catch (e) {
      _showErrorSnackBar(e.message ?? e.code);
    } catch (e) {
      _showErrorSnackBar(e.toString().replaceFirst("Exception: ", ""));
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
                RequiredTextForm(maxLines: 1, controller: _userNameController, hintText: "Tên Người dùng", icon: const Icon(Icons.person), obscureText: false),
                const SizedBox(height: 20),
                EmailTextForm(controller: _emailController, hintText: "Email", icon: const Icon(Icons.email)),
                const SizedBox(height: 20),
                RequiredTextForm(maxLines: 1, controller: _codeController, hintText: "Nhập mã code tòa nhà", icon: const Icon(Icons.code), obscureText: false),
                const SizedBox(height: 20),
                RequiredTextForm(maxLines: 1, controller: _phoneController, hintText: "Số điện thoại", icon: const Icon(Icons.phone_android), obscureText: false, isNumber: true),
                const SizedBox(height: 20),
                SexTextForm(controller: _sexController, hintText: "Nam: 1, Nữ: 0", icon: const Icon(Icons.female), obscureText: false),
                const SizedBox(height: 20),
                RequiredTextForm(maxLines: 1, controller: _addressController, hintText: "Địa chỉ", icon: const Icon(Icons.location_on), obscureText: false),
                const SizedBox(height: 20),
                RequiredTextForm(maxLines: 1, controller: _cccdController, hintText: "Căn Cước Công Dân", icon: const Icon(Icons.assignment_ind_rounded), obscureText: false, isNumber: true),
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
                const SizedBox(height: 40),
                const _SocialLoginSection(),
                const SizedBox(height: 20),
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
