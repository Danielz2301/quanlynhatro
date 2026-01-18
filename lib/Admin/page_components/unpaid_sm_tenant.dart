import 'package:quanlychungcu/Admin/components/con_service_tenant.dart';
import 'package:quanlychungcu/User/components/circular.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class SBServiceTenantUnPaid extends StatefulWidget {
  final String idApartmentBuilding;
  final String idServiceAll;
  final String idServiceMonth;
  final String idServiceName;
  const SBServiceTenantUnPaid(
      {super.key,
      required this.idApartmentBuilding,
      required this.idServiceAll,
      required this.idServiceName,
      required this.idServiceMonth});

  @override
  State<SBServiceTenantUnPaid> createState() => _SBServiceTenantUnPaidState();
}

class _SBServiceTenantUnPaidState extends State<SBServiceTenantUnPaid> {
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

  void _updateStatus(String documentMonthRoom) {
    showDialog(
        context: context,
        builder: (context) => AlertDialog(
              title: const Text("Cập nhật trạng thái"),
              content: const Text("Bạn có chắc chắn phòng này đã dóng tiền?"),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text("Hủy")),
                TextButton(
                    onPressed: () async {
                      const String notificationTitle = 'Bạn đã đóng tiền 1 dịch vụ';
                      const String notificationContent = 'Hãy vào xem chi tiết dịch vụ. Quản lý đã xác thực rằng bạn đã đóng tiền 1 dịch vụ tháng';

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

                        await FirebaseFirestore.instance.runTransaction((transaction) async {
                          final docSnapshot = await transaction.get(tenantRef);
                          final data = docSnapshot.data();

                          if (data == null) {
                            print('Document does not exist or is empty.');
                            return;
                          }

                          transaction.update(tenantRef, {'Status': true});

                          final currentEmail = data['TenantEmail'] as String?;

                          if (currentEmail != null && currentEmail.isNotEmpty) {
                            final notificationRef = FirebaseFirestore.instance.collection('Notifications').doc();
                            transaction.set(notificationRef, {
                              'Title': notificationTitle,
                              'Content': notificationContent,
                              'UserEmail': currentEmail,
                              'Status': false,
                              'Timestamp': Timestamp.now(),
                            });
                          }
                        });

                        print('Cập nhật dịch vụ và gửi thông báo thành công!');
                      } catch (e) {
                        print('Error updating status: $e');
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
              .where('Status', isEqualTo: false)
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
            }
            return const Center(
              child: Text("Hãy thêm dữ liệu"),
            );
          }),
    );
  }
}
