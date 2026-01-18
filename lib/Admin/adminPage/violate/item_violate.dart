import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

// Tối ưu 1: Chuyển sang StatelessWidget
class ItemPageViolate extends StatelessWidget {
  final String title;
  final String content;
  final bool status;
  final String fined;
  final String userEmail;
  final Timestamp timeStamp;
  final Function()? onTap;

  // Tối ưu 2: Thêm const constructor
  const ItemPageViolate({
    super.key,
    required this.title,
    required this.content,
    required this.status,
    required this.userEmail,
    required this.timeStamp,
    this.onTap,
    required this.fined,
  });

  // Tối ưu 3: Tách hàm build con để code dễ đọc
  Widget _buildStatusChip() {
    return ActionChip(
      onPressed: onTap,
      label: Text(
        status ? "Đã xử lý" : "Chưa xử lý",
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
      ),
      backgroundColor: status ? Colors.green : Colors.red,
      elevation: 2,
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
    );
  }

  Widget _buildInfoText(String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.only(top: 12.0),
      child: RichText(
        text: TextSpan(
          style: const TextStyle(fontSize: 16, color: Colors.black87, fontFamily: "Urbanist", height: 1.4),
          children: [
            TextSpan(text: '$label: ', style: const TextStyle(fontWeight: FontWeight.bold)),
            TextSpan(text: value, style: TextStyle(color: valueColor)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final date = timeStamp.toDate();
    final formattedDate = DateFormat('dd/MM/yyyy').format(date);

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
      elevation: 2.0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
      clipBehavior: Clip.antiAlias, // Giúp bo góc cho InkWell
      child: InkWell(
        onTap: onTap, // Cho phép nhấn vào toàn bộ thẻ để thay đổi status
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                        fontFamily: "Urbanist",
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  _buildStatusChip(),
                ],
              ),
              const Divider(height: 24, thickness: 0.5),
              _buildInfoText('Nội dung', content),
              _buildInfoText('Hình phạt', fined, valueColor: Colors.red.shade700),
              _buildInfoText('Người vi phạm', userEmail, valueColor: Colors.blue.shade700),
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  'Ngày: $formattedDate',
                  style: TextStyle(fontSize: 14, color: Colors.grey.shade600, fontStyle: FontStyle.italic),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
