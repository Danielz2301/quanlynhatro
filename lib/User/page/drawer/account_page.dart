import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:quanlychungcu/User/components/text_field.dart';

class MyAccount extends StatefulWidget {
  const MyAccount({super.key});

  @override
  State<MyAccount> createState() => _MyAccountState();
}

class _MyAccountState extends State<MyAccount> {
  // Tối ưu 1: Lấy thông tin người dùng an toàn bằng Future
  Future<User> _fetchCurrentUser() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw Exception("Chưa đăng nhập!");
    }
    return user;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[200],
      appBar: AppBar(
        title: const Text("Tài Khoản"),
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: FutureBuilder<User>(
        future: _fetchCurrentUser(),
        builder: (context, userSnapshot) {
          if (userSnapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (userSnapshot.hasError || !userSnapshot.hasData) {
            return Center(child: Text(userSnapshot.error?.toString() ?? "Không thể tải thông tin người dùng."));
          }

          final user = userSnapshot.data!;

          return StreamBuilder<DocumentSnapshot>(
            stream: FirebaseFirestore.instance.collection('Users').doc(user.email).snapshots(),
            builder: (context, docSnapshot) {
              if (docSnapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (docSnapshot.hasError || !docSnapshot.hasData || !docSnapshot.data!.exists) {
                return const Center(child: Text("Không tìm thấy thông tin tài khoản"));
              }

              final userData = docSnapshot.data!.data() as Map<String, dynamic>;

              return SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                child: Column(
                  children: [
                    _Header(userData: userData),
                    const SizedBox(height: 24),
                    _InfoCard(userData: userData, userEmail: user.email!),
                    const SizedBox(height: 24),
                    _LogoutButton(),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

// --- TÁCH CÁC WIDGET CON ĐỂ DỄ QUẢN LÝ ---

class _Header extends StatelessWidget {
  final Map<String, dynamic> userData;
  const _Header({required this.userData});

  @override
  Widget build(BuildContext context) {
    final isMale = userData['Sex'] == "1";
    return Container(
      padding: const EdgeInsets.all(24.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 50,
            backgroundImage: AssetImage(isMale ? 'assets/avatars/avatar_boy.png' : 'assets/avatars/avatar_female.png'),
          ),
          const SizedBox(height: 16),
          Text(userData['username'] ?? 'N/A', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, fontFamily: "Urbanist")),
          const SizedBox(height: 4),
          Text(userData['email'] ?? 'N/A', style: TextStyle(fontSize: 16, color: Colors.grey[600], fontFamily: "Urbanist")),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final Map<String, dynamic> userData;
  final String userEmail;

  const _InfoCard({required this.userData, required this.userEmail});

  // Tối ưu 2: Tách dialog và logic chỉnh sửa
  Future<void> _editField(BuildContext context, String field, String fieldInfo) async {
    final String? newValue = await showDialog<String>(
      context: context,
      builder: (context) => _EditFieldDialog(fieldInfo: fieldInfo, initialValue: userData[field] ?? ""),
    );

    if (newValue != null && newValue.trim().isNotEmpty) {
      if (field == 'Sex' && newValue.trim() != "1" && newValue.trim() != "0") {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Nhập sai cú pháp! Nam là '1', Nữ là '0'"), backgroundColor: Colors.orange),
        );
        return;
      }
      try {
        await FirebaseFirestore.instance.collection('Users').doc(userEmail).update({field: newValue});
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Cập nhật thành công!"), backgroundColor: Colors.green),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Lỗi khi cập nhật: $e"), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          children: [
            _InfoTile(icon: Icons.person_outline, title: "Họ tên", subtitle: userData['username'] ?? "...", onTap: () => _editField(context, 'username', "Họ tên")),
            _InfoTile(icon: Icons.work_outline, title: "Vai trò", subtitle: (userData['role'] == "1") ? "Quản lý" : "Người thuê"),
            _InfoTile(icon: Icons.transgender_outlined, title: "Giới tính", subtitle: (userData['Sex'] == "1") ? "Nam" : "Nữ", onTap: () => _editField(context, 'Sex', "Giới tính (1: Nam, 0: Nữ)")),
            _InfoTile(icon: Icons.phone_outlined, title: "Số điện thoại", subtitle: userData['Phone'] ?? "...", onTap: () => _editField(context, 'Phone', "Số điện thoại")),
            _InfoTile(icon: Icons.credit_card_outlined, title: "Căn Cước Công Dân", subtitle: userData['CCCD'] ?? "...", onTap: () => _editField(context, 'CCCD', "Căn cước công dân")),
            _InfoTile(icon: Icons.home_outlined, title: "Địa chỉ", subtitle: userData['Address'] ?? "...", onTap: () => _editField(context, 'Address', "Địa chỉ")),
            _InfoTile(icon: Icons.qr_code, title: "Mã giới thiệu", subtitle: userData['CODE'] ?? "...", isLast: true),
          ],
        ),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String title, subtitle;
  final VoidCallback? onTap;
  final bool isLast;

  const _InfoTile({required this.icon, required this.title, required this.subtitle, this.onTap, this.isLast = false});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ListTile(
          leading: Icon(icon, color: Colors.grey[700]),
          title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontFamily: "Urbanist")),
          subtitle: Text(subtitle, style: TextStyle(fontFamily: "Urbanist", color: Colors.grey[600])),
          trailing: onTap != null ? IconButton(icon: Icon(Icons.edit, color: Colors.grey[400]), onPressed: onTap) : null,
        ),
        if (!isLast) const Divider(height: 1, indent: 16, endIndent: 16),
      ],
    );
  }
}

class _LogoutButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        icon: const Icon(Icons.logout, color: Colors.white),
        label: const Text("Đăng Xuất", style: TextStyle(fontSize: 16, color: Colors.white, fontFamily: "Urbanist")),
        onPressed: () async {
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
          if (confirm == true) {
            await FirebaseAuth.instance.signOut();
          }
        },
        style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14), backgroundColor: Colors.redAccent, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
      ),
    );
  }
}

// Tối ưu 2: Dialog chỉnh sửa được tách ra
class _EditFieldDialog extends StatefulWidget {
  final String fieldInfo;
  final String initialValue;
  const _EditFieldDialog({required this.fieldInfo, required this.initialValue});

  @override
  State<_EditFieldDialog> createState() => _EditFieldDialogState();
}

class _EditFieldDialogState extends State<_EditFieldDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Colors.white,
      title: Text("Chỉnh sửa ${widget.fieldInfo}", style: const TextStyle(color: Colors.black, fontFamily: "Urbanist")),
      content: CustomTextFormField(
          controller: _controller,
          hintText: "Nhập thông tin mới",
        ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text("Hủy", style: TextStyle(color: Colors.black, fontFamily: "Urbanist"))),
        TextButton(onPressed: () => Navigator.of(context).pop(_controller.text), child: const Text("Lưu", style: TextStyle(color: Colors.black, fontFamily: "Urbanist"))),
      ],
    );
  }
}
