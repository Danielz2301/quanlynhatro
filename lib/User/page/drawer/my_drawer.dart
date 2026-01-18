import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:quanlychungcu/Auth/auth_page_optimized.dart';
import 'package:quanlychungcu/User/page/drawer/account_page.dart';
import 'package:quanlychungcu/User/page/drawer/contact_page.dart';
import 'package:quanlychungcu/User/page/drawer/message/page_message.dart';
import 'package:quanlychungcu/User/page/drawer/setting_page.dart';

class MyDrawer extends StatefulWidget {
  const MyDrawer({super.key});

  @override
  State<MyDrawer> createState() => _MyDrawerState();
}

class _MyDrawerState extends State<MyDrawer> {
  late final Future<Map<String, String?>> _userDataFuture;
  int _selectedIndex = 0; 

  @override
  void initState() {
    super.initState();
    _userDataFuture = _fetchUserData();
  }

  Future<Map<String, String?>> _fetchUserData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || user.email == null) {
      throw Exception('Không tìm thấy người dùng.');
    }
    try {
      final doc = await FirebaseFirestore.instance.collection('Users').doc(user.email).get();
      if (doc.exists) {
        return {
          'email': user.email,
          'username': doc.data()?['username'] as String?,
          'role': doc.data()?['role'] as String?,
        };
      }
      throw Exception('Tài liệu người dùng không tồn tại.');
    } catch (e) {
      throw Exception('Lỗi khi lấy dữ liệu: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: Colors.white,
      child: FutureBuilder<Map<String, String?>>(
        future: _userDataFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError || !snapshot.hasData) {
            return _buildErrorDrawer(snapshot.error);
          }

          final userData = snapshot.data!;
          return _buildDrawerContent(context, userData);
        },
      ),
    );
  }

  Widget _buildDrawerContent(BuildContext context, Map<String, String?> userData) {
    return Column(
      children: [
        _DrawerHeader(userData: userData),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(8),
            children: [
              _DrawerMenuItem(title: "Trang Chủ", icon: Icons.home_rounded, isSelected: _selectedIndex == 0, onTap: () => _onItemTapped(0, context, null)),
              if (userData['role'] == "2")
                _DrawerMenuItem(title: "Tin Nhắn", icon: Icons.message_rounded, isSelected: _selectedIndex == 1, onTap: () => _onItemTapped(1, context, () => const MyMessage())),
              _DrawerMenuItem(title: "Tài Khoản", icon: Icons.account_circle_rounded, isSelected: _selectedIndex == 2, onTap: () => _onItemTapped(2, context, () => const MyAccount())),
              if (userData['role'] == "2")
                _DrawerMenuItem(title: "Cài đặt", icon: Icons.settings_rounded, isSelected: _selectedIndex == 3, onTap: () => _onItemTapped(3, context, () => const MySettingsPage())),
              _DrawerMenuItem(title: "Thông Tin Liên Hệ", icon: Icons.contact_page_rounded, isSelected: _selectedIndex == 4, onTap: () => _onItemTapped(4, context, () => const ContractPage())),
            ],
          ),
        ),
        const Divider(height: 1, indent: 16, endIndent: 16),
        _LogoutButton(onTap: () => _signOut(context)),
      ],
    );
  }

  Widget _buildErrorDrawer(Object? error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 48),
            const SizedBox(height: 16),
            Text('Lỗi tải thông tin: \n${error.toString()}', textAlign: TextAlign.center),
            const SizedBox(height: 16),
            _LogoutButton(onTap: () => _signOut(context)),
          ],
        ),
      ),
    );
  }

  // SỬA LỖI: Chỉnh lại kiểu dữ liệu của pageBuilder
  void _onItemTapped(int index, BuildContext context, Widget Function()? pageBuilder) {
    setState(() => _selectedIndex = index);
    Navigator.pop(context);
    if (pageBuilder != null) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => pageBuilder()));
    }
  }

  Future<void> _signOut(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Đăng Xuất"),
        content: const Text("Bạn có chắc chắn muốn đăng xuất?"),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text("Hủy")),
          TextButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text("Đăng Xuất", style: TextStyle(color: Colors.red))),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await FirebaseAuth.instance.signOut();
      if (context.mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const AuthPageOptimized()),
          (route) => false,
        );
      }
    } catch (e) {
      print('Lỗi khi đăng xuất: $e');
    }
  }
}

class _DrawerHeader extends StatelessWidget {
  final Map<String, String?> userData;
  const _DrawerHeader({required this.userData});

  String _getRoleText(String? role) {
    switch (role) {
      case "1": return "Quản lý";
      case "2": return "Người thuê";
      case "3": return "Đã khóa";
      default: return "Chưa xác định";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 220,
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 60, 20, 20),
      decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xFF35C2C1), Colors.blueGrey], begin: Alignment.topLeft, end: Alignment.bottomRight)),
      child: Row(
        children: [
          Container(
            decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 5)]),
            child: const CircleAvatar(backgroundImage: AssetImage('assets/icons/icon_main.png'), radius: 38),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text("Xin chào,", style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 16)),
                Text(userData['username'] ?? userData['email'] ?? "", overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(_getRoleText(userData['role']), style: TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 14)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DrawerMenuItem extends StatelessWidget {
  final String title;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _DrawerMenuItem({required this.title, required this.icon, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final color = isSelected ? Theme.of(context).primaryColor : Colors.black87;
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 2),
      decoration: BoxDecoration(
        color: isSelected ? Theme.of(context).primaryColor.withOpacity(0.1) : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: Icon(icon, color: color, size: 24),
        title: Text(title, style: TextStyle(fontSize: 16, fontWeight: isSelected ? FontWeight.bold : FontWeight.w500, color: color)),
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}

class _LogoutButton extends StatelessWidget {
  final VoidCallback onTap;
  const _LogoutButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: ListTile(
        leading: const Icon(Icons.logout_rounded, color: Colors.red, size: 24),
        title: const Text("Đăng Xuất", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: Colors.red)),
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
