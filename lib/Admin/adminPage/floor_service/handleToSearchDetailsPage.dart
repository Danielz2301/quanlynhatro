import 'package:quanlychungcu/Admin/adminPage/apartment_tenant.dart';
import 'package:flutter/material.dart';

// Tối ưu: Chuyển thành StatelessWidget vì không cần quản lý state
class MyButtonSearchToApartmentDetails extends StatelessWidget {
  final String idApartmentBuilding;
  final String idFloor;
  final String idApartment; // Nhận trực tiếp ID của phòng
  final int ApartmentName;

  const MyButtonSearchToApartmentDetails({
    super.key,
    required this.idApartmentBuilding,
    required this.idFloor,
    required this.idApartment, // Thêm idApartment vào constructor
    required this.ApartmentName,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      // Tối ưu: Bỏ async/await và hàm search thừa
      onTap: () {
        // Điều hướng trực tiếp vì đã có đủ thông tin
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => MyApartmentDetails(
              idApartmentBuilding: idApartmentBuilding,
              idApartmentFloor: idFloor,
              idApartment: idApartment, // Sử dụng idApartment đã được truyền vào
              apartmentName: ApartmentName,
            ),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 8.0),
        decoration: const BoxDecoration(
          border: Border(
            bottom: BorderSide(width: 1.0, color: Colors.white30),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8.0),
              ),
              child: const Icon(Icons.home_filled, color: Color(0xFFCDECF6), size: 35),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                "Phòng $ApartmentName", // Sửa lỗi cú pháp
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  fontFamily: "Urbanist",
                ),
              ),
            ),
            const Icon(Icons.arrow_forward_ios, color: Colors.white54, size: 16),
          ],
        ),
      ),
    );
  }
}
