import 'package:quanlychungcu/Auth/register/add_code.dart';
// SỬA LỖI: Sửa đường dẫn import cho RulesPage
import 'package:quanlychungcu/Admin/adminPage/Rules/page_rules.dart'; 
import 'package:quanlychungcu/User/page/drawer/account_page.dart';
import 'package:quanlychungcu/User/page/drawer/message/page_message.dart';
import 'package:quanlychungcu/User/page/room_service/u_room_page.dart';
import 'package:quanlychungcu/User/page/room_service/u_service_sb.dart';
import 'package:quanlychungcu/User/page/violate/u_page_violate.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class UserMainScreen extends StatefulWidget {
  const UserMainScreen({super.key});

  @override
  State<UserMainScreen> createState() => _UserMainScreenState();
}

class _UserMainScreenState extends State<UserMainScreen> {
  late Future<DocumentSnapshot?> _userDataFuture;

  @override
  void initState() {
    super.initState();
    _userDataFuture = _fetchUserData();
  }

  Future<DocumentSnapshot?> _fetchUserData() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null || user.email == null) {
        throw Exception('Bạn chưa đăng nhập. Vui lòng đăng nhập lại.');
      }
      return await FirebaseFirestore.instance.collection('Users').doc(user.email).get();
    } catch (e) {
      rethrow;
    }
  }

  void _retryFetch() {
    setState(() {
      _userDataFuture = _fetchUserData();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<DocumentSnapshot?>(
      future: _userDataFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const _LoadingScreen();
        }

        if (snapshot.hasError || !snapshot.hasData || !(snapshot.data?.exists ?? false)) {
          return _ErrorScreen(error: snapshot.error, onRetry: _retryFetch);
        }

        final userData = snapshot.data!.data() as Map<String, dynamic>;
        final code = userData['CODE'] as String?;

        if (code == null || code.trim().isEmpty || code == 'chuanhapcode') {
          return const _AddCodeScreen();
        }

        return _MainContent(userData: userData);
      },
    );
  }
}

class _LoadingScreen extends StatelessWidget {
  const _LoadingScreen();
  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}

class _ErrorScreen extends StatelessWidget {
  final Object? error;
  final VoidCallback onRetry;
  const _ErrorScreen({this.error, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Đã xảy ra lỗi: ${error.toString()}', textAlign: TextAlign.center, style: const TextStyle(fontFamily: 'Urbanist')),
              const SizedBox(height: 12),
              ElevatedButton(onPressed: onRetry, child: const Text('Thử lại')),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddCodeScreen extends StatelessWidget {
  const _AddCodeScreen();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Bạn chưa được liên kết với tòa nhà nào. Vui lòng nhập mã mời do quản lý cung cấp.', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'Urbanist')),
              const SizedBox(height: 12),
              ElevatedButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MyAddCODE())), child: const Text('Thêm Mã mời')),
            ],
          ),
        ),
      ),
    );
  }
}

class _MainContent extends StatelessWidget {
  final Map<String, dynamic> userData;
  const _MainContent({required this.userData});

  @override
  Widget build(BuildContext context) {
    final String code = userData['CODE'] ?? '';
    final String idApartmentBuilding = userData['idApartmentBuilding'] ?? '';
    final int idApartmentName = userData['idApartmentName'] ?? 0;

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _Header(),
            if (idApartmentBuilding.isNotEmpty)
              ...[
                const _SectionTitle(title: "Phòng của bạn: "),
                const UserRoomInfo(),
                const _SectionDivider(),
                const _SectionTitle(title: "Dịch vụ hàng tháng: "),
                ServiceHorizontalList(
                  idApartmentBuilding: idApartmentBuilding,
                  idApartmentName: idApartmentName,
                ),
                const _SectionDivider(),
              ]
            else
              const _WaitingForApartment(),
            _FeatureGrid(code: code),
            const SizedBox(height: 50),
          ],
        ),
      ),
    );
  }
}

class _WaitingForApartment extends StatelessWidget {
  const _WaitingForApartment();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 40),
      child: Center(
        child: Text(
          'Tài khoản của bạn đang chờ quản lý sắp xếp phòng...',
          textAlign: TextAlign.center,
          style: TextStyle(fontFamily: 'Urbanist', fontSize: 16, color: Colors.grey),
        ),
      ),
    );
  }
}


class _Header extends StatelessWidget {
  const _Header();
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 200,
      decoration: const BoxDecoration(image: DecorationImage(image: AssetImage('assets/images/image_apartment.jpg'), fit: BoxFit.cover)),
      child: Container(
        decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.bottomRight, colors: [Colors.black.withOpacity(.8), Colors.black.withOpacity(.5)])),
        child: const Center(child: Text("Trang Chủ", style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.bold))),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 25, 20, 10),
      child: Text(title, style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.bold, fontSize: 22, fontFamily: "Urbanist")),
    );
  }
}

class _SectionDivider extends StatelessWidget {
  const _SectionDivider();
  @override
  Widget build(BuildContext context) {
    return const Padding(padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15), child: Divider(thickness: 0.5, color: Colors.black));
  }
}

class _FeatureGrid extends StatelessWidget {
  final String code;
  const _FeatureGrid({required this.code});

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      padding: const EdgeInsets.all(16),
      children: [
        _FeatureGridItem(icon: Icons.person, label: "Tài Khoản", color: Colors.brown, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MyAccount()))),
        _FeatureGridItem(icon: Icons.gavel, label: "Vi Phạm", color: Colors.red, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const User_ViolatePage()))),
        _FeatureGridItem(icon: Icons.forum, label: "Tin Nhắn", color: Colors.deepPurple, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MyMessage()))),
        // SỬA LỖI: Bỏ tham số `cODE` không cần thiết
        _FeatureGridItem(icon: Icons.text_snippet_outlined, label: "Nội Quy", color: Colors.green, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RulesPage()))),
      ],
    );
  }
}

class _FeatureGridItem extends StatelessWidget {
  final IconData icon; final String label; final Color color; final VoidCallback onTap;
  const _FeatureGridItem({required this.icon, required this.label, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(15), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), spreadRadius: 1, blurRadius: 8, offset: const Offset(0, 4))]),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 30),
            const SizedBox(height: 8),
            Text(label, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 16, fontFamily: "Urbanist", fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}
