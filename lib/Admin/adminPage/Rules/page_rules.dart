import 'package:quanlychungcu/Admin/adminPage/Rules/add_page_rule.dart';
import 'package:quanlychungcu/Admin/adminPage/Rules/item_rules.dart';
import 'package:quanlychungcu/User/components/circular.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class RulesPage extends StatefulWidget {
  const RulesPage({super.key});

  @override
  State<RulesPage> createState() => _RulesPageState();
}

class _RulesPageState extends State<RulesPage> {
  // Tối ưu 1: Sử dụng FutureBuilder để lấy dữ liệu ban đầu
  late Future<Map<String, String>> _userDataFuture;

  @override
  void initState() {
    super.initState();
    _userDataFuture = _fetchUserData();
  }

  // Hàm lấy cả code và role, trả về một Future
  Future<Map<String, String>> _fetchUserData() async {
    final email = FirebaseAuth.instance.currentUser?.email;
    if (email == null) {
      throw Exception('Không tìm thấy thông tin người dùng.');
    }
    try {
      DocumentSnapshot userDoc = await FirebaseFirestore.instance.collection('Users').doc(email).get();
      if (userDoc.exists) {
        return {
          'code': userDoc['CODE'] as String,
          'role': userDoc['role'] as String,
        };
      } else {
        throw Exception('Tài liệu người dùng không tồn tại.');
      }
    } catch (e) {
      throw Exception('Lỗi khi lấy dữ liệu: $e');
    }
  }

  // Hàm xóa nội quy
  void _deleteRule(String ruleId, String code) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Xóa nội quy"),
        content: const Text("Bạn có chắc chắn muốn xóa nội quy này?"),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text("Hủy")),
          TextButton(onPressed: () => Navigator.of(context).pop(true), child: const Text("Xóa", style: TextStyle(color: Colors.red))),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await FirebaseFirestore.instance.collection('Rules').doc(code).collection('Rule').doc(ruleId).delete();
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Xóa nội quy thành công!'), backgroundColor: Colors.green));
      } catch (e) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Lỗi khi xóa nội quy: $e'), backgroundColor: Colors.red));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Nội Quy",
            style: TextStyle(
                fontSize: 30, fontFamily: "Urbanist", color: Colors.black, fontWeight: FontWeight.bold)),
      ),
      // Tối ưu 1: Sử dụng FutureBuilder
      body: FutureBuilder<Map<String, String>>(
        future: _userDataFuture,
        builder: (context, snapshot) {
          // Trạng thái đang tải
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: LottieLoadingIndicator());
          }
          // Trạng thái có lỗi
          if (snapshot.hasError) {
            return Center(child: Text('Lỗi: ${snapshot.error}'));
          }
          // Trạng thái không có dữ liệu (trường hợp hiếm)
          if (!snapshot.hasData) {
            return const Center(child: Text('Không tìm thấy dữ liệu người dùng.'));
          }

          // Khi đã có dữ liệu, lấy code và role một cách an toàn
          final userData = snapshot.data!;
          final code = userData['code']!;
          final role = userData['role']!;

          return Column(
            children: [
              Expanded(
                child: StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance.collection('Rules').doc(code).collection('Rule').snapshots(),
                  builder: (context, streamSnapshot) {
                    if (streamSnapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: LottieLoadingIndicator());
                    }
                    if (streamSnapshot.hasError) {
                      return Center(child: Text('Lỗi: ${streamSnapshot.error}'));
                    }
                    if (!streamSnapshot.hasData || streamSnapshot.data!.docs.isEmpty) {
                      return const Center(child: Text("Chưa có nội quy nào."));
                    }

                    final rules = streamSnapshot.data!.docs;
                    return ListView.builder(
                      itemCount: rules.length,
                      itemBuilder: (context, index) {
                        final rule = rules[index];
                        return ItemPageRules(
                          onTap: () => _deleteRule(rule.id, code),
                          content: rule['Content'] as String? ?? '',
                          fined: (rule['Fined'] ?? 0).toString(),
                          timeStamp: rule['TimeStamp'] as Timestamp? ?? Timestamp.now(),
                          code: rule['CODE'] as String? ?? '',
                          number: (rule['Number'] ?? 0).toString(),
                          role: role, // Truyền role đã lấy được
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
      // Nút FAB được xây dựng trong FutureBuilder để đảm bảo có dữ liệu
      floatingActionButton: FutureBuilder<Map<String, String>>(
        future: _userDataFuture,
        builder: (context, snapshot) {
          if (snapshot.hasData && snapshot.data!['role'] == "1") {
            final code = snapshot.data!['code']!;
            return FloatingActionButton(
              backgroundColor: Colors.greenAccent,
              onPressed: () {
                Navigator.push(
                    context, MaterialPageRoute(builder: (_) => AddRulesPage(cODE: code)));
              },
              child: const Icon(Icons.post_add),
            );
          }
          return const SizedBox.shrink(); // Ẩn nút nếu không phải admin hoặc chưa có dữ liệu
        },
      ),
    );
  }
}
