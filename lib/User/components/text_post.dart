import 'package:flutter/material.dart';

class MyTextFieldPost extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final bool obscureText;
  final FocusNode? focusNode;
  final VoidCallback? onTap;

  const MyTextFieldPost({
    super.key,
    required this.controller,
    required this.hintText,
    required this.obscureText,
    this.focusNode,
    this.onTap,
  });

  // Tối ưu: Khai báo các style là const để tái sử dụng
  static const _border = OutlineInputBorder(
    borderRadius: BorderRadius.all(Radius.circular(20.0)),
    borderSide: BorderSide(color: Colors.transparent), // Bỏ viền mặc định
  );

  @override
  Widget build(BuildContext context) {
    // Tối ưu: Chuyển sang TextFormField
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      focusNode: focusNode,
      onTap: onTap,
      decoration: InputDecoration(
        contentPadding: const EdgeInsets.symmetric(vertical: 15.0, horizontal: 20.0),
        filled: true,
        fillColor: Colors.grey[100],
        hintText: hintText,
        hintStyle: TextStyle(color: Colors.grey.shade500, fontFamily: "Urbanist"),
        
        // Sử dụng các style đã khai báo
        border: _border,
        enabledBorder: _border,
        focusedBorder: _border.copyWith(
          borderSide: BorderSide(color: Theme.of(context).primaryColor, width: 2.0),
        ),
      ),
    );
  }
}
