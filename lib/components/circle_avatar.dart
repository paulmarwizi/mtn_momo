import 'package:flutter/material.dart';

// ignore: must_be_immutable
class CustomCircleAvatar extends StatelessWidget {
  final Widget? child;
  double? radius;
  Color? backgroundColor;
  ImageProvider<Object>? backgroundImage;

  CustomCircleAvatar({
    super.key,
    this.child,
    this.radius = 40,
    this.backgroundImage,
    this.backgroundColor= Colors.grey,
  });

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(child: child);
  }
}
