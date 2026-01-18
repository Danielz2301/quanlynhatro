import 'package:quanlychungcu/User/components/circular.dart';
import 'package:quanlychungcu/User/components/u_con_aTenant_details.dart';
import 'package:quanlychungcu/User/page/room_service/u_apartment_details.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

// Đổi tên để phản ánh đúng chức năng: hiển thị phòng của người dùng hiện tại
class UserRoomInfo extends StatelessWidget {
  const UserRoomInfo({super.key});

  Future<String?> _fetchUserEmail() async {
    return FirebaseAuth.instance.currentUser?.email;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String?>(
      future: _fetchUserEmail(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SizedBox(height: 150, child: Center(child: LottieLoadingIndicator()));
        }
        if (snapshot.hasError || !snapshot.hasData || snapshot.data == null) {
          return const SizedBox(height: 150, child: Center(child: Text("Lỗi xác thực người dùng.")));
        }

        final userEmail = snapshot.data!;

        return StreamBuilder<DocumentSnapshot>(
          stream: FirebaseFirestore.instance.collection('Users').doc(userEmail).snapshots(),
          builder: (context, docSnapshot) {
            if (docSnapshot.connectionState == ConnectionState.waiting) {
              return const SizedBox(height: 150, child: Center(child: LottieLoadingIndicator()));
            }
            if (docSnapshot.hasError) {
              return SizedBox(height: 150, child: Center(child: Text("Lỗi: ${docSnapshot.error}")));
            }
            if (!docSnapshot.hasData || !docSnapshot.data!.exists) {
              return const SizedBox(height: 150, child: Center(child: Text("Không tìm thấy thông tin tài khoản.")));
            }

            final userData = docSnapshot.data!.data() as Map<String, dynamic>;

            final idBuilding = userData['idApartmentBuilding'] as String?;
            final idFloor = userData['idApartmentFloor'] as String?;
            final idApartment = userData['idApartment'] as String?;
            final apartmentName = userData['idApartmentName'] as int?;

            final bool hasRoom = idBuilding != null && idBuilding.trim().isNotEmpty &&
                                 idFloor != null && idFloor.trim().isNotEmpty &&
                                 idApartment != null && idApartment.trim().isNotEmpty;

            return SizedBox(
              height: 150,
              child: hasRoom
                  ? _buildRoomItem(context, idBuilding, idFloor, idApartment, apartmentName ?? 0)
                  // SỬA LỖI: Bỏ const khi gọi hàm
                  : _buildNoRoomMessage(), 
            );
          },
        );
      },
    );
  }

  Widget _buildRoomItem(BuildContext context, String idBuilding, String idFloor, String idApartment, int apartmentName) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: TenantInfoTile(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => User_MyApartmentDetails(
              idApartmentBuilding: idBuilding,
              idApartmentFloor: idFloor,
              idApartment: idApartment,
              apartmentName: apartmentName,
            ),
          ),
        ),
        text: "Phòng $apartmentName",
        colorText: const Color.fromARGB(255, 163, 214, 184),
        colorContainer: const Color.fromARGB(255, 163, 214, 184),
        icon: const Icon(Icons.meeting_room_rounded, size: 30, color: Colors.white),
      ),
    );
  }

  Widget _buildNoRoomMessage() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.0),
        child: Text(
          "Bạn chưa được thêm vào phòng nào. Vui lòng liên hệ quản lý.",
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 16, color: Colors.black54),
        ),
      ),
    );
  }
}
