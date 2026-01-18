import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class itemPageNotification extends StatelessWidget {
  final String title;
  final String content;
  final bool status;
  final String userEmail;
  final Timestamp timeStamp;
  final Function()? onTap;

  const itemPageNotification({
    super.key,
    required this.title,
    required this.content,
    required this.status,
    required this.userEmail,
    required this.timeStamp,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // Tối ưu: Xác định style và màu sắc dựa trên status ở đầu
    final bool isUnread = !status;
    final Color primaryColor = isUnread ? Colors.black : Colors.grey;
    final Color secondaryColor = isUnread ? Colors.black87 : Colors.grey;
    final Color accentColor = isUnread ? Colors.blue : Colors.grey;
    final String formattedDate = DateFormat('HH:mm dd/MM/yyyy').format(timeStamp.toDate());

    // Tối ưu: Sử dụng ListTile để có bố cục chuẩn và đẹp hơn
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      elevation: isUnread ? 3.0 : 0.5,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: isUnread ? BorderSide(color: Theme.of(context).primaryColor, width: 1.5) : BorderSide(color: Colors.grey.shade300, width: 1),
      ),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        // Icon ở đầu
        leading: CircleAvatar(
          backgroundColor: isUnread ? Theme.of(context).primaryColor.withOpacity(0.1) : Colors.grey.shade100,
          child: Icon(isUnread ? Icons.notifications_active : Icons.notifications_none, color: isUnread ? Theme.of(context).primaryColor : Colors.grey),
        ),
        // Tiêu đề
        title: Text(
          title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: primaryColor),
        ),
        // Nội dung và thông tin phụ
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                content,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 14, color: secondaryColor, height: 1.3),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      userEmail,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12, color: accentColor),
                    ),
                  ),
                  Text(
                    formattedDate,
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),
                ],
              ),
            ],
          ),
        ),
        // Tag "Mới" nếu chưa đọc
        trailing: isUnread
            ? const Icon(Icons.circle, color: Colors.red, size: 12)
            : null,
      ),
    );
  }
}
