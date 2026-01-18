import 'package:quanlychungcu/User/page_component/u_pc_apartment_details.dart';
import 'package:flutter/material.dart';

// Tối ưu 1: Chuyển sang StatelessWidget
class User_MyApartmentDetails extends StatelessWidget {
  final String idApartmentFloor;
  final String idApartmentBuilding;
  final String idApartment;
  final int apartmentName;

  const User_MyApartmentDetails({
    super.key,
    required this.idApartmentFloor,
    required this.idApartmentBuilding,
    required this.idApartment,
    required this.apartmentName,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      // Tối ưu 2: Sử dụng CustomScrollView và SliverAppBar cho giao diện đẹp hơn
      body: CustomScrollView(
        slivers: [
          _Header(apartmentName: apartmentName),
          _MemberList(
            idApartmentBuilding: idApartmentBuilding,
            idApartmentFloor: idApartmentFloor,
            idApartment: idApartment,
          ),
        ],
      ),
    );
  }
}

// --- TÁCH WIDGETS ---

class _Header extends StatelessWidget {
  final int apartmentName;
  const _Header({required this.apartmentName});

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 220.0,
      backgroundColor: Colors.transparent,
      elevation: 0,
      pinned: true,
      flexibleSpace: FlexibleSpaceBar(
        centerTitle: true,
        title: Text(
          "Phòng $apartmentName",
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 20,
            shadows: [Shadow(blurRadius: 3.0, color: Colors.black54)],
          ),
        ),
        background: Container(
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage('assets/images/image_tenant.jpg'),
              fit: BoxFit.cover,
            ),
          ),
          // Lớp phủ tối màu để chữ nổi bật
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomRight,
                colors: [Colors.black.withOpacity(.7), Colors.black.withOpacity(.2)],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MemberList extends StatelessWidget {
  final String idApartmentBuilding;
  final String idApartmentFloor;
  final String idApartment;

  const _MemberList({
    required this.idApartmentBuilding,
    required this.idApartmentFloor,
    required this.idApartment,
  });

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 10),
            const Text(
              "Thành Viên Trong Phòng:",
              style: TextStyle(
                color: Colors.black87,
                fontSize: 22,
                fontWeight: FontWeight.bold,
                fontFamily: "Urbanist",
              ),
            ),
            const SizedBox(height: 10),
            // Widget này sẽ chứa StreamBuilder để lấy và hiển thị danh sách thành viên
            User_SBApartmentDetails(
              idApartmentBuilding: idApartmentBuilding,
              idApartmentFloor: idApartmentFloor,
              idApartment: idApartment,
            ),
          ],
        ),
      ),
    );
  }
}
