import 'package:flutter/material.dart';

// Tối ưu 1: Chuyển sang StatelessWidget
class ContractPage extends StatelessWidget {
  const ContractPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text("Liên hệ với chúng tôi"),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.black,
      ),
      body: const Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 20),
            Text(
              "Đóng góp ý kiến và nhận phản hồi",
              style: TextStyle(
                fontFamily: "Urbanist",
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            SizedBox(height: 8),
            Text(
              "Chúng tôi luôn lắng nghe ý kiến của bạn để cải thiện ứng dụng. Vui lòng liên hệ qua các kênh dưới đây:",
              style: TextStyle(
                fontFamily: "Urbanist",
                fontSize: 16,
                color: Colors.grey,
              ),
            ),
            SizedBox(height: 32),
            // Tối ưu 2: Tách thành widget riêng
            _ContactCard(),
          ],
        ),
      ),
    );
  }
}

// Tối ưu 2: Widget cho thẻ liên hệ
class _ContactCard extends StatelessWidget {
  const _ContactCard();

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shadowColor: Colors.black.withOpacity(0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: const Padding(
        padding: EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
        child: Column(
          children: [
            _ContactInfoRow(icon: Icons.email_outlined, text: "20212693@eaut.edu.vn", color: Colors.redAccent),
            Divider(height: 24),
            _ContactInfoRow(icon: Icons.tiktok, text: "@ddh230103", color: Colors.black),
            Divider(height: 24),
            _ContactInfoRow(icon: Icons.facebook, text: "@DanielZ2301", color: Colors.blue),
            Divider(height: 24),
            _ContactInfoRow(icon: Icons.camera_alt, text: "@DanielZZ2301", color: Colors.purple),
          ],
        ),
      ),
    );
  }
}

// Tối ưu 2: Widget cho một dòng thông tin liên hệ
class _ContactInfoRow extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;

  const _ContactInfoRow({
    required this.icon,
    required this.text,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 18, fontFamily: "Urbanist"),
            ),
          ),
        ],
      ),
    );
  }
}
