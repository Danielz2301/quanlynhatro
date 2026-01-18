import 'package:flutter/material.dart';

class TenantInfoTile extends StatelessWidget {
  final VoidCallback? onTap;
  final VoidCallback? onTapDelete;
  final Icon? icon;
  final Color? colorText;
  final String text;
  final Color? colorContainer;

  const TenantInfoTile({
    super.key,
    this.onTap,
    this.icon,
    this.colorText,
    required this.text,
    this.colorContainer,
    this.onTapDelete,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 15),
        // FIX: Loại bỏ SingleChildScrollView không cần thiết gây ra lỗi layout
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: colorContainer,
              ),
              child: icon,
            ),
            const SizedBox(height: 8),
            Text(
              text,
              style: TextStyle(
                color: colorText,
                fontSize: 18,
                fontFamily: "Urbanist",
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
