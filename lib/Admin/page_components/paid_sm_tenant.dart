import 'package:quanlychungcu/Admin/components/con_service_tenant.dart';
import 'package:quanlychungcu/User/components/circular.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class SBServiceTenantPaid extends StatefulWidget {
  final String idApartmentBuilding;
  final String idServiceAll;
  final String idServiceMonth;
  final String idServiceName;
  const SBServiceTenantPaid(
      {super.key,
      required this.idApartmentBuilding,
      required this.idServiceAll,
      required this.idServiceName,
      required this.idServiceMonth});

  @override
  State<SBServiceTenantPaid> createState() => _SBServiceTenantPaidState();
}

class _SBServiceTenantPaidState extends State<SBServiceTenantPaid> {

  // Hàm xóa Service Tenant(Service Apartment)
  void _deleteServiceTenant(String documentMonthRoom) {
    showDialog(
        context: context,
        builder: (context) => AlertDialog(
              title: const Text("Xóa Phòng"),
              content: const Text("Bạn có chắc chắn muốn xóa phòng này?"),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text("Hủy")),
                TextButton(
                    onPressed: () async {
                      try {
                        final tenantRef = FirebaseFirestore.instance
                            .collection('ApartmentBuilding')
                            .doc(widget.idApartmentBuilding)
                            .collection('ServiceAll')
                            .doc(widget.idServiceAll)
                            .collection('Month')
                            .doc(widget.idServiceMonth)
                            .collection('Room')
                            .doc(documentMonthRoom);
                        await tenantRef.delete();
                        print('Service deleted successfully');
                      } catch (e) {
                        print('Error deleting Service: $e');
                      }
                      Navigator.pop(context);
                    },
                    child: const Text("Chắc chắn")),
              ],
            ));
  }

  // Cập nhật trang thái đã đóng tiền chưa
  void _updateStatus(String documentMonthRoom) {
    showDialog(
        context: context,
        builder: (context) => AlertDialog(
              title: const Text("Cập nhật trạng thái"),
              content: const Text("Bạn có muốn đánh dấu là chưa đóng tiền không?"),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text("Hủy")),
                TextButton(
                    onPressed: () async {
                      try {
                        final tenantRef = FirebaseFirestore.instance
                            .collection('ApartmentBuilding')
                            .doc(widget.idApartmentBuilding)
                            .collection('ServiceAll')
                            .doc(widget.idServiceAll)
                            .collection('Month')
                            .doc(widget.idServiceMonth)
                            .collection('Room')
                            .doc(documentMonthRoom);

                        await tenantRef.update({'Status': false});
                        print('Service updated successfully');
                      } catch (e) {
                        print('Error updating Service: $e');
                      }
                      Navigator.pop(context);
                    },
                    child: const Text("Chắc chắn")),
              ],
            ));
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 150,
      child: StreamBuilder(
          stream: FirebaseFirestore.instance
              .collection("ApartmentBuilding")
              .doc(widget.idApartmentBuilding)
              .collection("ServiceAll")
              .doc(widget.idServiceAll)
              .collection('Month')
              .doc(widget.idServiceMonth)
              .collection('Room')
              .where('Status', isEqualTo: true)
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.hasData) {
              return GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: 10.0,
                    crossAxisSpacing: 10.0,
                  ),
                  itemCount: snapshot.data!.docs.length,
                  itemBuilder: (context, index) {
                    final indexOfST = snapshot.data!.docs[index];
                    return MyContainerServiceMonthTenant(
                      onTapDelete: () => _deleteServiceTenant(indexOfST.id),
                      onTapUpdate: () => _updateStatus(indexOfST.id),
                      idApartmentName: (indexOfST['ApartmentName'] ?? 0).toInt(),
                      tenantEmail: indexOfST['TenantEmail'] ?? '',
                      Status: indexOfST['Status'],
                    );
                  });
            } else if (snapshot.hasError) {
              return Center(
                child: Text('Error:${snapshot.error}'),
              );
            } else if (snapshot.connectionState == ConnectionState.waiting) {
              return const LottieLoadingIndicator();
            } else {
              return const Center(
                child: Text("Hãy thêm dữ liệu"),
              );
            }
          }),
    );
  }
}
