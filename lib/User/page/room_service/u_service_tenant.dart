import 'package:quanlychungcu/User/components/circular.dart';
import 'package:quanlychungcu/User/components/u_con_room_tenant.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

// Tối ưu: Đổi tên và chuyển sang StatelessWidget
class UserInvoiceDetails extends StatelessWidget {
  final String idApartmentBuilding;
  final String idServiceAll;
  final String idServiceMonth;
  final String idServiceName;
  final int idApartmentName;
  final String userEmail; // Tối ưu: Nhận email từ widget cha
  final int month;
  final int year;

  const UserInvoiceDetails({
    super.key,
    required this.idApartmentBuilding,
    required this.idServiceAll,
    required this.idServiceName,
    required this.idServiceMonth,
    required this.idApartmentName,
    required this.userEmail,
    required this.month,
    required this.year,
  });

  @override
  Widget build(BuildContext context) {
    // Tối ưu: Tạo stream trực tiếp trong build
    final Stream<QuerySnapshot> invoiceStream = FirebaseFirestore.instance
        .collection("ApartmentBuilding").doc(idApartmentBuilding)
        .collection("ServiceAll").doc(idServiceAll)
        .collection('Month').doc(idServiceMonth)
        .collection('Room')
        .where('TenantEmail', isEqualTo: userEmail) // Query dựa trên email đã được truyền vào
        .limit(1) // Mỗi người dùng chỉ có 1 hóa đơn cho 1 dịch vụ trong 1 tháng
        .snapshots();

    return StreamBuilder<QuerySnapshot>(
      stream: invoiceStream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: LottieLoadingIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Lỗi: ${snapshot.error}'));
        }
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Center(child: Text('Bạn không có hóa đơn cho tháng này.'));
        }

        // Vì đã limit(1), chúng ta chỉ cần lấy phần tử đầu tiên
        final doc = snapshot.data!.docs.first;
        final data = doc.data() as Map<String, dynamic>;

        return TenantBillCard(
          idApartmentName: idApartmentName, // Truyền từ widget cha
          money: int.tryParse(data['Money']?.toString() ?? '0') ?? 0,
          timeStamp: data['TimeStamp'] as Timestamp? ?? Timestamp.now(),
          status: data['Status'] as bool? ?? false,
          apartmentBuildingId: idApartmentBuilding,
          serviceAllId: idServiceAll,
          monthId: idServiceMonth,
          roomId: doc.id,
          serviceName: idServiceName,
          month: month,
          year: year,
          tenantEmail: userEmail,
          electricUnits: data['ElectricUnits']?.toString() ?? '0',
          electricPrice: data['ElectricPrice']?.toString() ?? '0',
          waterUnits: data['WaterUnits']?.toString() ?? '0',
          waterPrice: data['WaterPrice']?.toString() ?? '0',
          garbageBill: data['GarbageBill']?.toString() ?? '0',
          wifiBill: data['WifiBill']?.toString() ?? '0',
          note: data['Note']?.toString(),
        );
      },
    );
  }
}
