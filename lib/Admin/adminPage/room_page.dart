import 'package:quanlychungcu/Admin/page_components/pc_apartment.dart';
import 'package:flutter/material.dart';

// Tối ưu 1: Chuyển thành StatelessWidget vì không quản lý state
class MyRoomPage extends StatelessWidget {
  final String idApartmentBuilding;
  final String idFloor;
  final int Floor;

  const MyRoomPage({
    super.key,
    required this.idApartmentBuilding,
    required this.idFloor,
    required this.Floor,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Tối ưu 2: Tách UI header ra widget riêng
            const _HeaderImage(),
            // Tối ưu 2: Tách UI phần danh sách ra widget riêng
            _RoomListCard(
              floor: Floor,
              idApartmentBuilding: idApartmentBuilding,
              idFloor: idFloor,
            ),
          ],
        ),
      ),
    );
  }
}

// Widget cho phần header image
class _HeaderImage extends StatelessWidget {
  // Tối ưu 3: Sử dụng const constructor
  const _HeaderImage();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 300,
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: AssetImage('assets/images/image_lobby.jpg'),
          fit: BoxFit.cover,
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.bottomRight,
            colors: [
              Colors.black.withOpacity(.8),
              Colors.black.withOpacity(.3),
            ],
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Row(
              children: [
                const SizedBox(width: 25),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.2),
                      border: Border.all(color: Colors.white.withOpacity(0.5)),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    height: 40,
                    child: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 18),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 70),
            const Text(
              "Hãy chọn 1 căn phòng",
              style: TextStyle(
                color: Colors.white,
                fontSize: 30,
                fontWeight: FontWeight.bold,
                shadows: [
                  Shadow(
                    offset: Offset(2.0, 2.0),
                    blurRadius: 5.0,
                    color: Colors.black54,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 110),
          ],
        ),
      ),
    );
  }
}

// Widget cho phần thẻ chứa danh sách phòng
class _RoomListCard extends StatelessWidget {
  final int floor;
  final String idApartmentBuilding;
  final String idFloor;

  const _RoomListCard({
    required this.floor,
    required this.idApartmentBuilding,
    required this.idFloor,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Tầng $floor:",
              style: const TextStyle(
                color: Colors.black87,
                fontWeight: FontWeight.bold,
                fontSize: 22,
                fontFamily: "Urbanist",
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8.0),
              child: Divider(thickness: 0.5),
            ),
            SBApartment(
              idApartmentBuilding: idApartmentBuilding,
              idApartmentFloor: idFloor,
            ),
          ],
        ),
      ),
    );
  }
}
