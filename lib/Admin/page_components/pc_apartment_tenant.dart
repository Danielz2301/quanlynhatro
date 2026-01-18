import 'package:quanlychungcu/Admin/components/con_apartment_details.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class SBApartmentDetails extends StatefulWidget {
  final String idApartmentFloor;
  final String idApartmentBuilding;
  final String idApartment;
  const SBApartmentDetails(
      {super.key,
      required this.idApartmentFloor,
      required this.idApartmentBuilding,
      required this.idApartment});

  @override
  State<SBApartmentDetails> createState() => _SBApartmentDetailsState();
}

class _SBApartmentDetailsState extends State<SBApartmentDetails> {

  // FIX: Sửa lại logic xóa người thuê
  void deleteTenant(String tenantEmail) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Xóa Người Thuê"),
        content: const Text("Bạn có chắc chắn muốn xóa người thuê này khỏi phòng?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Hủy"),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context); // Đóng dialog trước

              final apartmentRef = FirebaseFirestore.instance
                  .collection("ApartmentBuilding").doc(widget.idApartmentBuilding)
                  .collection("Floor").doc(widget.idApartmentFloor)
                  .collection("Apartment").doc(widget.idApartment);
              
              final tenantCollectionRef = apartmentRef.collection('Tenant');

              try {
                await FirebaseFirestore.instance.runTransaction((transaction) async {
                  // 1. Lấy thông tin người thuê và số lượng người thuê hiện tại
                  final tenantDocRef = tenantCollectionRef.doc(tenantEmail);
                  final userDocRef = FirebaseFirestore.instance.collection('Users').doc(tenantEmail);

                  final tenantCountSnapshot = await tenantCollectionRef.get();
                  final currentTenantCount = tenantCountSnapshot.docs.length;

                  // 2. Xóa người thuê khỏi phòng
                  transaction.delete(tenantDocRef);

                  // 3. Cập nhật lại tài liệu của người dùng, reset thông tin phòng
                  transaction.update(userDocRef, {
                    'idApartmentBuilding': '',
                    'idApartmentFloor': '',
                    'idApartment': '',
                    'idApartmentName': 0,
                  });

                  // 4. Nếu đây là người thuê cuối cùng, cập nhật trạng thái phòng
                  if (currentTenantCount == 1) {
                    transaction.update(apartmentRef, {'Status': false});
                  }
                });

                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Đã xóa người thuê thành công."), backgroundColor: Colors.green),
                  );
                }

              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Đã có lỗi xảy ra: ${e.toString()}")),
                  );
                }
              }
            },
            child: const Text("Xóa"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.5,
      child: StreamBuilder(
          stream: FirebaseFirestore.instance
              .collection("ApartmentBuilding")
              .doc(widget.idApartmentBuilding)
              .collection("Floor")
              .doc(widget.idApartmentFloor)
              .collection("Apartment")
              .doc(widget.idApartment)
              .collection("Tenant")
              .orderBy("Email", descending: false)
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.hasData) {
              if (snapshot.data!.docs.isEmpty) {
                return const Center(
                  child: Text(
                    "Chưa có ai trong phòng này.",
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                );
              }
              return ListView.builder(
                  itemCount: snapshot.data!.docs.length,
                  itemExtent: 140.0, // Tăng kích thước cho tenant item
                  physics: const BouncingScrollPhysics(), // Smooth scrolling
                  itemBuilder: (context, index) {
                    final indexOfAD = snapshot.data!.docs[index];
                    final tenantEmail = indexOfAD.id; // ID chính là email
                    final sexValue = indexOfAD['Sex'];
                    final sexDisplay = (sexValue == 1 || sexValue == '1') ? 'Nam' : 'Nữ';
                    return MyContainerApartmentDetails(
                      key: ValueKey(tenantEmail),
                      onTapDelete: () => deleteTenant(tenantEmail),
                      Email: tenantEmail,
                      Name: indexOfAD['Name'],
                      Sex: sexDisplay,
                      idApartmentBuilding: widget.idApartmentBuilding,
                      idApartmentFloor: widget.idApartmentFloor,
                      idApartment: widget.idApartment,
                      tenantId: tenantEmail,
                    );
                  });
            } else if (snapshot.hasError) {
              return Center(
                child: Text('Error:${snapshot.error}'),
              );
            }
            return const Center(
              child: Text("Đang tải dữ liệu..."),
            );
          }),
    );
  }
}
