import 'package:quanlychungcu/User/components/circular.dart';
import 'package:quanlychungcu/User/page/room_service/u_service_sb.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class User_ServiceGet_idApartmentBuilding extends StatefulWidget {
  const User_ServiceGet_idApartmentBuilding({super.key});

  @override
  State<User_ServiceGet_idApartmentBuilding> createState() =>
      _User_ServiceGet_idApartmentBuildingState();
}

class _User_ServiceGet_idApartmentBuildingState
    extends State<User_ServiceGet_idApartmentBuilding> {
  late final Future<Map<String, dynamic>> _apartmentInfoFuture;

  @override
  void initState() {
    super.initState();
    _apartmentInfoFuture = getApartmentInfo();
  }

  Future<Map<String, dynamic>> getApartmentInfo() async {
    final userEmail = FirebaseAuth.instance.currentUser?.email;
    if (userEmail == null) {
      return {'error': 'Người dùng chưa đăng nhập.'};
    }

    final userDoc = await FirebaseFirestore.instance
        .collection('Users')
        .where('email', isEqualTo: userEmail)
        .limit(1)
        .get();

    if (userDoc.docs.isNotEmpty) {
      final data = userDoc.docs.first.data();
      return {
        'idApartmentName': data['idApartmentName'].toString(),
        'idApartmentBuilding': data['idApartmentBuilding'].toString(),
      };
    } else {
      return {'error': 'Không tìm thấy dữ liệu người dùng.'};
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>>(
      future: _apartmentInfoFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: LottieLoadingIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Lỗi: ${snapshot.error}'));
        }
        if (!snapshot.hasData || snapshot.data!.containsKey('error')) {
          return Center(child: Text(snapshot.data?['error'] ?? 'Không thể tải dữ liệu.'));
        }

        final data = snapshot.data!;
        final apartmentName = int.tryParse(data['idApartmentName'] ?? '');
        final buildingId = data['idApartmentBuilding'];

        if (apartmentName == null || buildingId == null) {
           return const Center(child: Text('Dữ liệu không hợp lệ.'));
        }

        // Call the correct, optimized widget
        return ServiceHorizontalList(
          idApartmentBuilding: buildingId,
          idApartmentName: apartmentName,
        );
      },
    );
  }
}
