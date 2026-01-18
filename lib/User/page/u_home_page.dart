import 'package:quanlychungcu/User/page/drawer/my_drawer.dart';
import 'package:quanlychungcu/User/page/notification/user_page_notification.dart';
import 'package:quanlychungcu/User/page/room_service/u_room_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

class User_HomePage extends StatefulWidget {
  const User_HomePage({super.key});

  @override
  State<User_HomePage> createState() => _User_HomePageState();
}

class _User_HomePageState extends State<User_HomePage> {
  String? _userEmail;
  String? _userName;

  @override
  void initState() {
    super.initState();
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser != null) {
      _userEmail = currentUser.email;
      _userName = currentUser.displayName ?? _userEmail?.split('@')[0];
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const _HelpDialogButton(),
            Text(_userName ?? 'User'),
          ],
        ),
        actions: [
          if (_userEmail != null) 
            _NotificationIcon(userEmail: _userEmail!)
        ],
      ),
      // SỬA LỖI: Bỏ const vì UserMainScreen là StatefulWidget
      body: const UserMainScreen(), 
      drawer: const MyDrawer(),
    );
  }
}

class _NotificationIcon extends StatelessWidget {
  final String userEmail;
  const _NotificationIcon({required this.userEmail});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('Users').doc(userEmail)
          .collection('Notifications')
          .where('Status', isEqualTo: false)
          .snapshots(),
      builder: (context, snapshot) {
        final hasUnread = snapshot.hasData && snapshot.data!.docs.isNotEmpty;
        final lottieAsset = hasUnread
            ? 'assets/animation/notification_dynamic.json'
            : 'assets/animation/notification_static.json';

        return GestureDetector(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const NotificationsUserPage()),
          ),
          child: SizedBox(
            width: 60,
            height: 60,
            child: Lottie.asset(lottieAsset, fit: BoxFit.contain),
          ),
        );
      },
    );
  }
}

class _HelpDialogButton extends StatelessWidget {
  const _HelpDialogButton();

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: () {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text("Cách sử dụng ứng dụng"),
            content: RichText(
              text: const TextSpan(
                style: TextStyle(color: Colors.black, fontSize: 16, height: 1.5),
                children: [
                  TextSpan(text: "- Nếu bạn chưa thấy "),
                  TextSpan(text: "Phòng của mình", style: TextStyle(fontWeight: FontWeight.bold)),
                  TextSpan(text: ", hãy báo cho quản lý."),
                  TextSpan(text: "\n\n- Nếu bạn chưa thấy các "),
                  TextSpan(text: "Dịch vụ hàng tháng", style: TextStyle(fontWeight: FontWeight.bold)),
                  TextSpan(text: " (tiền rác, tiền nước,...), hãy báo cho quản lý."),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Đã hiểu"),
              ),
            ],
          ),
        );
      },
      icon: const Icon(Icons.help_outline, color: Colors.grey),
    );
  }
}
