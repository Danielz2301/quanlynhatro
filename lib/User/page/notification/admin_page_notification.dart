import 'package:quanlychungcu/User/components/circular.dart';
import 'package:quanlychungcu/User/page/notification/item_page_notification.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

// Tối ưu 2: Chuyển sang StatelessWidget
class NotificationsAdminPage extends StatelessWidget {
  const NotificationsAdminPage({super.key});

  // Tối ưu 1: Lấy email an toàn bằng Future
  Future<String?> _fetchAdminEmail() async {
    return FirebaseAuth.instance.currentUser?.email;
  }

  void _onNotificationTapped(String notificationId, String userEmail) {
    FirebaseFirestore.instance
        .collection('Users')
        .doc(userEmail)
        .collection('Notifications')
        .doc(notificationId)
        .update({'Status': true});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Thông báo"),
      ),
      body: FutureBuilder<String?>(
        future: _fetchAdminEmail(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: LottieLoadingIndicator());
          }
          if (snapshot.hasError || !snapshot.hasData || snapshot.data == null) {
            return const Center(child: Text("Không thể tải thông báo. Vui lòng đăng nhập lại."));
          }

          final adminEmail = snapshot.data!;

          return StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('Users')
                .doc(adminEmail)
                .collection('Notifications')
                .orderBy('Timestamp', descending: true)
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
                physics: const BouncingScrollPhysics(),
                itemBuilder: (context, index) {
                  final doc = notifications[index];
                  final data = doc.data() as Map<String, dynamic>;

                  return itemPageNotification(
                    key: ValueKey(doc.id),
                    onTap: () => _onNotificationTapped(doc.id, adminEmail),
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
