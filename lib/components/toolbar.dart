import 'package:flutter/material.dart';

// ignore: must_be_immutable
class Toolbar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  double? elevation;
  List<Widget>? actions;
  Color? backgroundColor;
  Widget? leading;

  Toolbar({
    super.key,
    required this.title,
    this.actions,
    this.elevation,
    this.backgroundColor = Colors.white,
    this.leading
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Text(title, style: TextStyle(fontWeight: FontWeight.w600)),
      centerTitle: true,
      elevation: elevation,
      backgroundColor: backgroundColor,
      actions: actions,
      leading: leading,
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(60);
}
