import 'dart:math';
import 'package:quanlychungcu/Admin/adminPage/apartment_building.dart';
import 'package:quanlychungcu/User/components/required_textformf.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class MyAddAB extends StatefulWidget {
  const MyAddAB({super.key});

  @override
  State<MyAddAB> createState() => _MyAddABState();
}

class _MyAddABState extends State<MyAddAB> {
  final _formKey = GlobalKey<FormState>();

  final currentUser = FirebaseAuth.instance.currentUser!;

  // Controllers
  final apartmentBuildingNameController = TextEditingController();
  final ownController = TextEditingController();
  final phoneController = TextEditingController();
  final addressController1 = TextEditingController();
  final addressController2 = TextEditingController();
  final amountFloorController = TextEditingController();
  final amountRoomPerFloorController = TextEditingController();
  final maxPersonPerRoomController = TextEditingController();

  @override
  void dispose() {
    apartmentBuildingNameController.dispose();
    ownController.dispose();
    phoneController.dispose();
    addressController1.dispose();
    addressController2.dispose();
    amountFloorController.dispose();
    amountRoomPerFloorController.dispose();
    maxPersonPerRoomController.dispose();
    super.dispose();
  }

  Future<int> countUserApartmentBuildings(String email) async {
    final querySnapshot = await FirebaseFirestore.instance
        .collection('ApartmentBuilding')
        .where('Email', isEqualTo: email)
        .get();
    return querySnapshot.docs.length;
  }

  String generateUniqueCode() {
    return "APCODE${Random().nextInt(10000000)}";
  }

  Future<void> _addApartmentBuildingCodeToUser(String code) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final userRef = FirebaseFirestore.instance.collection('Users').doc(user.email);
    
    await userRef.collection('CODE').add({'ApartmentBuildingCode': code});
    
