import 'package:quanlychungcu/Auth/register/admin_page.dart';
import 'package:quanlychungcu/Auth/register/user_page.dart';
import 'package:flutter/material.dart';

// Tối ưu 1: Chuyển sang StatelessWidget
class ManagementRegister extends StatelessWidget {
  final Function()? onTap;
  const ManagementRegister({super.key, this.onTap});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          // Tối ưu 2: Sử dụng leading và IconButton cho nút quay lại
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.black),
            onPressed: onTap,
          ),
          title: const Text(
            "Đăng ký để Bắt đầu",
            style: TextStyle(
              fontFamily: 'Urbanist',
              color: Color(0xFF1E232C),
              fontWeight: FontWeight.bold,
              fontSize: 20,
            ),
          ),
          // Tối ưu 3: Thêm const cho các widget tĩnh
          bottom: const TabBar(
            indicatorColor: Colors.blue, // Làm rõ màu indicator
            labelColor: Colors.blue,
            unselectedLabelColor: Colors.grey,
            tabs: [
              Tab(icon: Icon(Icons.person), text: "Người thuê"),
              Tab(icon: Icon(Icons.admin_panel_settings), text: "Người quản lý"), // Icon phù hợp hơn
            ],
          ),
        ),
        body: const TabBarView(
          children: [UserRegisterPage(), AdminRegisterPage()],
        ),
      ),
    );
  }
}
