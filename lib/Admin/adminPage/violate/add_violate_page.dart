import 'package:quanlychungcu/User/components/button.dart';
import 'package:quanlychungcu/User/components/number_textform.dart';
import 'package:quanlychungcu/User/components/required_textformf.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AddViolatePage extends StatefulWidget {
  final String violateCODE;
  final String violateEmail;
  const AddViolatePage({
    super.key,
    required this.violateCODE,
    required this.violateEmail,
  });

  @override
  State<AddViolatePage> createState() => _AddViolatePageState();
}

class _AddViolatePageState extends State<AddViolatePage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  final _finedController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    _finedController.dispose();
    super.dispose();
  }

  // Tối ưu 1: Sử dụng Transaction để đảm bảo toàn vẹn dữ liệu
  Future<void> _addViolate() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    try {
      final String title = _titleController.text.trim();
      final int? fineAmount = int.tryParse(_finedController.text.trim());

      await FirebaseFirestore.instance.runTransaction((transaction) async {
        // Bắt đầu transaction
        final userDocRef = FirebaseFirestore.instance.collection('Users').doc(widget.violateEmail);
        final userDoc = await transaction.get(userDocRef);

        if (!userDoc.exists) throw Exception('Người dùng không tồn tại.');
        
        final userData = userDoc.data()!;

        // 1. Tạo bản ghi vi phạm trong /Violate
        final newViolationRef = FirebaseFirestore.instance.collection('Violate').doc();
        transaction.set(newViolationRef, {
          'Title': title,
          'Content': _contentController.text.trim(),
          'Fined': fineAmount ?? 0,
          'CODE': widget.violateCODE,
          'Email': widget.violateEmail,
          'StatusHandle': false,
          'TimeStamp': FieldValue.serverTimestamp(),
        });

        // 2. Gửi thông báo cho người dùng
        final notificationRef = userDocRef.collection('Notifications').doc();
        transaction.set(notificationRef, {
          'Title': 'Bạn đã nhận một biên bản vi phạm',
          'Content': title,
          'UserEmail': widget.violateEmail,
          'Status': false,
          'Timestamp': FieldValue.serverTimestamp(),
        });

        // 3. Nếu có phạt tiền, tạo hóa đơn
        if (fineAmount != null && fineAmount > 0) {
          final idBuilding = userData['idApartmentBuilding'] as String?;
          if (idBuilding == null || idBuilding.isEmpty) throw Exception('Người dùng chưa được gán vào tòa nhà.');
          
          final apartmentName = userData['idApartmentName'] ?? 0;

          // Tối ưu 2: Logic tìm hoặc tạo dịch vụ/tháng một cách an toàn
          final serviceRef = FirebaseFirestore.instance.collection('ApartmentBuilding').doc(idBuilding).collection('ServiceAll');
          final serviceQuery = await serviceRef.where('ServiceName', isEqualTo: 'Phí Vi Phạm').limit(1).get();

          String violationServiceId;
          if (serviceQuery.docs.isEmpty) {
            final newServiceDoc = serviceRef.doc();
            transaction.set(newServiceDoc, {'ServiceName': 'Phí Vi Phạm', 'TimeStamp': FieldValue.serverTimestamp()});
            violationServiceId = newServiceDoc.id;
          } else {
            violationServiceId = serviceQuery.docs.first.id;
          }
          
          final now = DateTime.now();
          final monthRef = serviceRef.doc(violationServiceId).collection('Month').doc('${now.year}-${now.month}');
          final monthDoc = await transaction.get(monthRef);

          if (!monthDoc.exists) {
             transaction.set(monthRef, {'Year': now.year, 'Month': now.month}, SetOptions(merge: true));
          }

          final newInvoiceRef = monthRef.collection('Room').doc();
          transaction.set(newInvoiceRef, {
            'ApartmentName': apartmentName,
            'TenantEmail': widget.violateEmail,
            'Money': fineAmount.toString(),
            'Status': false,
            'TimeStamp': FieldValue.serverTimestamp(),
            'Title': 'Phạt vi phạm: $title',
            'violationId': newViolationRef.id, // Liên kết tới biên bản vi phạm
          });
        }
      }); // Kết thúc transaction

      if(mounted) Navigator.of(context).pop();

    } catch (e) {
      if(mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Lỗi: $e")));
    } finally {
      if(mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      // Tối ưu 3: Sử dụng AppBar chuẩn
      appBar: AppBar(
        backgroundColor: Colors.white, elevation: 0, foregroundColor: Colors.black,
        title: const Text("Lập Biên Bản Vi Phạm", style: TextStyle(fontFamily: "Urbanist", fontWeight: FontWeight.bold)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 25.0, vertical: 10.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
             RichText(
                text: TextSpan(
                  style: const TextStyle(fontSize: 24.0, color: Colors.black, fontWeight: FontWeight.bold, fontFamily: "Urbanist"),
                  children: <TextSpan>[
                    const TextSpan(text: "Người thuê: "),
                    TextSpan(text: widget.violateEmail, style: const TextStyle(color: Colors.red)),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              // Tối ưu 3: Tách form ra widget riêng
              _ViolateForm(
                formKey: _formKey,
                titleController: _titleController,
                contentController: _contentController,
                finedController: _finedController,
                isSubmitting: _isSubmitting,
                onSubmit: _addViolate,
              ),
          ],
        ),
      ),
    );
  }
}

// Tối ưu 3: Widget cho form
class _ViolateForm extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController titleController, contentController, finedController;
  final bool isSubmitting;
  final VoidCallback onSubmit;

  const _ViolateForm({
    required this.formKey, required this.titleController, required this.contentController, 
    required this.finedController, required this.isSubmitting, required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: Column(
        children: [
          RequiredTextForm(controller: titleController, hintText: "Tiêu đề (vd: Xả rác bừa bãi)", icon: const Icon(Icons.label_outline), obscureText: false),
          const SizedBox(height: 20),
          RequiredTextForm(controller: contentController, hintText: "Nội dung chi tiết", icon: const Icon(Icons.article_outlined), obscureText: false, maxLines: 4),
          const SizedBox(height: 20),
          NumberTextForm(controller: finedController, hintText: "Số tiền phạt (để trống nếu không phạt tiền)", icon: const Icon(Icons.money_off_outlined)),
          const SizedBox(height: 30),
          isSubmitting
            ? const Center(child: CircularProgressIndicator())
            : GestureDetector(
                onTap: onSubmit,
                child: const MyButton(text: "Lập Biên Bản", color: Colors.black, colorText: Colors.white),
            ),
        ],
      ),
    );
  }
}
