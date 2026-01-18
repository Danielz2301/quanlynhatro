import 'package:quanlychungcu/User/components/circular.dart';
import 'package:quanlychungcu/User/page/notification/item_page_notification.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class NotificationsUserPage extends StatefulWidget {
  const NotificationsUserPage({super.key});

  @override
  State<NotificationsUserPage> createState() => _NotificationsUserPageState();
}

class _NotificationsUserPageState extends State<NotificationsUserPage> {
  // Tối ưu 1: Sử dụng FutureBuilder để lấy email an toàn
  late final Future<String?> _userEmailFuture;

  @override
  void initState() {
    super.initState();
    _userEmailFuture = Future.value(FirebaseAuth.instance.currentUser?.email);
  }

  // Tối ưu 3: Bỏ setState không cần thiết
  void _onNotificationTapped(String notificationId, String userEmail) {
    FirebaseFirestore.instance
        .collection('Users')
        .doc(userEmail)
        .collection('Notifications')
        .doc(notificationId)
        .update({'Status': true});
    // Không cần Navigator.pop() ở đây, item sẽ tự cập nhật
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Thông báo"),
      ),
      body: FutureBuilder<String?>(
        future: _userEmailFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: LottieLoadingIndicator());
          }
          if (snapshot.hasError || !snapshot.hasData || snapshot.data == null) {
            return const Center(child: Text("Không thể tải thông báo. Vui lòng đăng nhập lại."));
          }

          final userEmail = snapshot.data!;

          // Tối ưu 2: Truy vấn vào sub-collection của người dùng
          return StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('Users')
                .doc(userEmail)
                .collection('Notifications')
                .orderBy('Timestamp', descending: true) // Sắp xếp cho thông báo mới nhất lên đầu
                .snapshots(),
            builder: (context, streamSnapshot) {
              if (streamSnapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: LottieLoadingIndicator());
              }
              if (streamSnapshot.hasError) {
                return Center(child: Text('Lỗi: ${streamSnapshot.error}'));
              }
              if (!streamSnapshot.hasData || streamSnapshot.data!.docs.isEmpty) {
                return const Center(child: Text("Bạn không có thông báo nào."));
              }

              final notifications = streamSnapshot.data!.docs;

              return ListView.builder(
                itemCount: notifications.length,
                itemBuilder: (context, index) {
                  final notification = notifications[index];
                  final data = notification.data() as Map<String, dynamic>;

                  return itemPageNotification(
                    key: ValueKey(notification.id),
                    onTap: () => _onNotificationTapped(notification.id, userEmail),
                    title: data['Title'] ?? 'Không có tiêu đề',
                    content: data['Content'] ?? 'Không có nội dung',
                    status: data['Status'] ?? false,
                    userEmail: data['UserEmail'] ?? '',
                    timeStamp: data['Timestamp'] ?? Timestamp.now(),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
