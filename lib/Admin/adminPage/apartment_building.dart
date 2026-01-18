import 'package:quanlychungcu/Admin/feature_page/add_apartment_building.dart';
import 'package:quanlychungcu/Admin/page_components/pc_apartment_building.dart';
import 'package:quanlychungcu/User/page/drawer/my_drawer.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class MyAdminHome extends StatefulWidget {
  const MyAdminHome({super.key});

  @override
  State<MyAdminHome> createState() => _MyAdminHomeState();
}

class _MyAdminHomeState extends State<MyAdminHome> {
  // Tối ưu 1: Lấy email 1 lần trong initState
  String? _userEmail;

  @override
  void initState() {
    super.initState();
    _userEmail = FirebaseAuth.instance.currentUser?.email;
    // Chạy quảng cáo Mở Ứng Dụng
  }

  void _nextToAddAB() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const MyAddAB(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0, 
        title: Text(
          "Xin Chào, ${_userEmail ?? ''}",
          style: const TextStyle(
              color: Colors.black,
              fontSize: 20,
              fontFamily: "Urbanist",
              fontWeight: FontWeight.bold),
        ),
      ),
      body: Center(
        child: Container(
          decoration: const BoxDecoration(
            image: DecorationImage(
                image: AssetImage('assets/images/image_apartment_building.jpg'),
                fit: BoxFit.cover),
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(30),
              topRight: Radius.circular(30),
            ),
          ),
          child: ClipRRect(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(30),
              topRight: Radius.circular(30),
            ),
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color.fromARGB(153, 0, 0, 0),
                    Color.fromARGB(26, 0, 0, 0),
                    Colors.transparent
                  ],
                  stops: [0.0, 0.5, 1.0],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: const Column(
                children: [
                  // Tối ưu 3: Tách widget header
                  _HeaderSection(),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 24),
                    child: Divider(
                      thickness: 0.5,
                      color: Colors.white54,
                    ),
                  ),
                  // List of apartment buildings
                  EApartmentBuilding(),
                ],
              ),
            ),
          ),
        ),
      ),
      // Tối ưu 2: Sử dụng const
      drawer: const MyDrawer(),
      floatingActionButton: FloatingActionButton(
        onPressed: _nextToAddAB,
        backgroundColor: Colors.green,
        child: const Icon(
          Icons.add_home_work_outlined,
          color: Colors.white,
          size: 35,
        ),
      ),
    );
  }
}

// Tối ưu 3: Widget Header được tách ra
class _HeaderSection extends StatelessWidget {
  const _HeaderSection();

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: 2,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
        alignment: Alignment.bottomLeft,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "Hãy Chọn",
              style: TextStyle(
                color: Colors.white.withOpacity(0.85),
                fontSize: 24,
                fontFamily: "Urbanist",
                fontWeight: FontWeight.w500,
                shadows: const [
                  Shadow(
                    blurRadius: 4.0,
                    color: Colors.black54,
                  ),
                ],
              ),
            ),
            const Text(
              "Tòa Nhà Chung Cư / Nhà Trọ",
              style: TextStyle(
                color: Colors.white,
                fontSize: 32,
                fontFamily: "Urbanist",
                fontWeight: FontWeight.bold,
                height: 1.2,
                shadows: [
                  Shadow(
                    blurRadius: 5.0,
                    color: Colors.black,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
