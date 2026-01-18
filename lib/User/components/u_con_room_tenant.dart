import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../page/checkout/checkout_screen.dart';

// Tối ưu: Đổi tên widget và chuyển sang StatelessWidget để đơn giản hóa.
class TenantBillCard extends StatelessWidget {
  final int idApartmentName;
  final int money;
  final String tenantEmail;
  final String electricUnits, electricPrice, waterUnits, waterPrice, garbageBill, wifiBill;
  final Timestamp timeStamp;
  final bool status;
  final String apartmentBuildingId;
  final String serviceAllId;
  final String monthId;
  final String roomId;
  final String serviceName;
  final int month;
  final int year;
  final String? note;

  const TenantBillCard({
    super.key,
    required this.idApartmentName,
    required this.money,
    required this.timeStamp,
    required this.status,
    required this.apartmentBuildingId,
    required this.serviceAllId,
    required this.monthId,
    required this.roomId,
    required this.serviceName,
    required this.month,
    required this.year,
    required this.tenantEmail,
    required this.electricUnits,
    required this.electricPrice,
    required this.waterUnits,
    required this.waterPrice,
    required this.garbageBill,
    required this.wifiBill,
    this.note,
  });

  // Tối ưu: Tách logic điều hướng và thanh toán ra một hàm riêng.
  Future<void> _processPayment(BuildContext context) async {
    final navigator = Navigator.of(context);
    final scaffoldMessenger = ScaffoldMessenger.of(context);

    final result = await navigator.push<bool>(
      MaterialPageRoute(
        builder: (_) => CheckoutScreen(
          apartmentBuildingId: apartmentBuildingId,
          serviceAllId: serviceAllId,
          serviceMonthId: monthId,
          roomId: roomId,
          serviceName: serviceName,
          roomName: '$idApartmentName',
          price: money,
          month: month,
          year: year,
          note: note,
          electricPrice: electricPrice,
          electricUnits: electricUnits,
          waterPrice: waterPrice,
          waterUnits: waterUnits,
          garbageBill: garbageBill,
          wifiBill: wifiBill,
        ),
      ),
    );

    if (result == true) {
        scaffoldMessenger.showSnackBar(
            const SnackBar(content: Text("Thanh toán thành công!"), backgroundColor: Colors.green),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Tối ưu: Lấy thông tin người dùng hiện tại trong `build`.
    final currentUserEmail = FirebaseAuth.instance.currentUser?.email;

    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection('ApartmentBuilding')
          .doc(apartmentBuildingId)
          .collection('ServiceAll')
          .doc(serviceAllId)
          .collection('Month')
          .doc(monthId)
          .collection('Room')
          .doc(roomId)
          .snapshots(),
      builder: (context, snapshot) {
        bool currentStatus = status;
        if (snapshot.hasData && snapshot.data!.exists) {
            final data = snapshot.data!.data() as Map<String, dynamic>?;
            currentStatus = data?['Status'] ?? status;
        }

        final Color statusColor = currentStatus ? Colors.green : Colors.red;
        final bool isPayer = currentUserEmail == tenantEmail;
        final bool isViolationFee = serviceName == 'Phí Vi Phạm';

        return Card(
          elevation: 4,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildCardHeader(statusColor),
                const Divider(height: 20),
                if (isViolationFee)
                  _buildViolationDetails()
                else
                  _buildServiceDetails(),
                const Divider(height: 20),
                _buildTotalAmount(isViolationFee),
                const SizedBox(height: 12),
                _buildPaymentSection(context, currentStatus, isPayer),
              ],
            ),
          ),
        );
      },
    );
  }

  // Tối ưu: Tách các phần UI thành các widget/method con.
  Widget _buildCardHeader(Color color) {
    return Row(
      children: [
         Icon(Icons.home_work_outlined, size: 24, color: color),
         const SizedBox(width: 8),
         Text(
            "Căn Hộ $idApartmentName",
            style: TextStyle(fontWeight: FontWeight.bold, color: color, fontSize: 18),
        ),
      ],
    );
  }

  Widget _buildViolationDetails() {
    return _buildInfoRow(Icons.warning_amber_rounded, "Nội dung", note ?? 'N/A');
  }

  Widget _buildServiceDetails() {
    return Column(
      children: [
        _buildInfoRow(Icons.electrical_services, "Tiền điện", "$electricUnits kWh x $electricPrice đ"),
        const SizedBox(height: 8),
        _buildInfoRow(Icons.water_drop, "Tiền nước", "$waterUnits m³ x $waterPrice đ"),
        const SizedBox(height: 8),
        _buildInfoRow(Icons.delete, "Tiền rác", "$garbageBill đ"),
        const SizedBox(height: 8),
        _buildInfoRow(Icons.wifi, "Tiền mạng", "$wifiBill đ"),
      ],
    );
  }

  Widget _buildTotalAmount(bool isViolationFee) {
    return _buildInfoRow(Icons.money, isViolationFee ? "Tiền phạt" : "Tổng tiền", "$money VNĐ");
  }
  
  Widget _buildPaymentSection(BuildContext context, bool isPaid, bool isPayer) {
      if(isPaid) {
          return const Center(
              child: Chip(
                  avatar: Icon(Icons.check_circle, color: Colors.white),
                  label: Text("Đã thanh toán", style: TextStyle(color: Colors.white)),
                  backgroundColor: Colors.green,
              ),
          );
      }

      return SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
              onPressed: isPayer ? () => _processPayment(context) : null, 
              icon: const Icon(Icons.payment),
              label: Text(isPayer ? "Thanh toán VNPay" : "Người khác thanh toán"),
              style: ElevatedButton.styleFrom(
                  backgroundColor: isPayer ? Colors.blueAccent : Colors.grey,
                  foregroundColor: Colors.white,
              ),
          ),
      );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, color: Colors.grey.shade600, size: 20),
        const SizedBox(width: 12),
        Text("$label: ", style: TextStyle(color: Colors.grey.shade700, fontSize: 15)),
        const Spacer(),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
      ],
    );
  }
}
