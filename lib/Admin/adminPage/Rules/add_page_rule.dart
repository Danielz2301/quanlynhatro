import 'package:quanlychungcu/User/components/button.dart';
import 'package:quanlychungcu/User/components/number_textform.dart';
import 'package:quanlychungcu/User/components/required_textformf.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AddRulesPage extends StatefulWidget {
  final String cODE;
  const AddRulesPage({super.key, required this.cODE});

  @override
  State<AddRulesPage> createState() => _AddRulesPageState();
}

class _AddRulesPageState extends State<AddRulesPage> {
  final _formKey = GlobalKey<FormState>();
  final _contentController = TextEditingController();
  final _finedController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _contentController.dispose();
    _finedController.dispose();
    super.dispose();
  }

  // SỬA LỖI: Sử dụng Transaction với 'counter' để thêm nội quy an toàn
  Future<void> _addRuleWithTransaction() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    // Tham chiếu đến tài liệu cha, nơi sẽ chứa bộ đếm
    final buildingRuleRef = FirebaseFirestore.instance.collection('Rules').doc(widget.cODE);

    try {
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        // 1. Đọc tài liệu cha để lấy bộ đếm hiện tại
        final doc = await transaction.get(buildingRuleRef);
        final currentCount = doc.data()?['ruleCount'] as int? ?? 0;
        final newRuleNumber = currentCount + 1;

        // 2. Chuẩn bị tài liệu nội quy mới trong sub-collection 'Rule'
        final newRuleRef = buildingRuleRef.collection('Rule').doc();

        // 3. Ghi tài liệu nội quy mới với số thứ tự chính xác
        transaction.set(newRuleRef, {
          'Content': _contentController.text.trim(),
          'Fined': int.tryParse(_finedController.text.trim()) ?? 0,
          'CODE': widget.cODE,
          'TimeStamp': FieldValue.serverTimestamp(),
          'Number': newRuleNumber,
        });

        // 4. Cập nhật lại bộ đếm trong tài liệu cha
        // set với merge:true sẽ tạo tài liệu nếu chưa có, hoặc cập nhật nếu đã có
        transaction.set(buildingRuleRef, {'ruleCount': newRuleNumber}, SetOptions(merge: true));
      });
      
      _sendNotificationToAllUsers();

      if(mounted) Navigator.pop(context);

    } catch (e) {
      if(mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Lỗi: $e")));
    } finally {
      if(mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _sendNotificationToAllUsers() async {
    final usersSnapshot = await FirebaseFirestore.instance
        .collection('Users')
        .where('CODE', isEqualTo: widget.cODE)
        .get();
    
    WriteBatch batch = FirebaseFirestore.instance.batch();
    
    for (var doc in usersSnapshot.docs) {
      final notificationRef = doc.reference.collection('Notifications').doc();
          
      batch.set(notificationRef, {
        'Title': 'Nội quy mới đã được thêm',
        'Content': _contentController.text.trim(),
        'UserEmail': doc['email'],
        'Status': false,
        'Timestamp': FieldValue.serverTimestamp(),
      });
    }
    await batch.commit();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black,
        title: const Text("Thêm Nội Quy Mới", style: TextStyle(fontFamily: "Urbanist", fontWeight: FontWeight.bold)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 25.0, vertical: 20.0),
        child: _RuleForm(
          formKey: _formKey,
          contentController: _contentController,
          finedController: _finedController,
          isSubmitting: _isSubmitting,
          onSubmit: _addRuleWithTransaction,
        ),
      ),
    );
  }
}

class _RuleForm extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController contentController;
  final TextEditingController finedController;
  final bool isSubmitting;
  final VoidCallback onSubmit;

  const _RuleForm({
    required this.formKey,
    required this.contentController,
    required this.finedController,
    required this.isSubmitting,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: Column(
        children: [
          RequiredTextForm(
            controller: contentController,
            hintText: "Nội dung nội quy (vd: Xả rác bừa bãi)",
            icon: const Icon(Icons.edit_note_outlined),
            obscureText: false,
            maxLines: 5,
          ),
          const SizedBox(height: 25),
          NumberTextForm(
            controller: finedController,
            hintText: "Hình phạt (vd: 100000)",
            icon: const Icon(Icons.money_off_csred_outlined),
          ),
          const SizedBox(height: 40),
          isSubmitting
              ? const Center(child: CircularProgressIndicator())
              : GestureDetector(
                  onTap: onSubmit,
                  child: const MyButton(
                    text: "Thêm Nội Quy",
                    color: Colors.black,
                    colorText: Colors.white,
                  ),
                ),
        ],
      ),
    );
  }
}
