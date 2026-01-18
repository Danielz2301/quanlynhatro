import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:quanlychungcu/User/components/text_field.dart';

class NumberTextForm extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final Icon? icon;

  const NumberTextForm({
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
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Vui lòng nhập số';
        }
        return null;
      },
    );
  }
}
