import 'dart:ui';

import 'package:flutter/material.dart';

class MyContainerApartmentBuilding extends StatelessWidget {
  final Function()? onTap;
  final String apartmentBuildingName;
  final String own;
  final String phone;
  final String address;
  final String amount;
  final String amountFloor;
  final String code;

  const MyContainerApartmentBuilding({
    super.key,
    required this.apartmentBuildingName,
    required this.own,
    required this.phone,
    required this.address,
    required this.amount,
    required this.amountFloor,
    this.onTap,
    required this.code,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        // Adjusted margin for better spacing within the list
        margin: const EdgeInsets.symmetric(horizontal: 25, vertical: 8),
        // Use ClipRRect to contain the blur effect within the rounded corners
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Stack(
            children: [
              // 1. BackdropFilter for the glassmorphism effect
              BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
                child: Container(
                  color: Colors
                      .transparent, // This container is just for the filter area
                ),
              ),
              // 2. Gradient overlay for better text visibility and style
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: Colors.white.withOpacity(0.2)),
                  gradient: LinearGradient(
                    colors: [
                      Colors.black.withOpacity(0.5),
                      Colors.black.withOpacity(0.3),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
              ),
              // 3. The actual content
              Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: 16.0, vertical: 12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Using a helper for clean alignment
                    _buildInfoRow(
                      icon: Icons.apartment,
                      text: apartmentBuildingName,
                      isTitle: true,
                    ),
                    const Divider(color: Colors.white30, height: 12, thickness: 0.5),
                    _buildInfoRow(
                      icon: Icons.location_on_outlined,
                      text: address,
                    ),
                    _buildInfoRow(
                      icon: Icons.person_outline,
                      text: '$own - $phone',
                    ),
                    _buildInfoRow(
                      icon: Icons.qr_code_scanner_outlined,
                      text: 'Mã Giới Thiệu - $code',
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Helper widget to build info rows consistently and cleanly.
  Widget _buildInfoRow(
      {required IconData icon, required String text, bool isTitle = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: Colors.white.withOpacity(0.9),
            size: isTitle ? 26 : 18,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: Colors.white,
                fontSize: isTitle ? 20 : 14,
                fontWeight: isTitle ? FontWeight.bold : FontWeight.w500,
                fontFamily: "Urbanist",
                shadows: [
                  Shadow(
                    blurRadius: 2.0,
                    color: Colors.black.withOpacity(0.5),
                    offset: const Offset(1.0, 1.0),
                  ),
                ]
              ),
              softWrap: true,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
