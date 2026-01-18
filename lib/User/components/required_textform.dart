import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:quanlychungcu/User/components/text_field.dart';

class RequiredTextForm extends StatelessWidget {
  final TextEditingController controller;
  final String labelText;
  final bool obscureText;
  final int? maxLines;
  final Icon? icon;
  final bool requireLeadingZero;
  final bool isNumber;

  const RequiredTextForm({
    super.key,
    required this.controller,
    required this.labelText,
    this.obscureText = false,
    this.maxLines,
    this.icon,
    this.requireLeadingZero = true,
    this.isNumber = false,
  });

  @override
  Widget build(BuildContext context) {
    return CustomTextFormField(
      controller: controller,
      hintText: labelText, // Pass labelText to hintText
      obscureText: obscureText,
      maxLines: maxLines,
      icon: icon,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      inputFormatters: isNumber ? [FilteringTextInputFormatter.digitsOnly] : [],
      validator: (value) {
        if (value == null || value.isEmpty) {
          return "Trường này là bắt buộc";
        }
        if (!requireLeadingZero && value.startsWith('0')) {
          return "Ký tự đầu tiên không được là số 0";
        }
        return null;
      },
    );
  }
}
