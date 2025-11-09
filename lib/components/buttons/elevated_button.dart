import 'package:flutter/material.dart';

// ignore: must_be_immutable
class CustomElevatedButton extends StatelessWidget {
  final VoidCallback onPressed;
  final String titleOfButton;
  double? height;
  final double horizontalSymmetricPadding;
  final double verticalSymmetricPadding;
  final FontWeight fontWeight;
  final double fontSize;
  double cornerRadiusOfButton;
  Color? backgroundColor;
  Color? foregroundColor;

  CustomElevatedButton({
    super.key,
    required this.onPressed,
    required this.titleOfButton,
    this.backgroundColor = Colors.amber,
    this.foregroundColor = Colors.white,
    this.height = 55,
    this.cornerRadiusOfButton=10,
    required this.horizontalSymmetricPadding,
    required this.fontWeight,
    required this.verticalSymmetricPadding,
    required this.fontSize,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: height,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: horizontalSymmetricPadding,
          vertical: verticalSymmetricPadding,
        ),
        child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: backgroundColor,
            foregroundColor: foregroundColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(cornerRadiusOfButton)),
            ),
          ),
          child: Text(
            titleOfButton,
            style: TextStyle(fontWeight: fontWeight, fontSize: fontSize, ),
          ),
        ),
      ),
    );

    // (
    //   width: double.infinity,
    //   child: ElevatedButton(
    //     onPressed: onPressed,
    //     style: ElevatedButton.styleFrom(
    //       backgroundColor: Colors.amber,
    //       foregroundColor: Colors.black38,
    //     ),
    //     child: Text(titleOfButton),
    //   ),
    // );
  }
}
