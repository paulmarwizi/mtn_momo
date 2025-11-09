import 'package:flutter/material.dart';

class CustomCard extends StatelessWidget {
  final Widget child;
  const CustomCard({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 10,
      shadowColor: Colors.amber[50],
      shape: RoundedRectangleBorder(
        side: BorderSide(color: Colors.black45),
        borderRadius: BorderRadius.all(Radius.circular(10)),
      ),
      child: child,
    );
  }
}

                // Card(
                //   elevation: 10,
                //   child: Padding(
                //     padding: const EdgeInsets.all(10.0),
                //     child: Column(
                //       children: [
                //         CustomPhoneTextFormField(),
                //         SizedBox(height: 12),
                //         Text(
                //           AppStrings.youGetOTP,
                //           textAlign: TextAlign.center,
                //           style: TextStyle(
                //             fontSize: 16,
                //             fontWeight: FontWeight.w400,
                //           ),
                //         ),
                //         SizedBox(height: 12),
                //       ],
                //     ),
                //   ),
                // ),