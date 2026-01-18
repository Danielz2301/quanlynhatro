import 'package:quanlychungcu/User/components/circular.dart';
import 'package:quanlychungcu/User/page/room_service/u_month_tenant.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class User_MyServicePage extends StatelessWidget {
  final String idApartmentBuilding;
  final String idServiceAll;
  final String idServiceName;
  final int idApartmentName;

  const User_MyServicePage({
    super.key,
    required this.idApartmentBuilding,
    required this.idServiceName,
    required this.idServiceAll,
    required this.idApartmentName,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(idServiceName, style: const TextStyle(color: Colors.black, fontSize: 25, fontFamily: "Urbanist", fontWeight: FontWeight.bold)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.of(context).pop(),
        ),
        backgroundColor: Colors.white,
        elevation: 1,
      ),
      // SỬA LỖI: Gọi đúng widget đã tối ưu
      body: UserInvoiceViewer(
        idApartmentBuilding: idApartmentBuilding,
        idServiceAll: idServiceAll,
        idServiceName: idServiceName,
        idApartmentName: idApartmentName,
      ),
    );
  }
}
