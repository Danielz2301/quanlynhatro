import 'package:flutter/material.dart';
import 'package:quanlychungcu/User/components/text_field.dart';

class SexTextForm extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final bool obscureText;
  final Icon? icon;

  const SexTextForm({
    super.key,
    required this.controller,
    required this.hintText,
    required this.obscureText,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return CustomTextFormField(
      controller: controller,
      hintText: hintText,
      obscureText: obscureText,
      icon: icon,
      keyboardType: TextInputType.number,
      validator: (value) {
        if (value != '0' && value != '1') {
          return 'Vui lòng nhập "1" cho Nam hoặc "0" cho Nữ';
        }
        return null;
      },
    );
  }
}
