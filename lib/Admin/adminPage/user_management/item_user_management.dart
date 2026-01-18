import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class ItemUserManagement extends StatefulWidget {
  final String email;
  final String name;
  final String sex;
  final String phone;
  final String role;
  final String address;
  final String CCCD;
  final String CODE;

  const ItemUserManagement({
    super.key,
    required this.email,
    required this.name,
    required this.sex,
    required this.phone,
    required this.address,
    required this.CCCD,
    required this.role,
    required this.CODE,
  });

  @override
  State<ItemUserManagement> createState() => _ItemUserManagementState();
}

class _ItemUserManagementState extends State<ItemUserManagement> {
  void _blockAccount() {
    final String newRole = widget.role == "3" ? "2" : "3";
    FirebaseFirestore.instance
        .collection('Users')
        .doc(widget.email)
        .update({'role': newRole});
  }

  void _violate() {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text("Chọn nội quy vi phạm"),
          content: FutureBuilder<QuerySnapshot>(
            future: FirebaseFirestore.instance
                .collection('Rules')
                .doc(widget.CODE)
                .collection('Rule')
                .get(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError || !snapshot.hasData || snapshot.data!.docs.isEmpty) {
                return const Text("Chưa có nội quy nào được tạo cho tòa nhà này.");
              }

              return SizedBox(
                width: double.maxFinite,
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: snapshot.data!.docs.length,
                  itemBuilder: (context, index) {
                    final rule = snapshot.data!.docs[index];
                    return ListTile(
                      title: Text(rule['Content'] ?? 'Không có nội dung'),
                      subtitle: Text("Phạt: ${rule['Fined'] ?? 0} VNĐ"),
                      onTap: () {
                        Navigator.of(dialogContext).pop();
                        _createViolationInvoice(rule);
                      },
                    );
                  },
                ),
              );
            },
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: const Text("Hủy"))
          ],
        );
      },
    );
  }

  // FIX: Sửa lại logic transaction, đảm bảo đọc trước, ghi sau
  Future<void> _createViolationInvoice(DocumentSnapshot ruleDoc) async {
    if (!mounted) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final tenantQuery = await FirebaseFirestore.instance
          .collectionGroup('Tenant')
          .where('Email', isEqualTo: widget.email)
          .limit(1)
          .get();

      if (!mounted) return;

      if (tenantQuery.docs.isEmpty) {
        throw Exception("Không tìm thấy phòng của người thuê này.");
      }

      final apartmentRef = tenantQuery.docs.first.reference.parent.parent!;
      final apartmentBuildingId = apartmentRef.parent.parent!.parent.parent!.id;
      final serviceCollectionRef = FirebaseFirestore.instance
          .collection('ApartmentBuilding')
          .doc(apartmentBuildingId)
          .collection('ServiceAll');

      final serviceQuery = await serviceCollectionRef
          .where('ServiceName', isEqualTo: 'Phí Vi Phạm')
          .limit(1)
          .get();

      if (!mounted) return;

      await FirebaseFirestore.instance.runTransaction((transaction) async {
        // --- BẮT ĐẦU VÙNG ĐỌC DỮ LIỆU ---
        final apartmentDoc = await transaction.get(apartmentRef);

        String violationServiceId = serviceQuery.docs.isEmpty
            ? serviceCollectionRef.doc().id
            : serviceQuery.docs.first.id;

        final now = DateTime.now();
        final currentMonthId = "${now.year}-${now.month.toString().padLeft(2, '0')}";
        final monthDocRef = serviceCollectionRef
            .doc(violationServiceId)
            .collection('Month')
            .doc(currentMonthId);

        final monthDoc = await transaction.get(monthDocRef);
        // --- KẾT THÚC VÙNG ĐỌC DỮ LIỆU ---


        // --- BẮT ĐẦU VÙNG GHI DỮ LIỆU ---
        final ruleData = ruleDoc.data() as Map<String, dynamic>;
        final money = ruleData['Fined'];
        final title = ruleData['Content'];
        final apartmentName = apartmentDoc.data()?['ApartmentName'];

        if (serviceQuery.docs.isEmpty) {
          final newServiceDocRef = serviceCollectionRef.doc(violationServiceId);
          transaction.set(newServiceDocRef,
              {'ServiceName': 'Phí Vi Phạm', 'TimeStamp': Timestamp.now()});
        }

        if (!monthDoc.exists) {
          transaction.set(monthDocRef,
              {'Month': now.month, 'Year': now.year, 'TimeStamp': Timestamp.now()});
        }

        final newViolationRef = FirebaseFirestore.instance.collection('Violate').doc();
        transaction.set(newViolationRef, {
          'CODE': widget.CODE,
          'Email': widget.email,
          'Title': title,
          'Content': 'Vi phạm nội quy: $title',
          'Fined': money,
          'StatusHandle': false,
          'TimeStamp': Timestamp.now(),
        });

        final newRoomBillRef = monthDocRef.collection('Room').doc();
        transaction.set(newRoomBillRef, {
          'ApartmentName': apartmentName,
          'TenantEmail': widget.email,
          'Money': money.toString(),
          'Status': false,
          'TimeStamp': Timestamp.now(),
          'violationId': newViolationRef.id,
          'Note': title,
        });
        // --- KẾT THÚC VÙNG GHI DỮ LIỆU ---
      });

      if (!mounted) return;
      Navigator.of(context).pop(); // Đóng loading
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text("Đã tạo phí vi phạm thành công!"),
        backgroundColor: Colors.green,
      ));
    } catch (e) {
      if (!mounted) return;
      Navigator.of(context).pop(); // Đóng loading
      _showErrorDialog(e.toString());
    }
  }

  void _showErrorDialog(String message) {
    if (!mounted) return;
    showDialog(
        context: context,
        builder: (dialogContext) => AlertDialog(
            title: const Text("Đã có lỗi xảy ra"),
            content: Text(message.replaceFirst("Exception: ", "")),
            actions: [
              TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: const Text("OK"))
            ]));
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      margin: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.0),
        boxShadow: [
          BoxShadow(
              color: Colors.grey.withOpacity(0.15),
              spreadRadius: 1,
              blurRadius: 5,
              offset: const Offset(0, 2))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          const Divider(height: 24, thickness: 0.5),
          _buildInfoRow(Icons.email_outlined, 'Email: ${widget.email}'),
          _buildInfoRow(Icons.transgender_outlined, 'Giới tính: ${widget.sex}'),
          _buildInfoRow(Icons.phone_outlined, 'SĐT: ${widget.phone}'),
          _buildInfoRow(Icons.location_on_outlined, 'Địa chỉ: ${widget.address}'),
          _buildInfoRow(Icons.badge_outlined, 'CCCD: ${widget.CCCD}'),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(widget.name,
            style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: widget.role == "2"
                    ? Colors.green.shade700
                    : Colors.red.shade700)),
        Row(
          children: [
            ElevatedButton(
              onPressed: _blockAccount,
              style: ElevatedButton.styleFrom(
                backgroundColor: widget.role == "2" ? Colors.red : Colors.green,
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                textStyle: const TextStyle(
                    fontSize: 12, fontWeight: FontWeight.bold),
              ),
              child: Text(widget.role == "2" ? "Khóa" : "Mở Khóa"),
            ),
            const SizedBox(width: 8),
            ElevatedButton(
              onPressed: _violate,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange.shade700,
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                textStyle: const TextStyle(
                    fontSize: 12, fontWeight: FontWeight.bold),
              ),
              child: const Text("Vi Phạm"),
            ),
          ],
        )
      ],
    );
  }

  Widget _buildInfoRow(IconData icon, String text) {
    final style = TextStyle(fontSize: 14, color: Colors.grey[700]);
    return Padding(
      padding: const EdgeInsets.only(top: 6.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: Colors.grey[600]),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: style)),
        ],
      ),
    );
  }
}
