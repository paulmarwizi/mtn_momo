// nfc_transfer_screen.dart (DEV mode: PIN 1234 accepted)

import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_nfc_kit/flutter_nfc_kit.dart';
import 'package:http/http.dart' as http;
import 'package:momoapp/components/cards/transaction_card.dart';
import 'package:momoapp/components/toolbar.dart';
import 'package:momoapp/model/transaction_data.dart';
import 'package:momoapp/screens/pin_code_screen.dart';
import 'package:momoapp/utils/app_strings.dart';

class NfcTransferScreen extends StatefulWidget {
  const NfcTransferScreen({super.key});

  @override
  State<NfcTransferScreen> createState() => _NfcTransferScreenState();
}

class _NfcTransferScreenState extends State<NfcTransferScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  TransactionData? transferData;
  bool _isProcessing = false;
  String _status = 'IDLE';
  String? _nfcId;

  static const String backendUrl =
      'https://cloque-sovranly-bobbye.ngrok-free.dev';

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
      lowerBound: 0.92,
      upperBound: 1.0,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is TransactionData) {
      transferData = args;
    } else if (args is Map<String, dynamic>) {
      transferData = TransactionData(
        firstName: args['firstName']?.toString() ?? '',
        lastName: args['lastName']?.toString() ?? '',
        phoneNumber: args['phoneNumber']?.toString() ?? '',
        amount: double.tryParse(args['amount']?.toString() ?? '0') ?? 0,
      );
    } else {
      transferData = null;
    }
  }

  /// DEV-ONLY: accepts PIN '1234'
  Future<bool> _verifyPin(String pin) async {
    if (pin == '1234') {
      debugPrint("✅ DEV MODE: PIN 1234 accepted");
      return true;
    }

    // Optionally call backend for real verification
    try {
      final resp = await http
          .post(
            Uri.parse('$backendUrl/verify-pin'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'phone': transferData?.phoneNumber ?? '',
              'pin': pin,
            }),
          )
          .timeout(const Duration(seconds: 8));

      if (resp.statusCode == 200) {
        final body = jsonDecode(resp.body);
        return body['valid'] == true;
      }
    } catch (_) {}

    return false;
  }

  Future<void> _startNfcAndPay(String referenceId, String pin) async {
    if (_isProcessing) return;
    setState(() {
      _isProcessing = true;
      _status = 'Waiting for NFC tag...';
    });

    try {
      final tag = await FlutterNfcKit.poll(
        timeout: const Duration(seconds: 20),
      );
      _nfcId = tag.id;
      setState(() => _status = 'NFC tag read: ${_nfcId ?? 'unknown'}');

      final resp = await http
          .post(
            Uri.parse('$backendUrl/nfc-pay/$referenceId'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'nfc_id': _nfcId, 'pin': pin}),
          )
          .timeout(const Duration(seconds: 12));

      if (resp.statusCode == 200 || resp.statusCode == 202) {
        setState(() {
          _status = 'Payment successful';
          _isProcessing = false;
        });
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('Payment successful ✅')));
        }
      } else {
        setState(() {
          _status = 'Payment failed: ${resp.body}';
          _isProcessing = false;
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Payment failed: ${resp.body}')),
          );
        }
      }
    } on TimeoutException {
      setState(() {
        _status = 'NFC timed out';
        _isProcessing = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('NFC poll timed out')));
      }
    } catch (e) {
      setState(() {
        _status = 'NFC error: $e';
        _isProcessing = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('NFC error: $e')));
      }
    } finally {
      try {
        await FlutterNfcKit.finish();
      } catch (_) {}
      setState(() {});
    }
  }

  Future<void> _onConfirmAndStart() async {
    if (transferData == null) return;

    final pin = await Navigator.push<String?>(
      context,
      MaterialPageRoute(builder: (_) => const PinCodeWidget()),
    );

    if (pin == null || pin.isEmpty) return;

    setState(() => _isProcessing = true);
    final ok = await _verifyPin(pin);
    if (!ok) {
      setState(() => _isProcessing = false);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Incorrect PIN')));
      }
      return;
    }

    final referenceId = (transferData as dynamic).referenceId;

    if (referenceId == null) {
      setState(() => _isProcessing = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Missing reference id. Initiate payment first.'),
          ),
        );
      }
      return;
    }

    await _startNfcAndPay(referenceId, pin);
  }

  @override
  Widget build(BuildContext context) {
    const horizontalPadding = 20.0;
    return Scaffold(
      appBar: Toolbar(
        title: AppStrings.nfcTransfer,
        backgroundColor: Colors.transparent,
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.notifications_none, color: Colors.black54),
          ),
        ],
        leading: const SizedBox.shrink(),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: horizontalPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 6),
                SizedBox(
                  height: 190,
                  
                   // adjust as needed
                    child: TransactionCard(transferData: transferData!),
                  

                  // CustomCard(
                  //   child: Column(
                  //     mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  //     children: [
                  //       Text(
                  //         'Sending to: ${transferData?.firstName ?? ''} ${transferData?.lastName ?? ''}',
                  //       ),
                  //       Text('Phone: ${transferData?.phoneNumber ?? ''}'),
                  //       Text(
                  //         'Amount: ${transferData?.amount.toStringAsFixed(2) ?? "0.00"}',
                  //       ),
                  //     ],
                  //   ),
                  // ),
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.yellow[50],
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 12,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.symmetric(
                    vertical: 28,
                    horizontal: 16,
                  ),
                  child: Column(
                    children: [
                      ScaleTransition(
                        scale: Tween(begin: 1.0, end: 0.96).animate(
                          CurvedAnimation(
                            parent: _pulseController,
                            curve: Curves.easeInOut,
                          ),
                        ),
                        child: Container(
                          width: 120,
                          height: 120,
                          decoration: const BoxDecoration(
                            color: Color(0xFFF7E9B8),
                            shape: BoxShape.circle,
                          ),
                          child: const Center(
                            child: Icon(
                              Icons.nfc,
                              size: 56,
                              color: Colors.black87,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        _isProcessing
                            ? 'Processing...'
                            : 'Place your phone near terminal',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: Colors.black87,
                          height: 1.15,
                        ),
                      ),
                      if (_isProcessing) ...[
                        const SizedBox(height: 12),
                        const CircularProgressIndicator(),
                      ],
                      if (_status.isNotEmpty && _status != 'IDLE') ...[
                        const SizedBox(height: 12),
                        Text(_status, style: const TextStyle(fontSize: 14)),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isProcessing
                        ? null
                        : () async {
                            final proceed = await showDialog<bool>(
                              context: context,
                              builder: (c) => AlertDialog(
                                title: const Text('Confirm Transaction'),
                                content: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Amount: ${transferData?.amount.toStringAsFixed(2) ?? "0.00"}',
                                    ),
                                    Text(
                                      'To: ${transferData?.firstName ?? ''} ${transferData?.lastName ?? ''}',
                                    ),
                                    Text(
                                      'Phone: ${transferData?.phoneNumber ?? ''}',
                                    ),
                                  ],
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(c, false),
                                    child: const Text('Cancel'),
                                  ),
                                  TextButton(
                                    onPressed: () => Navigator.pop(c, true),
                                    child: const Text('Proceed'),
                                  ),
                                ],
                              ),
                            );
                            if (proceed == true) await _onConfirmAndStart();
                          },
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: Text(
                      _isProcessing
                          ? 'Processing...'
                          : 'Confirm & Tap NFC to Pay',
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: _isProcessing
                        ? null
                        : () => Navigator.pop(context),
                    child: const Text('Cancel Transaction'),
                  ),
                ),
                const SizedBox(height: 44),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// import 'package:flutter/material.dart';
// import 'package:momoapp/components/cards/card_register_screen.dart';
// import 'package:momoapp/components/toolbar.dart';
// import 'package:momoapp/model/transaction_data.dart';
// import 'package:momoapp/utils/app_strings.dart';

// class NfcTransferScreen extends StatefulWidget {
//   const NfcTransferScreen({super.key});

//   @override
//   State<NfcTransferScreen> createState() => _NfcTransferScreenState();
// }

// class _NfcTransferScreenState extends State<NfcTransferScreen>
//     with SingleTickerProviderStateMixin {
//   // NFC Transfer selected
//   late final AnimationController _pulseController;
//   TransactionData? transferData;

//   @override
//   void initState() {
//     super.initState();
//     _pulseController = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 1400),
//       lowerBound: 0.92,
//       upperBound: 1.0,
//     )..repeat(reverse: true);
//   }

//   @override
//   void dispose() {
//     _pulseController.dispose();
//     super.dispose();
//   }

//   void _onCancel() {
//     ScaffoldMessenger.of(context).showSnackBar(
//       const SnackBar(content: Text(AppStrings.transactionCancelled)),
//     );
//   }

//   @override
//   void didChangeDependencies() {
//     super.didChangeDependencies();
//     final args = ModalRoute.of(context)?.settings.arguments;
//     if (args is TransactionData) {
//       transferData = args; // save the data
//     } else {
//       transferData = null; // no data passed
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     const horizontalPadding = 20.0;
//     return Scaffold(
//       appBar: Toolbar(
//         title: AppStrings.nfcTransfer,
//         backgroundColor: Colors.transparent,
//         actions: [
//           IconButton(
//             onPressed: () {},
//             icon: const Icon(Icons.notifications_none, color: Colors.black54),
//           ),
//         ],
//         leading: const SizedBox.shrink(),
//       ),

//       body: SafeArea(
//         child: SingleChildScrollView(
//           child: Padding(
//             padding: const EdgeInsets.symmetric(horizontal: horizontalPadding),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.center,
//               children: [
//                 const SizedBox(height: 6),
//                 SizedBox(
//                   height: 100,
//                   child: CustomCard(
//                     child: Column(
//                       mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                       children: [
//                         Row(
//                           mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                           children: [
//                             Text(
//                               'Sending to: ${transferData!.firstName} ${transferData!.lastName}',
//                             ),
//                             Text('Phone: ${transferData!.phoneNumber}'),
//                           ],
//                         ),
//                         Text(
//                           'Amount: ${transferData!.amount.toStringAsFixed(2)}',
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),

