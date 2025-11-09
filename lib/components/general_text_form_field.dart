import 'package:flutter/material.dart';

class CustomTextFormField extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final String validatorText;
  final String errorText;
  bool? enabled;
  TextInputType keyboardType;
  bool? readOnly;

  CustomTextFormField({
    super.key,
    required this.controller,
    required this.hintText,
    required this.validatorText,
    required this.errorText,
    this.enabled,
    this.keyboardType = const TextInputType.numberWithOptions(decimal: true),
    required hint,
    this.readOnly,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        hintText: hintText,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        filled: true,
        fillColor: const Color(0xFFF5F6F7),
        border: OutlineInputBorder(
          borderSide: BorderSide.none,
          borderRadius: BorderRadius.circular(10),
        ),
      ),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return validatorText;
        }
        final num? val = num.tryParse(value);
        if (val == null || val <= 0) {
          return errorText;
        }
        return null;
      },
    );
  }
}
