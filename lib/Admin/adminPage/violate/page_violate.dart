import 'package:quanlychungcu/Admin/adminPage/violate/item_violate.dart';
import 'package:quanlychungcu/User/components/circular.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class ViolatePage extends StatefulWidget {
  const ViolatePage({super.key});

  @override
  State<ViolatePage> createState() => _ViolatePageState();
}

class _ViolatePageState extends State<ViolatePage> {
  // Tối ưu 1: Sử dụng FutureBuilder để lấy dữ liệu ban đầu một cách an toàn
  late Future<String?> _adminCodeFuture;

  @override
  void initState() {
    super.initState();
    _adminCodeFuture = _fetchAdminCode();
  }

  Future<String?> _fetchAdminCode() async {
    try {
      final email = FirebaseAuth.instance.currentUser?.email;
      if (email == null) {
        throw Exception("Không tìm thấy người dùng đang đăng nhập.");
      }
      final userDoc = await FirebaseFirestore.instance.collection('Users').doc(email).get();
      if (userDoc.exists) {
        return userDoc.data()?['CODE'] as String?;
      } else {
        throw Exception("Tài liệu người dùng không tồn tại.");
      }
    } catch (e) {
      // Ném lại lỗi để FutureBuilder có thể bắt và hiển thị
      throw Exception("Lỗi khi lấy mã quản trị: $e");
    }
  }

  // Tối ưu 2: Thêm logic cập nhật trạng thái
  Future<void> _toggleStatus(String docId, bool currentStatus) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Xác nhận thay đổi"),
        content: Text(currentStatus ? "Đánh dấu là 'Chưa xử lý'?" : "Đánh dấu là 'Đã xử lý'?"),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text("Hủy")),
          TextButton(onPressed: () => Navigator.of(context).pop(true), child: Text("Xác nhận", style: TextStyle(color: currentStatus ? Colors.red : Colors.green))),
        ],
      ),
    );
    
    if (confirmed != true) return;

    try {
      await FirebaseFirestore.instance.collection('Violate').doc(docId).update({'StatusHandle': !currentStatus});
      if(mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Cập nhật trạng thái thành công!"), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      if(mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Lỗi khi cập nhật: $e"), backgroundColor: Colors.red),
        );
      }
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Danh sách vi phạm nội quy',
            style: TextStyle(
                fontSize: 20, fontFamily: "Urbanist", color: Colors.black, fontWeight: FontWeight.bold)),
      ),
      body: FutureBuilder<String?>(
        future: _adminCodeFuture,
        builder: (context, snapshot) {
          // Trạng thái đang tải
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: LottieLoadingIndicator());
          }
          // Trạng thái có lỗi
          if (snapshot.hasError || !snapshot.hasData || snapshot.data == null) {
            return Center(child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text('Lỗi: ${snapshot.error ?? "Không thể lấy mã tòa nhà."}', textAlign: TextAlign.center),
            ));
          }

          // Khi đã có dữ liệu `code` an toàn
          final adminCode = snapshot.data!;

          return StreamBuilder<QuerySnapshot>(
            // Tối ưu 3: Sắp xếp cho vi phạm mới nhất lên đầu
            stream: FirebaseFirestore.instance
                .collection('Violate')
                .where('CODE', isEqualTo: adminCode)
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
                return const Center(child: Text("Hiện không có biên bản vi phạm nào."));
              }

              final violations = streamSnapshot.data!.docs;

              return ListView.builder(
                padding: const EdgeInsets.only(bottom: 80),
                itemCount: violations.length,
                itemBuilder: (context, index) {
                  final doc = violations[index];
                  final data = doc.data() as Map<String, dynamic>;

                  final finedAmount = data.containsKey('Fined') ? data['Fined'] : (data.containsKey('Money') ? data['Money'] : 0);

                  return ItemPageViolate(
                    onTap: () => _toggleStatus(doc.id, data['StatusHandle'] ?? false),
                    content: data['Content'] ?? 'Không có nội dung',
                    fined: (finedAmount ?? 0).toString(),
                    status: data['StatusHandle'] ?? false,
                    timeStamp: data['TimeStamp'] ?? Timestamp.now(),
                    title: data['Title'] ?? 'Không có tiêu đề',
                    userEmail: data['Email'] ?? 'N/A',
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