//                 const SizedBox(height: 6),
//                 // Large pale-yellow rounded card with circular icon
//                 Container(
//                   width: double.infinity,
//                   decoration: BoxDecoration(
//                     color: Colors.yellow[50],
//                     borderRadius: BorderRadius.circular(14),
//                     boxShadow: [
//                       BoxShadow(
//                         color: Colors.black.withOpacity(0.04),
//                         blurRadius: 12,
//                         offset: const Offset(0, 8),
//                       ),
//                     ],
//                   ),
//                   padding: const EdgeInsets.symmetric(
//                     vertical: 28,
//                     horizontal: 16,
//                   ),
//                   child: Column(
//                     children: [
//                       // Circular yellow disk with WiFi/NFC icon and subtle pulse
//                       ScaleTransition(
//                         scale: Tween(begin: 1.0, end: 0.96).animate(
//                           CurvedAnimation(
//                             parent: _pulseController,
//                             curve: Curves.easeInOut,
//                           ),
//                         ),
//                         child: Container(
//                           width: 120,
//                           height: 200,
//                           decoration: const BoxDecoration(
//                             color: Color(0xFFF7E9B8),
//                             shape: BoxShape.circle,
//                           ),
//                           child: const Center(
//                             child: Icon(
//                               Icons.wifi_rounded,
//                               size: 75,
//                               color: Colors.black87,
//                             ),
//                           ),
//                         ),
//                       ),