    await userRef.update({'CODE': code});
  }

  void _showErrorDialog(String title, String content) {
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(title),
          content: Text(content),
          actions: [
            TextButton(
              child: const Text("Đóng"),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        );
      },
    );
  }

  Future<void> addDataAB() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final userApartmentCount = await countUserApartmentBuildings(currentUser.email!);
    if (userApartmentCount > 1) {
      _showErrorDialog("Thông báo", "Số lượng tòa nhà chung cư bạn tạo đã đạt mức giới hạn.");
      return;
    }

    final code = generateUniqueCode();
    final codeQuery = await FirebaseFirestore.instance
        .collection('ApartmentBuilding')
        .where('CODE', isEqualTo: code)
        .get();

    if (codeQuery.docs.isNotEmpty) {
      _showErrorDialog("Có lỗi đã tồn tại", "Xin vui lòng hãy thoát ra và tạo lại");
      return;
    }

    try {
      DocumentReference buildingRef = await FirebaseFirestore.instance.collection('ApartmentBuilding').add({
        'ApartmentBuildingName': apartmentBuildingNameController.text.trim(),
        'Email': currentUser.email,
        'Hamlet': addressController1.text.trim(),
        'City': addressController2.text.trim(),
        'Amount': (int.tryParse(amountFloorController.text.trim()) ?? 0) * (int.tryParse(amountRoomPerFloorController.text.trim()) ?? 0),
        'AmountFloor': int.tryParse(amountFloorController.text.trim()) ?? 0,
        'Own': ownController.text.trim(),
        'Phone': phoneController.text.trim(),
        'CODE': code,
        'TimeStamp': Timestamp.now(),
      });
      
      await _generateFloorsAndRooms(buildingRef);

      await _addApartmentBuildingCodeToUser(code);

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const MyAdminHome()),
        );
      }
    } catch (e) {
      _showErrorDialog("Lỗi không xác định", e.toString());
    }
  }

  Future<void> _generateFloorsAndRooms(DocumentReference buildingRef) async {
    final int floorCount = int.tryParse(amountFloorController.text.trim()) ?? 0;
    final int roomPerFloorCount = int.tryParse(amountRoomPerFloorController.text.trim()) ?? 0;
    final int maxPerson = int.tryParse(maxPersonPerRoomController.text.trim()) ?? 2;

    if (floorCount <= 0 || roomPerFloorCount <= 0) return;

    WriteBatch batch = FirebaseFirestore.instance.batch();

    DocumentReference serviceRef = buildingRef.collection('ServiceAll').doc();
    batch.set(serviceRef, {
        'ServiceName': 'Tiền Phòng',
        'ServiceUtilities': 'VND',
        'TimeStamp': Timestamp.now(),
    });

    for (int i = 1; i <= floorCount; i++) {
      DocumentReference floorRef = buildingRef.collection('Floor').doc();
      batch.set(floorRef, {'Floor': i});

      for (int j = 1; j <= roomPerFloorCount; j++) {
        int roomNumber = i * 100 + j;
        DocumentReference roomRef = floorRef.collection('Apartment').doc();
        batch.set(roomRef, {
            'ApartmentName': roomNumber,
            'Person': maxPerson,
            'Status': false,
            'TimeStamp': Timestamp.now(),
        });
      }
    }

    await batch.commit();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text("Tòa Nhà Chung Cư / Nhà Trọ"),
        backgroundColor: Colors.white,
        elevation: 1,
        foregroundColor: Colors.black,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Card(
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  RequiredTextForm(
                      maxLines: 1,
                      controller: apartmentBuildingNameController,
                      hintText: "Tên Tòa Chung Cư",
                      icon: const Icon(Icons.house_rounded),
                      obscureText: false),
                  const SizedBox(height: 20),
                  RequiredTextForm(
                      maxLines: 1,
                      controller: ownController,
                      hintText: "Người Sở Hữu",
                      icon: const Icon(Icons.person_rounded),
                      obscureText: false),
                  const SizedBox(height: 20),
                  RequiredTextForm(
                      maxLines: 1,
                      isNumber: true,
                      controller: phoneController,
                      hintText: "Số điện thoại",
                      icon: const Icon(Icons.phone_rounded),
                      obscureText: false),
                  const SizedBox(height: 20),
                  RequiredTextForm(
                      maxLines: 1,
                      controller: addressController1,
                      hintText: "Ấp, Xã",
                      icon: const Icon(Icons.location_on_rounded),
                      obscureText: false),
                  const SizedBox(height: 20),
                  RequiredTextForm(
                      maxLines: 1,
                      controller: addressController2,
                      hintText: "Huyện/Quận, Thành Phố",
                      icon: const Icon(Icons.location_city_rounded),
                      obscureText: false),
                  const SizedBox(height: 20),
                  RequiredTextForm(
                      maxLines: 1,
                      isNumber: true,
                      controller: amountFloorController,
                      hintText: "Số Tầng",
                      icon: const Icon(Icons.layers_rounded),
                      obscureText: false),
                  const SizedBox(height: 20),
                  RequiredTextForm(
                      maxLines: 1,
                      isNumber: true,
                      controller: amountRoomPerFloorController,
                      hintText: "Số Phòng Mỗi Tầng",
                      icon: const Icon(Icons.meeting_room_rounded),
                      obscureText: false),
                  const SizedBox(height: 20),
                  RequiredTextForm(
                      maxLines: 1,
                      isNumber: true,
                      controller: maxPersonPerRoomController,
                      hintText: "Số người tối đa mỗi phòng",
                      icon: const Icon(Icons.group_rounded),
                      obscureText: false),
                  const SizedBox(height: 32),
                  ElevatedButton.icon(
                    onPressed: addDataAB,
                    icon: const Icon(Icons.add_business_rounded, color: Colors.white),
                    label: const Text(
                      "Thêm Tòa Nhà",
                      style: TextStyle(fontSize: 16, color: Colors.white),
                    ),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      backgroundColor: Theme.of(context).primaryColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
