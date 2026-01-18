import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:quanlychungcu/User/components/button.dart';
import 'package:quanlychungcu/User/components/required_textformf.dart';

class MyAddMonthRoom extends StatefulWidget {
  final String idApartmentBuilding;
  final String idServiceAll;
  final String idServiceMonth;
  final int Month;
  final String idServiceName;

  const MyAddMonthRoom({
    super.key,
    required this.idApartmentBuilding,
    required this.idServiceAll,
    required this.idServiceMonth,
    required this.idServiceName,
    required this.Month,
  });

  @override
  State<MyAddMonthRoom> createState() => _MyAddMonthRoomState();
}

class _MyAddMonthRoomState extends State<MyAddMonthRoom> {
  final _formKey = GlobalKey<FormState>();
  final _apartmentNameController = TextEditingController();
  final _electricUnitsController = TextEditingController();
  final _electricPriceController = TextEditingController();
  final _waterUnitsController = TextEditingController();
  final _waterPriceController = TextEditingController();
  final _garbageBillController = TextEditingController();
  final _wifiBillController = TextEditingController();
  final _totalMoneyController = TextEditingController();

  @override
  void dispose() {
    _apartmentNameController.dispose();
    _electricUnitsController.dispose();
    _electricPriceController.dispose();
    _waterUnitsController.dispose();
    _waterPriceController.dispose();
    _garbageBillController.dispose();
    _wifiBillController.dispose();
    _totalMoneyController.dispose();
    super.dispose();
  }

  void _calculateTotal() {
    final electricUnits = int.tryParse(_electricUnitsController.text) ?? 0;
    final electricPrice = int.tryParse(_electricPriceController.text) ?? 0;
    final waterUnits = int.tryParse(_waterUnitsController.text) ?? 0;
    final waterPrice = int.tryParse(_waterPriceController.text) ?? 0;
    final garbageBill = int.tryParse(_garbageBillController.text) ?? 0;
    final wifiBill = int.tryParse(_wifiBillController.text) ?? 0;

    final total =
        (electricUnits * electricPrice) + (waterUnits * waterPrice) + garbageBill + wifiBill;

    setState(() {
      _totalMoneyController.text = total.toString();
    });
  }

