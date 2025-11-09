import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:momoapp/components/buttons/elevated_button_icon.dart';
import 'package:momoapp/components/circle_avatar.dart';
import 'package:momoapp/components/toolbar.dart';
import 'package:momoapp/utils/app_strings.dart';
import 'package:share_plus/share_plus.dart'; // for sharing QR link

class QRCodeScreen extends StatelessWidget {
  const QRCodeScreen({super.key});
  final _isLoading = false;

  @override
  Widget build(BuildContext context) {
    // Get arguments from Navigator
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final String referenceId = args?['referenceId'] ?? '';
    final String recipientName = args?['recipientName'] ?? 'Recipient';
    final String amount = args?['amount']?.toString() ?? '0';
    final String paymentLink = args?['paymentLink'] ?? '';

    final String qrData = paymentLink; // encode payment link in QR

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: Toolbar(
        title: AppStrings.receiveMoney,
        elevation: 0,
        leading: const SizedBox.shrink(),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: CustomCircleAvatar(backgroundColor: Colors.grey, radius: 14),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Text(
              AppStrings.paymentQRCode,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
            const Text(
              AppStrings.scanCodeToReceiveMoneyDirectly,
              style: TextStyle(fontSize: 13, color: Colors.black54),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),

            // Dynamic QR
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade300),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.15),
                    blurRadius: 6,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(12),
              child: _isLoading
                  ? CircularProgressIndicator()
                  : QrImageView(
                      data: qrData,
                      version: QrVersions.auto,
                      size: 180,
                      backgroundColor: Colors.white,
                    ),
            ),
            const SizedBox(height: 16),

            // Transaction Info
            Text(
              recipientName,
              style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 15),
            ),
            const SizedBox(height: 4),
            Text(
              'Amount: $amount',
              style: const TextStyle(color: Colors.black54, fontSize: 13),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  child: Text(
                    paymentLink,
                    style: const TextStyle(color: Colors.black54, fontSize: 13),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 6),
                GestureDetector(
                  onTap: () async {
                    await Clipboard.setData(ClipboardData(text: paymentLink));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(AppStrings.momoIDCopied),
                        behavior: SnackBarBehavior.floating,
                        duration: Duration(seconds: 2),
                      ),
                    );
                  },
                  child: const Icon(
                    Icons.copy,
                    size: 16,
                    color: Colors.black45,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 25),

            // Share QR Button
            SizedBox(
              width: double.infinity,
              child: CustomElevatedButtonIcon(
                label: AppStrings.shareQRCode,
                onPressed: () {
                  Share.share('Pay $amount via this link: $paymentLink');
                },
                icon: Icons.share,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:momoapp/components/buttons/elevated_button_icon.dart';
// import 'package:momoapp/components/circle_avatar.dart';
// import 'package:momoapp/components/toolbar.dart';
// import 'package:momoapp/utils/app_strings.dart';
// import 'package:qr_flutter/qr_flutter.dart';

// class QRCodeScreen extends StatelessWidget {
//   final String momoAccountName = "MTN MoMo Pro Account";
//   final String momoPayId = "MTNMoMoPay-7890";

//   // Dynamic QR data (can be generated from backend)
//   final String qrData =
//       "mtn-momo://receive?account=MTNMoMoPay-7890&name=MTN MoMo Pro Account";

//   const QRCodeScreen({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.white,
//       appBar: Toolbar(
//         title: AppStrings.receiveMoney,
//         elevation: 0,
//         leading: const SizedBox.shrink(),
//         actions: [
//           Padding(
//             padding: EdgeInsets.only(right: 16),
//             child: CustomCircleAvatar(backgroundColor: Colors.grey, radius: 14),
//           ),
//         ],
//       ),
//       body: SingleChildScrollView(
//         padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.center,
//           children: [
//             const Text(
//              AppStrings.paymentQRCode,
//               style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
//             ),
//             const SizedBox(height: 4),
//             const Text(
//               AppStrings.scanCodeToReceiveMoneyDirectly,
//               style: TextStyle(fontSize: 13, color: Colors.black54),
//               textAlign: TextAlign.center,
//             ),
//             const SizedBox(height: 20),

//             // Dynamic QR
//             Container(
//               decoration: BoxDecoration(
//                 color: Colors.white,
//                 borderRadius: BorderRadius.circular(12),
//                 border: Border.all(color: Colors.grey.shade300),
//                 boxShadow: [
//                   BoxShadow(
//                     color: Colors.grey.withOpacity(0.15),
//                     blurRadius: 6,
//                     offset: const Offset(0, 3),
//                   ),
//                 ],
//               ),
//               padding: const EdgeInsets.all(12),
//               child: QrImageView(
//                 data: qrData,
//                 version: QrVersions.auto,
//                 size: 180,
//                 backgroundColor: Colors.white,
//               ),
//             ),
//             const SizedBox(height: 16),

//             // Account Info
//             Text(
//               momoAccountName,
//               style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 15),
//             ),
//             const SizedBox(height: 4),

//             // MoMoPay ID + Copy button
//             Row(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 Text(
//                   momoPayId,
//                   style: const TextStyle(color: Colors.black54, fontSize: 13),
//                 ),
//                 const SizedBox(width: 6),
//                 GestureDetector(
//                   onTap: () async {
//                     await Clipboard.setData(ClipboardData(text: momoPayId));
//                     ScaffoldMessenger.of(context).showSnackBar(
//                       const SnackBar(
//                         content: Text(AppStrings.momoIDCopied),
//                         behavior: SnackBarBehavior.floating,
//                         duration: Duration(seconds: 2),
//                       ),
//                     );
//                   },
//                   child: const Icon(
//                     Icons.copy,
//                     size: 16,
//                     color: Colors.black45,
//                   ),
//                 ),
//               ],
//             ),

//             const SizedBox(height: 25),

//             // Share QR Button
//             SizedBox(
//               width: double.infinity,
//               child: CustomElevatedButtonIcon(
//                 label: AppStrings.shareQRCode,
//                 onPressed: () {},
//                 icon: Icons.share,
//               ),
//             ),
//             const SizedBox(height: 15),

//             // Other options
//             _buildOption(
//               icon: Icons.link,
//               label: AppStrings.sharePaymentLink,
//               onTap: () {},
//             ),
//             _buildOption(
//               icon: Icons.person_outline,
//               label: AppStrings.viewMTNId,
//               onTap: () {},
//             ),
//             _buildOption(
//               icon: Icons.manage_accounts_outlined,
//               label: AppStrings.managePaymentRequest,
//               onTap: () {},
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   // Reusable option tile
//   Widget _buildOption({
//     required IconData icon,
//     required String label,
//     required VoidCallback onTap,
//   }) {
//     return ListTile(
//       contentPadding: EdgeInsets.zero,
//       leading: Icon(icon, color: Colors.black54),
//       title: Text(
//         label,
//         style: const TextStyle(
//           fontSize: 14,
//           fontWeight: FontWeight.w500,
//           color: Colors.black54,
//         ),
//       ),
//       onTap: onTap,
//     );
//   }
// }
