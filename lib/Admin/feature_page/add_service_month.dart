import 'package:quanlychungcu/User/components/button.dart';
import 'package:quanlychungcu/User/components/required_textformf.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class MyAddServiceMonth extends StatefulWidget {
  final String idApartmentBuilding;
  final String idServiceAll;
  final String idServiceName;
  const MyAddServiceMonth({
    super.key,
    required this.idApartmentBuilding,
    required this.idServiceAll,
    required this.idServiceName,
  });

  @override
  State<MyAddServiceMonth> createState() => _MyAddServiceMonthState();
}

class _MyAddServiceMonthState extends State<MyAddServiceMonth> {
  final _formKey = GlobalKey<FormState>(); // Create a global Form key
  // User
  final currentUser = FirebaseAuth.instance.currentUser!;
  // Text Controller
  final YearController = TextEditingController();
  final MonthController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Đặt năm hiện tại làm mặc định
    YearController.text = DateTime.now().year.toString();
  }

  @override
  void dispose() {
    YearController.dispose();
    MonthController.dispose();
    super.dispose();
  }

  // Hàm tự động thêm tất cả phòng hiện có vào tháng mới với trạng thái "Chưa đóng"
  Future<void> addAllExistingRoomsToNewMonth(
      String newMonthId, int monthNumber) async {
    try {
      // Lấy tất cả các tầng trong ApartmentBuilding
      QuerySnapshot floorsSnapshot = await FirebaseFirestore.instance
          .collection('ApartmentBuilding')
          .doc(widget.idApartmentBuilding)
          .collection('Floor')
          .get();

      WriteBatch batch = FirebaseFirestore.instance.batch();

      for (QueryDocumentSnapshot floorDoc in floorsSnapshot.docs) {
        // Lấy tất cả các phòng trong từng tầng
        QuerySnapshot apartmentsSnapshot =
            await floorDoc.reference.collection('Apartment').get();

        for (QueryDocumentSnapshot apartmentDoc in apartmentsSnapshot.docs) {
          Map<String, dynamic> apartmentData =
              apartmentDoc.data() as Map<String, dynamic>;

          // Lấy thông tin tenant từ phòng
          QuerySnapshot tenantsSnapshot =
              await apartmentDoc.reference.collection('Tenant').get();

          if (tenantsSnapshot.docs.isNotEmpty) {
            // Lấy tenant đầu tiên (hoặc có thể lấy tất cả)
            QueryDocumentSnapshot tenantDoc = tenantsSnapshot.docs.first;
            Map<String, dynamic> tenantData =
                tenantDoc.data() as Map<String, dynamic>;

            // Tạo reference cho Room trong ServiceAll/Month/Room
            DocumentReference roomRef = FirebaseFirestore.instance
                .collection('ApartmentBuilding')
                .doc(widget.idApartmentBuilding)
                .collection('ServiceAll')
                .doc(widget.idServiceAll)
                .collection('Month')
                .doc(newMonthId)
                .collection('Room')
                .doc(); // Tự động tạo ID

            // Thêm phòng vào batch với thông tin cơ bản
            batch.set(roomRef, {
              'ApartmentName': apartmentData['ApartmentName'] ?? 0,
              'Floor': apartmentData['Floor'] ?? 0,
              'TenantEmail': tenantData['Email'] ?? '',
              'Money': 0, // Mặc định 0, admin sẽ cập nhật sau
              'Unit': 0, // Mặc định 0, admin sẽ cập nhật sau
              'Status': false, // Chưa đóng
              'TimeStamp': Timestamp.now(),
            });
          }
        }
      }

      // Commit all changes
      await batch.commit();
      print('Đã tự động thêm tất cả phòng hiện có vào tháng $monthNumber');
    } catch (e) {
      print('Lỗi khi tự động thêm phòng: $e');
    }
  }

  // Button thêm các dữ liệu trong các TextField vào firebase
  void addDataSM() async {
    if (_formKey.currentState!.validate()) {
      // Only post if there is something in the TextField
      if (YearController.text.isNotEmpty && MonthController.text.isNotEmpty) {
        try {
          int year = int.parse(YearController.text.trim());
          int monthNumber = int.parse(MonthController.text.trim());

          // Validate month range (1-12)
          if (monthNumber < 1 || monthNumber > 12) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Tháng phải từ 1 đến 12'),
                  backgroundColor: Colors.red,
                ),
              );
            }
            return;
          }

          // Kiểm tra xem tháng và năm đó đã tồn tại chưa
          QuerySnapshot existingMonth = await FirebaseFirestore.instance
              .collection('ApartmentBuilding')
              .doc(widget.idApartmentBuilding)
              .collection('ServiceAll')
              .doc(widget.idServiceAll)
              .collection('Month')
              .where('Year', isEqualTo: year)
              .where('Month', isEqualTo: monthNumber)
              .get();

          if (existingMonth.docs.isNotEmpty) {
            // Tháng và năm đã tồn tại, hiển thị dialog cảnh báo
            if (mounted) {
              showDialog(
                context: context,
                builder: (BuildContext context) {
                  return AlertDialog(
                    title: const Text("Thông báo"),
                    content:
                        Text("Tháng $monthNumber/$year này đã tồn tại"),
                    actions: [
                      TextButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                        },
                        child: const Text("Đóng"),
                      ),
                    ],
                  );
                },
              );
            }
            return; // Thoát khỏi function
          }

          // Tháng và năm chưa tồn tại, tiến hành tạo mới
          await FirebaseFirestore.instance
              .collection('ApartmentBuilding')
              .doc(widget.idApartmentBuilding)
              .collection('ServiceAll')
              .doc(widget.idServiceAll)
              .collection('Month')
              .add({
            'Year': year,
            'Month': monthNumber,
            'CreatedAt': Timestamp.now(),
          });

          // Hiển thị thông báo thành công
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Đã tạo tháng $monthNumber/$year!'),
                backgroundColor: Colors.green,
              ),
            );
          }

          // Navigate back
          Navigator.pop(context);
        } catch (e) {
          print('Lỗi khi tạo tháng: $e');
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Lỗi khi tạo tháng: $e'),
                backgroundColor: Colors.red,
              ),
            );
          }
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 25.0),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              vertical: 10, horizontal: 10),
                          decoration: BoxDecoration(
                            border: Border.all(
                                color: const Color.fromARGB(255, 52, 52, 52)),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          height: 40,
                          child: Image.asset(
                            'assets/icons/icon_arrow.png',
                          ),
                        )),
                    const SizedBox(
                      height: 25,
                    ),
                    //welcome back message
                    const Text(
                      "Thêm Tháng",
                      style: TextStyle(
                        fontFamily: 'Urbanist',
                        color: Color(0xFF1E232C),
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(
                      height: 30,
                    ),
                    // Năm
                    RequiredTextForm(
                        maxLines: 1,
                        isNumber: true,
                        controller: YearController,
                        hintText: "Nhập Năm (vd: 2024, 2025...)",
                        icon: const Icon(Icons.calendar_today),
                        obscureText: false),
                    const SizedBox(
                      height: 25,
                    ),
                    // Tháng
                    RequiredTextForm(
                        maxLines: 1,
                        isNumber: true,
                        controller: MonthController,
                        hintText: "Nhập Tháng(vd: 1,2,..12)",
                        icon: const Icon(Icons.calendar_month),
                        obscureText: false),
                    const SizedBox(
                      height: 15,
                    ),
                    const SizedBox(
                      height: 25,
                    ),
                    // Button Login
                    GestureDetector(
                      onTap: addDataSM,
                      child: const MyButton(
                        text: "Thêm",
                        color: Colors.black,
                        colorText: Colors.white,
                      ),
                    ),
                    const SizedBox(
                      height: 25,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ));
  }
}
