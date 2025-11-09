// import 'package:flutter/material.dart';
// import 'package:flutter_svg/svg.dart';
// import 'package:momoapp/components/bottom_nav_item.dart';
// import 'package:momoapp/utils/app_icons.dart';

// enum Menus {
//   home,
//   favorite,
//   add,
//   messages,
//   user,
// }

// class CustomBottomNavigationBar extends StatelessWidget {

//   final Menus currentIndex;
//   final ValueChanged<Menus> onTap;
  
//   const CustomBottomNavigationBar({
//     super.key,
//     required this.currentIndex,
//     required this.onTap,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       height: 87,
//       margin: EdgeInsets.all(24),
//       child: Stack(
//         children: [
//           Positioned(
//             right: 0,
//             left: 0,
//             top: 17,
//             child: Container(
//               height: 70,
//               decoration: BoxDecoration(
//                   color: Colors.white,
//                   borderRadius: BorderRadius.all(Radius.circular(25))),
//               child: Row(
//                 children: [
//                   Expanded(
//                     child: BottomNavigationItem(
//                         onPressed: () => onTap(Menus.home),
//                         icon: AppIcons.icHome,
//                         current: currentIndex,
//                         name: Menus.home),
//                   ),
//                   Expanded(
//                     child: BottomNavigationItem(
//                         onPressed: () => onTap(Menus.favorite),
//                         icon: AppIcons.icFavorite,
//                         current: currentIndex,
//                         name: Menus.favorite),
//                   ),
//                   Spacer(),
//                   Expanded(
//                     child: BottomNavigationItem(
//                         onPressed: () => onTap(Menus.messages),
//                         icon: AppIcons.icMessage,
//                         current: currentIndex,
//                         name: Menus.messages),
//                   ),
//                   Expanded(
//                     child: BottomNavigationItem(
//                         onPressed: () => onTap(Menus.user),
//                         icon: AppIcons.icUser,
//                         current: currentIndex,
//                         name: Menus.user),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//           Positioned(
//             left: 0,
//             right: 0,
//             top: 0,
//             child: GestureDetector(
//               onTap: () => onTap(Menus.add),
//               child: Container(
//                 width: 64,
//                 height: 64,
//                 padding: const EdgeInsets.all(16),
//                 decoration: BoxDecoration(
//                   color: Colors.amber,
//                   shape: BoxShape.circle,
//                 ),
//                 child: SvgPicture.asset(AppIcons.icAdd),
//               ),
//             ),
//           )
//         ],
//       ),
//     );}}