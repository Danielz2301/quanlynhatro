import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class itemPageMessage extends StatelessWidget {
  final String content;
  final String userEmail;
  final Timestamp timeStamp;
  final bool isCurrentUser;

  const itemPageMessage({
    super.key,
    required this.content,
    required this.userEmail,
    required this.timeStamp,
    required this.isCurrentUser,
  });

  @override
  Widget build(BuildContext context) {
    final formattedHour = DateFormat('HH:mm').format(timeStamp.toDate());
    final username = userEmail.split('@')[0];

    // Tối ưu: Căn chỉnh và thêm khoảng trống cho tin nhắn
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 6.0, horizontal: 12.0),
      // Căn chỉnh tin nhắn của người dùng hiện tại sang phải
      alignment: isCurrentUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Row(
        mainAxisSize: MainAxisSize.min, // Giúp Row co lại vừa với nội dung
        crossAxisAlignment: CrossAxisAlignment.end, // Căn các item theo cuối
        children: [
          // Tối ưu: Thêm Avatar cho người khác
          if (!isCurrentUser)
            const CircleAvatar(
              radius: 18,
              backgroundColor: Colors.grey,
              child: Icon(Icons.person, size: 20, color: Colors.white),
            ),
          if (!isCurrentUser)
            const SizedBox(width: 8),
          
          // Bong bóng chat
          Container(
            constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.7), // Giới hạn chiều rộng
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: isCurrentUser ? Theme.of(context).primaryColor : Colors.white,
              borderRadius: BorderRadius.circular(16).copyWith(
                // Tối ưu: Đơn giản hóa logic bo góc
                bottomLeft: isCurrentUser ? const Radius.circular(16) : const Radius.circular(4),
                bottomRight: isCurrentUser ? const Radius.circular(4) : const Radius.circular(16),
              ),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 5, offset: const Offset(1,1))]
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Tối ưu: Hiển thị tên người gửi nếu không phải là người dùng hiện tại
                if (!isCurrentUser)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4.0),
                    child: Text(
                      username,
                      style: const TextStyle(
                        color: Colors.deepOrange,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                // Nội dung tin nhắn
                Text(
                  content,
                  style: TextStyle(
                    color: isCurrentUser ? Colors.white : Colors.black87,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 5),
                // Thời gian gửi
                Align(
                  alignment: Alignment.bottomRight,
                  child: Text(
                    formattedHour,
                    style: TextStyle(
                      color: isCurrentUser ? Colors.white70 : Colors.black54,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
