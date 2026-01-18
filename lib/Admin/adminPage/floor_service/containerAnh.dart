import 'package:quanlychungcu/User/page/notification/admin_page_notification.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

class ContainerAnh extends StatelessWidget {
  final VoidCallback onSearchTap;
  const ContainerAnh({super.key, required this.onSearchTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 300,
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: AssetImage('assets/images/image_apartment.jpg'),
          fit: BoxFit.cover,
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.bottomRight,
            colors: [
              Colors.black.withOpacity(0.6),
              Colors.black.withOpacity(0.1),
            ],
          ),
        ),
        child: Column(
          children: [
            // Tối ưu 1: Tách UI ra widget riêng
            const _TopBar(),
            const Spacer(),
            _SearchSection(onSearchTap: onSearchTap),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}

// --- WIDGETS ĐƯỢC TÁCH RA ---

class _TopBar extends StatelessWidget {
  const _TopBar();

  @override
  Widget build(BuildContext context) {
    final userEmail = FirebaseAuth.instance.currentUser?.email;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Tối ưu 3: Sử dụng IconButton chuẩn
            IconButton(
              icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
              onPressed: () => Navigator.of(context).pop(),
              style: IconButton.styleFrom(
                side: const BorderSide(color: Colors.white54),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            if (userEmail != null)
              StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('Users')
                    .doc(userEmail)
                    .collection('Notifications')
                    .where('Status', isEqualTo: false)
                    .snapshots(),
                builder: (context, snapshot) {
                  // Tối ưu 2: Đơn giản hóa logic StreamBuilder
                  final bool hasUnread = snapshot.hasData && snapshot.data!.docs.isNotEmpty;
                  final String lottieAsset = hasUnread
                      ? 'assets/animation/notification_dynamic.json'
                      : 'assets/animation/notification_static.json';

                  return GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const NotificationsAdminPage()),
                      );
                    },
                    child: SizedBox(
                      width: 60,
                      height: 60,
                      child: Lottie.asset(lottieAsset, fit: BoxFit.contain),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _SearchSection extends StatelessWidget {
  final VoidCallback onSearchTap;
  const _SearchSection({required this.onSearchTap});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text(
          "Bạn muốn tìm phòng?",
          style: TextStyle(
            color: Colors.white,
            fontSize: 30,
            fontWeight: FontWeight.bold,
            shadows: [
              Shadow(
                offset: Offset(2.0, 2.0),
                blurRadius: 5.0,
                color: Colors.black45,
              )
            ],
          ),
        ),
        const SizedBox(height: 30),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 40),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(50),
            color: Colors.white,
          ),
          child: TextField(
            decoration: const InputDecoration(
              border: InputBorder.none,
              prefixIcon: Icon(Icons.search, color: Colors.grey),
              hintStyle: TextStyle(color: Colors.grey, fontSize: 13),
              hintText: "Nhập số phòng bạn muốn tìm (vd: 1,2,...)",
            ),
            readOnly: true, // TextField chỉ để trigger onTap
            onTap: onSearchTap,
          ),
        ),
      ],
    );
  }
}
