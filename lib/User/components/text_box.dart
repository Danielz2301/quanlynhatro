import 'package:flutter/material.dart';

// Tối ưu: Đổi tên để mô tả rõ hơn chức năng
class InfoDisplayCard extends StatelessWidget {
  final String text;
  final String sectionName;
  final VoidCallback? onPressed;
  final IconData? icon; // Tối ưu 2: Thêm tham số icon tùy chỉnh

  const InfoDisplayCard({
    super.key,
    required this.text,
    required this.sectionName,
    this.onPressed,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    // Tối ưu 3: Sử dụng Card để có UI nhất quán
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade300),
      ),
      color: Colors.grey.shade50,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Tiêu đề
                Expanded(
                  child: Text(
                    sectionName,
                    style: const TextStyle(
                      color: Colors.black,
                      fontSize: 18,
                      fontFamily: "Urbanist",
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                // Tối ưu 1: Chỉ hiển thị nút khi có hành động
                if (onPressed != null)
                  IconButton(
                    onPressed: onPressed,
                    // Sử dụng icon tùy chỉnh hoặc icon mặc định
                    icon: Icon(icon ?? Icons.edit, color: Colors.grey[600]),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            // Nội dung
            Text(
              text,
              style: const TextStyle(
                color: Colors.black87,
                fontSize: 16,
                fontFamily: "Urbanist",
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
