import 'package:quanlychungcu/Admin/adminPage/service_month_tenant.dart';
import 'package:flutter/material.dart';

// Tối ưu 1: Chuyển sang StatelessWidget
class MyServicePage extends StatelessWidget {
  final String idApartmentBuilding;
  final String idServiceAll;
  final String idServiceName;

  // Tối ưu 2: Thêm const constructor
  const MyServicePage({
    super.key,
    required this.idApartmentBuilding,
    required this.idServiceName,
    required this.idServiceAll,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        // Tối ưu 3: Sử dụng IconButton chuẩn cho nút back
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          idServiceName,
          style: const TextStyle(
            color: Colors.black,
            fontSize: 25,
            fontFamily: "Urbanist",
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 1,
      ),
      body: MonthAparment(
        idApartmentBuilding: idApartmentBuilding,
        idServiceAll: idServiceAll,
        idServiceName: idServiceName,
      ),
    );
  }
}
