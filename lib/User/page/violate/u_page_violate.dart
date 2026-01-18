import 'package:quanlychungcu/Admin/adminPage/violate/item_violate.dart';
import 'package:quanlychungcu/User/components/circular.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

// Tối ưu 1: Chuyển sang StatelessWidget
class User_ViolatePage extends StatelessWidget {
  const User_ViolatePage({super.key});

  // Tối ưu 2: Sử dụng Future để lấy email người dùng một cách an toàn
  Future<String?> _fetchUserEmail() async {
    return FirebaseAuth.instance.currentUser?.email;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Lịch sử vi phạm",
            style: TextStyle(
                fontSize: 20, fontFamily: "Urbanist", color: Colors.black, fontWeight: FontWeight.bold)),
      ),
      body: FutureBuilder<String?>(
        future: _fetchUserEmail(),
        builder: (context, userSnapshot) {
          if (userSnapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: LottieLoadingIndicator());
          }
          if (userSnapshot.hasError || !userSnapshot.hasData || userSnapshot.data == null) {
            return const Center(child: Text("Không thể tải dữ liệu. Vui lòng đăng nhập lại."));
          }

          final userEmail = userSnapshot.data!;

          // Tối ưu 3: Sắp xếp cho vi phạm mới nhất lên đầu
          return StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('Violate')
                .where('Email', isEqualTo: userEmail)
                .orderBy('TimeStamp', descending: true)
                .snapshots(),
            builder: (context, streamSnapshot) {
              if (streamSnapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: LottieLoadingIndicator());
              }
              if (streamSnapshot.hasError) {
                return Center(child: Text('Lỗi: ${streamSnapshot.error}'));
              }
              if (!streamSnapshot.hasData || streamSnapshot.data!.docs.isEmpty) {
                return const Center(child: Text("Chúc mừng! Bạn không có vi phạm nào."));
              }
              
              final violations = streamSnapshot.data!.docs;

              return ListView.builder(
                padding: const EdgeInsets.only(top: 8.0, bottom: 16.0),
                itemCount: violations.length,
                itemBuilder: (context, index) {
                  final doc = violations[index];
                  final data = doc.data() as Map<String, dynamic>;

                  final finedAmount = data.containsKey('Fined') ? data['Fined'] : (data.containsKey('Money') ? data['Money'] : 0);

                  // Đối với người dùng, không có hành động onTap
                  return ItemPageViolate(
                    title: data['Title'] ?? 'Không có tiêu đề',
                    content: data['Content'] ?? 'Không có nội dung',
                    fined: (finedAmount ?? 0).toString(),
                    status: data['StatusHandle'] ?? false,
                    timeStamp: data['TimeStamp'] ?? Timestamp.now(),
                    userEmail: data['Email'] ?? '',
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
