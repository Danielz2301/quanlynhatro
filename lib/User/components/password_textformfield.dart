import 'package:flutter/material.dart';
import 'package:quanlychungcu/User/components/text_field.dart';

// Tối ưu: Chuyển sang StatefulWidget
class PasswordTextForm extends StatefulWidget {
  final TextEditingController controller;
  final String hintText;
  final Icon? icon;

  const PasswordTextForm({
    super.key,
    required this.controller,
    required this.hintText,
    this.icon,
  });

  @override
  State<PasswordTextForm> createState() => _PasswordTextFormState();
}

class _PasswordTextFormState extends State<PasswordTextForm> {
  // Tối ưu: Thêm trạng thái để quản lý ẩn/hiện mật khẩu
  bool _isObscured = true;

  void _togglePasswordVisibility() {
    setState(() {
      _isObscured = !_isObscured;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Tối ưu: Sử dụng lại CustomTextFormField đã được tối ưu
    return CustomTextFormField(
      controller: widget.controller,
      hintText: widget.hintText,
      obscureText: _isObscured,
      icon: widget.icon,
      // Tối ưu: Thêm icon để ẩn/hiện mật khẩu
      suffixIcon: IconButton(
        icon: Icon(
          _isObscured ? Icons.visibility_off : Icons.visibility,
          color: Colors.grey.shade600,
        ),
        onPressed: _togglePasswordVisibility,
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return "Trường này là bắt buộc";
        }
        if (value.length < 6) {
          return "Mật khẩu phải có ít nhất 6 ký tự";
        }
        return null;
      },
    );
  }
}