  // Hàm tiện ích mới để hiển thị AlertDialog lỗi
  void _showErrorDialog(String message) {
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text("Đã có lỗi xảy ra"),
        // Dọn dẹp thông báo lỗi để dễ đọc hơn
        content: Text(message.replaceFirst("Exception: ", "")),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  Future<void> createInvoice() async {
    if (!_formKey.currentState!.validate()) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final apartmentName = int.parse(_apartmentNameController.text);

      final roomCollectionRef = FirebaseFirestore.instance
          .collection('ApartmentBuilding')
          .doc(widget.idApartmentBuilding)
          .collection('ServiceAll')
          .doc(widget.idServiceAll)
          .collection('Month')
          .doc(widget.idServiceMonth)
          .collection('Room');

      final existingInvoiceQuery = await roomCollectionRef
          .where('ApartmentName', isEqualTo: apartmentName)
          .limit(1)
          .get();

      if (existingInvoiceQuery.docs.isNotEmpty) {
        throw Exception(
            "Hóa đơn cho phòng $apartmentName đã tồn tại trong tháng này.");
      }

      final apartmentQuery = await FirebaseFirestore.instance
          .collectionGroup('Apartment')
          .where('ApartmentName', isEqualTo: apartmentName)
          .get();

      if (apartmentQuery.docs.isEmpty) {
        throw Exception("Phòng không tồn tại");
      }

      final apartmentDoc = apartmentQuery.docs.first;
      final tenantsQuery = await apartmentDoc.reference.collection('Tenant').get();

      if (tenantsQuery.docs.isEmpty) {
        throw Exception("Phòng không có người thuê");
      }

      final tenantEmail = tenantsQuery.docs.first.data()['Email'] as String;

      await roomCollectionRef.add({
        'ApartmentName': apartmentName,
        'TenantEmail': tenantEmail,
        'ElectricUnits': _electricUnitsController.text,
        'ElectricPrice': _electricPriceController.text,
        'WaterUnits': _waterUnitsController.text,
        'WaterPrice': _waterPriceController.text,
        'GarbageBill': _garbageBillController.text,
        'WifiBill': _wifiBillController.text,
        'Money': _totalMoneyController.text,
        'Status': false,
        'TimeStamp': Timestamp.now(),
      });

      Navigator.pop(context); // Pop loading dialog
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Tạo hóa đơn thành công")),
      );
      Navigator.pop(context); // Pop back to the previous screen
    } catch (e) {
      Navigator.pop(context); // Pop loading dialog
      _showErrorDialog(e.toString()); // Sử dụng AlertDialog thay vì SnackBar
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
                        child: const Icon(Icons.arrow_back),
                      )),
                  const SizedBox(height: 25),
                  Text(
                    "Thêm dịch vụ " + widget.idServiceName,
                    style: const TextStyle(
                      fontFamily: 'Urbanist',
                      color: Color(0xFF1E232C),
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 30),
                  RequiredTextForm(
                      maxLines: 1,
                      isNumber: true,
                      controller: _apartmentNameController,
                      hintText: "Tên Căn Hộ (vd: 101, 202,...)",
                      icon: const Icon(Icons.home_outlined),
                      obscureText: false),
                  const SizedBox(height: 15),
                  RequiredTextForm(
                      maxLines: 1,
                      isNumber: true,
                      controller: _electricUnitsController,
                      hintText: "Số điện (kWh)",
                      icon: const Icon(Icons.electrical_services_outlined),
                      obscureText: false),
                  const SizedBox(height: 15),
                  RequiredTextForm(
                      maxLines: 1,
                      isNumber: true,
                      controller: _electricPriceController,
                      hintText: "Đơn giá điện",
                      icon: const Icon(Icons.price_change_outlined),
                      obscureText: false),
                  const SizedBox(height: 15),
                  RequiredTextForm(
                      maxLines: 1,
                      isNumber: true,
                      controller: _waterUnitsController,
                      hintText: "Số khối nước (m³)",
                      icon: const Icon(Icons.water_drop_outlined),
                      obscureText: false),
                  const SizedBox(height: 15),
                  RequiredTextForm(
                      maxLines: 1,
                      isNumber: true,
                      controller: _waterPriceController,
                      hintText: "Đơn giá nước",
                      icon: const Icon(Icons.price_change_outlined),
                      obscureText: false),
                  const SizedBox(height: 15),
                  RequiredTextForm(
                      maxLines: 1,
                      isNumber: true,
                      controller: _garbageBillController,
                      hintText: "Tiền rác",
                      icon: const Icon(Icons.delete_outline),
                      obscureText: false),
                  const SizedBox(height: 15),
                  RequiredTextForm(
                      maxLines: 1,
                      isNumber: true,
                      controller: _wifiBillController,
                      hintText: "Tiền mạng",
                      icon: const Icon(Icons.wifi_outlined),
                      obscureText: false),
                  const SizedBox(height: 25),
                  GestureDetector(
                    onTap: _calculateTotal,
                    child: const MyButton(
                      text: "Tính Tổng",
                      color: Colors.blue,
                      colorText: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: _totalMoneyController,
                    decoration: InputDecoration(
                      labelText: 'Tổng số tiền phải trả',
                      border: const OutlineInputBorder(),
                      filled: true,
                      fillColor: Colors.grey[200],
                    ),
                    readOnly: true,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                  const SizedBox(height: 30),
                  GestureDetector(
                    onTap: createInvoice,
                    child: const MyButton(
                      text: "Tạo Hóa Đơn",
                      color: Colors.black,
                      colorText: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 25),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
