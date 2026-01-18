import 'package:flutter/material.dart';
import 'package:quanlychungcu/User/components/text_field.dart';

class EmailTextForm extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final Icon? icon;

  const EmailTextForm({
    super.key,
    required this.controller,
    required this.hintText,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return CustomTextFormField(
      controller: controller,
      hintText: hintText,
      icon: icon,
      keyboardType: TextInputType.emailAddress,
      textInputAction: TextInputAction.next,
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Vui lòng nhập email của bạn';
        }
        final emailRegex = RegExp(r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+");
        if (!emailRegex.hasMatch(value)) {
          return 'Vui lòng nhập một email hợp lệ';
        }
        return null;
      },
    );
  }
}
