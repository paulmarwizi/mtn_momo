import 'package:flutter/material.dart';

// ignore: must_be_immutable
class CustomTextButton extends StatelessWidget {
  final VoidCallback onPressed;
  final String titleOfButton;
  final double fontSize;
  final FontWeight fontWeight;
  Color? color;

   CustomTextButton({
    super.key,
    required this.onPressed,
    required this.titleOfButton,
    required this.fontSize,
    required this.fontWeight,
    this.color
  });

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(),
      child: Text(
        titleOfButton,
        style: TextStyle(fontWeight: fontWeight,fontSize: fontSize, color: Colors.amber),
      ),
    );
  }
}
