import 'package:quanlychungcu/Admin/adminPage/Rules/page_rules.dart';
import 'package:quanlychungcu/Admin/adminPage/revenue_page.dart';
import 'package:quanlychungcu/Admin/adminPage/user_management/user_management.dart';
import 'package:quanlychungcu/Admin/adminPage/violate/page_violate.dart';
import 'package:quanlychungcu/Admin/page_components/pc_floor.dart';
import 'package:quanlychungcu/Admin/page_components/pc_service.dart';
import 'package:quanlychungcu/User/page/drawer/account_page.dart';
import 'package:quanlychungcu/User/page/drawer/message/page_message.dart';
import 'package:flutter/material.dart';

// Tối ưu 1: Chuyển sang StatelessWidget
class ChildFloorService extends StatelessWidget {
  final String idApartmentBuilding;
  const ChildFloorService({super.key, required this.idApartmentBuilding});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 30),
          // Tối ưu 2: Tách các section ra widget riêng
          _FloorSection(idApartmentBuilding: idApartmentBuilding),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Divider(thickness: 0.5, color: Colors.grey),
          ),
          _ServiceSection(idApartmentBuilding: idApartmentBuilding),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Divider(thickness: 0.5, color: Colors.grey),
          ),
          _FeatureGridView(idApartmentBuilding: idApartmentBuilding),
          const SizedBox(height: 30),
        ],
      ),
    );
  }
}

// --- WIDGETS ĐƯỢC TÁCH RA ---

class _FloorSection extends StatelessWidget {
  final String idApartmentBuilding;
  const _FloorSection({required this.idApartmentBuilding});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.0),
          child: Text(
            "Tầng: ",
            style: TextStyle(
                color: Colors.black87,
                fontWeight: FontWeight.bold,
                fontSize: 22,
                fontFamily: "Urbanist"),
          ),
        ),
        const SizedBox(height: 8),
        SBFloor(idApartmentBuilding: idApartmentBuilding),
      ],
    );
  }
}

class _ServiceSection extends StatelessWidget {
  final String idApartmentBuilding;
  const _ServiceSection({required this.idApartmentBuilding});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.0),
          child: Text(
            "Phí: ",
            style: TextStyle(
                color: Colors.black87,
                fontWeight: FontWeight.bold,
                fontSize: 22,
                fontFamily: "Urbanist"),
          ),
        ),
        const SizedBox(height: 8),
        SBService(idApartmentBuilding: idApartmentBuilding),
      ],
    );
  }
}

class _FeatureGridView extends StatelessWidget {
  final String idApartmentBuilding;
  const _FeatureGridView({required this.idApartmentBuilding});

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      padding: const EdgeInsets.all(16),
      children: [
        _FeatureGridItem(icon: Icons.person, label: "Tài Khoản", color: Colors.brown, onTap: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const MyAccount()));
        }),
        _FeatureGridItem(icon: Icons.group, label: "Quản lý", color: Colors.deepOrange, onTap: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const UserManagementPage()));
        }),
        _FeatureGridItem(icon: Icons.forum, label: "Tin Nhắn", color: Colors.deepPurple, onTap: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const MyMessage()));
        }),
        _FeatureGridItem(icon: Icons.gavel, label: "Vi Phạm", color: Colors.red, onTap: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const ViolatePage()));
        }),
        _FeatureGridItem(icon: Icons.text_snippet_outlined, label: "Nội Quy", color: Colors.green, onTap: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const RulesPage()));
        }),
        _FeatureGridItem(icon: Icons.attach_money, label: "Doanh thu", color: Colors.amber, onTap: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => RevenuePage(idApartmentBuilding: idApartmentBuilding)));
        }),
      ],
    );
  }
}

class _FeatureGridItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _FeatureGridItem({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              spreadRadius: 1,
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 30),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontFamily: "Urbanist",
                  fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}
