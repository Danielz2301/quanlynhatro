import 'package:quanlychungcu/User/components/circular.dart';
import 'package:quanlychungcu/User/components/u_con_service.dart';
import 'package:quanlychungcu/User/page/room_service/u_service_page.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

// Tối ưu: Đổi tên và chuyển sang StatelessWidget
class ServiceHorizontalList extends StatelessWidget {
  final String idApartmentBuilding;
  final int idApartmentName;

  const ServiceHorizontalList({
    super.key,
    required this.idApartmentBuilding,
    required this.idApartmentName,
  });

  // Tối ưu: Hàm điều hướng có thể là một phương thức của StatelessWidget
  void _navigateToServicePage(BuildContext context, String serviceId, String serviceName) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => User_MyServicePage(
          idApartmentBuilding: idApartmentBuilding,
          idServiceAll: serviceId,
          idServiceName: serviceName,
          idApartmentName: idApartmentName,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 150,
      child: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection("ApartmentBuilding")
            .doc(idApartmentBuilding)
            .collection("ServiceAll")
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: LottieLoadingIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Lỗi: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("Tòa nhà này chưa có dịch vụ nào."));
          }

          final services = snapshot.data!.docs;

          return ListView.builder(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: services.length,
            itemBuilder: (context, index) {
              final serviceDoc = services[index];
              final serviceName = serviceDoc['ServiceName'] ?? 'Không tên';

              return UserServiceTile(
                onTap: () => _navigateToServicePage(context, serviceDoc.id, serviceName),
                text: serviceName,
                colorText: const Color.fromARGB(255, 149, 208, 238),
                colorContainer: const Color.fromARGB(255, 149, 208, 238),
                icon: const Icon(Icons.receipt_long_rounded, size: 30, color: Colors.white),
              );
            },
          );
        },
      ),
    );
  }
}
