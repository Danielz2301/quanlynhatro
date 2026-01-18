import 'package:quanlychungcu/Admin/feature_page/add_apartment_tenant.dart';
import 'package:quanlychungcu/Admin/page_components/pc_apartment_tenant.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class MyApartmentDetails extends StatefulWidget {
  final String idApartmentFloor;
  final String idApartmentBuilding;
  final String idApartment;
  final int apartmentName;

  const MyApartmentDetails({
    super.key,
    required this.idApartmentFloor,
    required this.idApartmentBuilding,
    required this.idApartment,
    required this.apartmentName,
  });

  @override
  State<MyApartmentDetails> createState() => _MyApartmentDetailsState();
}

class _MyApartmentDetailsState extends State<MyApartmentDetails> {
  // Logic để thêm người thuê mới
  void _onAddTenantPressed() async {
    // Lấy tham chiếu đến tài liệu của căn hộ
    final apartmentRef = FirebaseFirestore.instance
        .collection('ApartmentBuilding')
        .doc(widget.idApartmentBuilding)
        .collection('Floor')
        .doc(widget.idApartmentFloor)
        .collection('Apartment')
        .doc(widget.idApartment);

    // Lấy dữ liệu của căn hộ và số người thuê hiện tại cùng lúc
    final results = await Future.wait([
      apartmentRef.get(),
      apartmentRef.collection('Tenant').get(),
    ]);

    final apartmentSnapshot = results[0] as DocumentSnapshot<Map<String, dynamic>>;
    final tenantQuery = results[1] as QuerySnapshot;

    if (!mounted) return;

    if (!apartmentSnapshot.exists) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lỗi: Không tìm thấy thông tin phòng.')),
      );
      return;
    }

    final int personLimit = apartmentSnapshot.data()?['Person'] ?? 0;
    final int currentTenantCount = tenantQuery.docs.length;

    // Kiểm tra nếu phòng đã đầy
    if (currentTenantCount >= personLimit) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text("Phòng đã đầy"),
          content: Text(
              "Phòng này đã đủ số lượng người tối đa ($personLimit người). Bạn không thể thêm người thuê mới nữa."),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Đóng"),
            ),
          ],
        ),
      );
    } else {
      // Nếu còn chỗ, điều hướng đến trang thêm người thuê
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => MyAddTenantApartment(
            idApartmentBuilding: widget.idApartmentBuilding,
            idApartmentFloor: widget.idApartmentFloor,
            idApartment: widget.idApartment,
            idApartmentName: widget.apartmentName,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      // Tối ưu 1: Tách các thành phần UI ra widget riêng
      body: CustomScrollView(
        slivers: [
          _ApartmentDetailAppBar(apartmentName: widget.apartmentName),
          _TenantList(
            idApartmentBuilding: widget.idApartmentBuilding,
            idApartmentFloor: widget.idApartmentFloor,
            idApartment: widget.idApartment,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _onAddTenantPressed,
        backgroundColor: const Color.fromARGB(255, 149, 208, 238),
        // Tối ưu 2: Thêm const
        icon: const Icon(Icons.person_add_alt_1_rounded, color: Colors.white),
        label: const Text(
          "Thêm Người Thuê",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}

// Tối ưu 1: Widget cho SliverAppBar
class _ApartmentDetailAppBar extends StatelessWidget {
  final int apartmentName;

  const _ApartmentDetailAppBar({required this.apartmentName});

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
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomRight,
                colors: [
                  Colors.black.withOpacity(.7),
                  Colors.black.withOpacity(.2),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Tối ưu 1: Widget cho danh sách người thuê
class _TenantList extends StatelessWidget {
  final String idApartmentFloor;
  final String idApartmentBuilding;
  final String idApartment;

  const _TenantList({
    required this.idApartmentFloor,
    required this.idApartmentBuilding,
    required this.idApartment,
  });

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.only(bottom: 80), // Thêm khoảng trống cho FAB
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 25, 20, 10),
              child: Text(
                "Thành Viên:",
                style: TextStyle(
                  color: Colors.black87,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  fontFamily: "Urbanist",
                ),
              ),
            ),
            SBApartmentDetails(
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
