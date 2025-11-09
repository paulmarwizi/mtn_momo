import 'package:flutter/material.dart';

// ignore: must_be_immutable
class CustomSliverAppBar extends StatelessWidget {
  bool centerTitle;
  final bool pinned;
  final bool floating;
  bool snap;
  double? expandedHeight;
  final Color? backgroundColor;
  double? elevation;
  double? leftPadding;
  double? rightPadding;
  double? topPadding;
  double? bottomPadding;
  double? fontSize;
  FontWeight? fontWeight;
  final String title;
  List<Widget>? action;

  CustomSliverAppBar({
    super.key,
    this.centerTitle = false,
    required this.pinned,
    required this.floating,
    required this.title,
    this.expandedHeight,
    this.elevation = 4,
    this.leftPadding = 8,
    this.rightPadding = 8,
    this.topPadding = 8,
    this.bottomPadding = 8,
    this.snap = false,
    this.backgroundColor = Colors.white,
    this.action,
    this.fontSize = 16,
    this.fontWeight = FontWeight.w600,
    
  });

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      leading: const SizedBox.shrink(),
      centerTitle: centerTitle,
      pinned: pinned,
      floating: floating,
      snap: snap,
      expandedHeight: expandedHeight,
      backgroundColor: backgroundColor,
      elevation: elevation,
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: const EdgeInsets.only(left: 16, bottom: 12),
        title: Text(
          title,
          style: TextStyle(
            color: Colors.black87,
            fontSize:  fontSize,
            fontWeight: fontWeight,
          ),
        ),
      ),
      actions: action,
    );
  }
}
