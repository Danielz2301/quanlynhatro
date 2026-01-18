import 'package:quanlychungcu/Admin/adminPage/apartment_building.dart';
import 'package:quanlychungcu/Auth/login_or_register.dart';
import 'package:quanlychungcu/Auth/register/add_code.dart';
import 'package:quanlychungcu/User/components/circular.dart';
import 'package:quanlychungcu/User/page/u_home_page.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class AuthPageOptimized extends StatelessWidget {
  const AuthPageOptimized({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.hasData) {
            return AuthWrapper(user: snapshot.data!);
          }
          return const LoginOrRegister();
        },
      ),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  final User user;
  const AuthWrapper({super.key, required this.user});

  // Tối ưu 1: Tách logic hiển thị dialog ra một hàm riêng, dễ quản lý hơn
  void _handleBlockedUser(BuildContext context) {
    // Sử dụng addPostFrameCallback để đảm bảo dialog chỉ hiển thị sau khi build hoàn tất
    WidgetsBinding.instance.addPostFrameCallback((_) {
      showDialog(
        context: context,
        barrierDismissible: false,
        // Tối ưu hơn nữa: Tách AlertDialog ra widget riêng
        builder: (dialogContext) => const _BlockedUserDialog(),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    // Lắng nghe sự thay đổi của tài liệu người dùng
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance.collection('Users').doc(user.email).snapshots(),
      builder: (context, snapshot) {
        // 1. Trạng thái đang tải
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: LottieLoadingIndicator());
        }

        // 2. Trạng thái có lỗi
        if (snapshot.hasError) {
          return const Center(child: Text('Đã có lỗi xảy ra khi tải dữ liệu người dùng.'));
        }

        // 3. Tài liệu không tồn tại (thường xảy ra ngay sau khi đăng ký)
        if (!snapshot.hasData || !snapshot.data!.exists) {
          return const Center(child: LottieLoadingIndicator()); // Đợi dữ liệu được tạo
        }

        // 4. Khi đã có dữ liệu, tiến hành phân quyền
        final userData = snapshot.data!.data();
        final role = userData?['role'] as String?;

        // Xử lý tài khoản bị khóa (role = '3')
        if (role == '3') {
          _handleBlockedUser(context);
          return const Scaffold(body: Center(child: LottieLoadingIndicator())); // Hiển thị loading trong khi chờ dialog
        }

        // Phân quyền dựa trên vai trò
        switch (role) {
          case '1': return const MyAdminHome();
          case '2': return const User_HomePage();
          default: return const MyAddCODE(); // Nếu role không hợp lệ hoặc thiếu
        }
      },
    );
  }
}

// Widget cho Dialog tài khoản bị khóa
class _BlockedUserDialog extends StatelessWidget {
  const _BlockedUserDialog();

  // Tối ưu 1: Xử lý đăng xuất an toàn hơn
  Future<void> _signOutAndPop(BuildContext context) async {
    // Đăng xuất trước
    await FirebaseAuth.instance.signOut();
    // Sau đó pop dialog nếu context còn hợp lệ
    if (context.mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text("Tài Khoản Bị Khóa"),
      content: const Text("Tài khoản của bạn đã bị khóa bởi quản trị viên."),
      actions: [
        TextButton(
          onPressed: () => _signOutAndPop(context),
          child: const Text("Đóng"),
        ),
      ],
    );
  }
}