//                       const SizedBox(height: 18),
//                       const Text(
//                         AppStrings.placeYourPhoneNearTerminal,
//                         textAlign: TextAlign.center,
//                         style: TextStyle(
//                           fontSize: 18,
//                           fontWeight: FontWeight.w800,
//                           color: Colors.black87,
//                           height: 1.15,
//                         ),
//                       ),
//                       SizedBox(height: 18),
//                     ],
//                   ),
//                 ),

//                 const SizedBox(height: 20),

//                 // Transaction Status card
//                 Container(
//                   width: double.infinity,
//                   decoration: BoxDecoration(
//                     color: Colors.white,
//                     borderRadius: BorderRadius.circular(12),
//                     boxShadow: [
//                       BoxShadow(
//                         color: Colors.black.withOpacity(0.03),
//                         blurRadius: 8,
//                         offset: const Offset(0, 6),
//                       ),
//                     ],
//                   ),
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: 16,
//                     vertical: 18,
//                   ),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Row(
//                         children: [
//                           Container(
//                             padding: const EdgeInsets.all(6),
//                             decoration: const BoxDecoration(
//                               color: Color(0xFFFFF3D9),
//                               shape: BoxShape.circle,
//                             ),
//                             child: const Icon(
//                               Icons.receipt_long,
//                               size: 18,
//                               color: Colors.black87,
//                             ),
//                           ),
//                           const SizedBox(width: 10),
//                           const Text(
//                             AppStrings.transactionStatus,
//                             style: TextStyle(
//                               fontSize: 16,
//                               fontWeight: FontWeight.w700,
//                               color: Colors.black87,
//                             ),
//                           ),
//                         ],
//                       ),
//                       const SizedBox(height: 12),
//                       Padding(
//                         padding: const EdgeInsets.all(10.0),
//                         child: const Text(
//                           AppStrings.holdPhoneNearTheOther,
//                           style: TextStyle(
//                             fontSize: 16,
//                             color: Colors.black87,
//                             height: 1.35,
//                           ),
//                         ),
//                       ),
//                       const SizedBox(height: 12),

//                       // Green status line
//                       Row(
//                         children: [
//                           Icon(
//                             Icons.circle,
//                             size: 15,
//                             color: Colors.green.shade600,
//                           ),
//                           const SizedBox(width: 8),
//                           Expanded(
//                             child: Text(
//                               AppStrings.readyToScanForPayment,
//                               style: TextStyle(
//                                 fontSize: 16,
//                                 color: Colors.green.shade700,
//                                 fontWeight: FontWeight.w600,
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),

//                       const SizedBox(height: 18),

//                       // Cancel Transaction - outlined button
//                       SizedBox(
//                         width: double.infinity,
//                         child: OutlinedButton(
//                           onPressed: _onCancel,
//                           style: OutlinedButton.styleFrom(
//                             side: BorderSide(
//                               color: Colors.grey.shade400,
//                               width: 1.2,
//                             ),
//                             shape: RoundedRectangleBorder(
//                               borderRadius: BorderRadius.circular(8),
//                             ),
//                             padding: const EdgeInsets.symmetric(vertical: 12),
//                             backgroundColor: Colors.white,
//                           ),
//                           child: const Text(
//                             AppStrings.cancelTransaction,
//                             style: TextStyle(
//                               color: Colors.black87,
//                               fontSize: 15,
//                               fontWeight: FontWeight.w600,
//                             ),
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),

//                 const SizedBox(height: 36),

//                 // Spacer so bottom nav doesn't overlap
//                 const SizedBox(height: 44),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
