import 'package:flutter/material.dart';

class UserServiceTile extends StatelessWidget {
  final VoidCallback? onTap;
  final Icon? icon;
  final Color? colorText;
  final String text;
  final Color? colorContainer;

  const UserServiceTile({
    super.key,
    this.onTap,
    this.icon,
    this.colorText,
    required this.text,
    this.colorContainer,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 15.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: colorContainer,
              ),
              child: icon,
            ),
            const SizedBox(height: 10),
            Text(
              text,
              style: TextStyle(
                color: colorText,
                fontSize: 20,
                fontFamily: "Urbanist",
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
