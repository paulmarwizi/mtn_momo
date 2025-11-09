import 'package:flutter/material.dart';
import 'package:pinput/pinput.dart';

class CustomPinPut extends StatelessWidget {
  const CustomPinPut({
    super.key,
    required this.controllers,
    required this.validPin,
  });
  final TextEditingController controllers;
  final String validPin;
  @override
  Widget build(BuildContext context) {
    return Pinput(
      controller: controllers,
      length: 6,
      keyboardType: TextInputType.phone,
      validator: (value) {
        return value == validPin ? null : 'Pin is incorrect';
      },
      onCompleted: (pin) {
        print(pin);
      },
      errorBuilder: (errorText, pin) {
        return Padding(
          padding: EdgeInsets.symmetric(vertical: 10),
          child: Center(
            child: Text(errorText ?? '', style: TextStyle(color: Colors.red)),
          ),
        );
      },
    );
  }
}
