import 'package:flutter/material.dart';

class MyContainerServiceMonth extends StatelessWidget {
  final Function()? onTap;
  final int Month;
  final bool isSelected;

  const MyContainerServiceMonth({
    super.key,
    this.onTap,
    required this.Month,
    this.isSelected = false, // Default to not selected
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 100,
        margin: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          color: isSelected ? Colors.blue.shade600 : Colors.grey.shade300,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: isSelected ? Colors.blue.withOpacity(0.3) : Colors.grey.withOpacity(0.2),
              spreadRadius: 2,
              blurRadius: 5,
              offset: const Offset(0, 3),
            )
          ]
        ),
        child: Center(
          child: Text(
            "Tháng $Month",
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isSelected ? Colors.white : Colors.black87,
              fontSize: 16,
              fontWeight: FontWeight.bold,
              fontFamily: "Urbanist",
            ),
          ),
        ),
      ),
    );
  }
}
