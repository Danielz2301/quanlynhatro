import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

// Tối ưu 1: Chuyển sang StatelessWidget vì không quản lý state
class ItemPageRules extends StatelessWidget {
  final String number;
  final String content;
  final String fined;
  final String code;
  final Timestamp timeStamp;
  final Function()? onTap;
  final String role;

  // Tối ưu 3: Thêm const constructor
  const ItemPageRules({
    super.key,
    required this.content,
    required this.fined,
    required this.code,
    required this.timeStamp,
    this.onTap,
    required this.number,
    required this.role,
  });

  @override
  Widget build(BuildContext context) {
    // Tối ưu nhỏ: Lấy ngày tháng 1 lần và định dạng
    final date = timeStamp.toDate();
    final formattedDate = '${date.day}/${date.month}/${date.year}';

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
      elevation: 2.0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.0),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 8, 16), // Điều chỉnh padding cho IconButton
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$number.',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
                fontFamily: "Urbanist",
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    content,
                    style: const TextStyle(
                      fontSize: 17,
                      color: Colors.black87,
                      fontFamily: "Urbanist",
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    "Hình phạt: $fined", // Tối ưu: Sử dụng string interpolation
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.red,
                      fontFamily: "Urbanist",
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    formattedDate,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.grey,
                      fontFamily: "Urbanist",
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            // Tối ưu 2: Sử dụng IconButton thay cho GestureDetector
            if (role == "1")
              IconButton(
                padding: EdgeInsets.zero,
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.delete_outline_rounded),
                color: Colors.redAccent,
                onPressed: onTap,
              )
          ],
        ),
      ),
    );
  }
}
