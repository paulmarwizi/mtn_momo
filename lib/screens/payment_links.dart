// payment_link_screen.dart
import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:momoapp/components/buttons/elevated_button.dart';
import 'package:momoapp/components/general_text_form_field.dart';
import 'package:momoapp/components/toolbar.dart';
import 'package:momoapp/screens/pin_code_screen.dart';
import 'package:momoapp/utils/app_strings.dart';
import 'package:share_plus/share_plus.dart';

class PaymentLinkScreen extends StatefulWidget {
  const PaymentLinkScreen({super.key});

  @override
  State<PaymentLinkScreen> createState() => _PaymentLinkScreenState();
}

class _PaymentLinkScreenState extends State<PaymentLinkScreen> {
  static const String backendUrl =
      'https://cloque-sovranly-bobbye.ngrok-free.dev';

  final GlobalKey<FormState> _formKey =
      GlobalKey<FormState>(); // ✅ Added form key
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _recipientController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();

  String? _referenceId;
  String _status = 'UNKNOWN';
  String? _generatedLink;
  bool _userInputInitialized = false;

  Timer? _pollTimer;
  Timer? _countdownTimer;
  int _countdownSeconds = 30;
  bool _isAutoCancelled = false;
  bool _isLoading = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<dynamic, dynamic>?;
    if (args != null && args['referenceId'] != null && !_userInputInitialized) {
      _referenceId = args['referenceId'].toString();

      _amountController.text = args['amount'] ?? '';
      _recipientController.text = args['recipientPhone'] ?? '';
      _noteController.text = args['note'] ?? '';
      _status = args['status'] ?? 'PENDING';
      _userInputInitialized = true;

      // Mark as initialized
      _fetchTransactionAndStartPolling(); // Start polling for status

      // Start polling only to update status
      _fetchTransactionAndStartPolling();
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Missing referenceId')));
    }
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    _countdownTimer?.cancel();
    _amountController.dispose();
    _recipientController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<bool> verifyPin(String pin) async {
    const storedPin = "1234"; // temporary
    return pin == storedPin;
  }

  Future<void> _fetchTransactionOnce() async {
    if (_referenceId == null) return;
    try {
      final resp = await http.get(
        Uri.parse('$backendUrl/transaction/$_referenceId'),
        headers: {'Content-Type': 'application/json'},
      );

      if (resp.statusCode == 200) {
        final data = jsonDecode(resp.body);

        setState(() {
          // Only populate input fields once
          if (!_userInputInitialized) {
            _amountController.text = data['amount']?.toString() ?? '';
            _recipientController.text = data['payer_number']?.toString() ?? '';
            _noteController.text = data['note']?.toString() ?? '';
            _userInputInitialized = true;
          }

          // Always update status
          _status = data['status']?.toString() ?? _status;
        });
      } else {
        final msg = resp.body.isNotEmpty
            ? resp.body
            : 'Failed to fetch transaction';
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(msg)));
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  void _startPollingAndCountdown() {
    _pollTimer?.cancel();
    _countdownTimer?.cancel();
    _countdownSeconds = 30;
    _isAutoCancelled = false;

    _pollTimer = Timer.periodic(const Duration(seconds: 5), (_) async {
      await _fetchTransactionOnce();
      if (_status == 'SUCCESSFUL') {
        _pollTimer?.cancel();
        _countdownTimer?.cancel();
      }
    });

    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() => _countdownSeconds--);
      if (_countdownSeconds <= 0) {
        _countdownTimer?.cancel();
        _pollTimer?.cancel();
        _autoCancelTransaction();
      }
    });
  }

  Future<void> _fetchTransactionAndStartPolling() async {
    await _fetchTransactionOnce();
    if (_status == 'PENDING' || _status == 'PENDING_INIT') {
      _startPollingAndCountdown();
    }
  }

  Future<void> _retryNow() async {
    setState(() => _isLoading = true);
    await _fetchTransactionOnce();
    if (_status == 'PENDING') _startPollingAndCountdown();
    setState(() => _isLoading = false);
  }

  Future<void> _autoCancelTransaction() async {
    if (_referenceId == null) return;
    setState(() => _isAutoCancelled = true);
    try {
      final resp = await http.post(
        Uri.parse('$backendUrl/cancel-payment/$_referenceId'),
        headers: {'Content-Type': 'application/json'},
      );
      if (resp.statusCode == 200) {
        setState(() => _status = 'FAILED');
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Transaction auto-cancelled (timed out)'),
          ),
        );
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Cancel failed: ${resp.body}')));
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Cancel error: $e')));
    }
  }

  Future<void> _generateLink() async {
    if (_referenceId == null) return;
    print('link clicked');
    final amount = _amountController.text.trim();
    final phone = _recipientController.text.trim();
    final note = _noteController.text.trim();

    if (amount.isEmpty || phone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Amount and recipient required')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final response = await http.get(
        Uri.parse('$backendUrl/generate-payment-link/$_referenceId'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200 ||
          response.statusCode == 201 ||
          response.statusCode == 202) {
        final data = jsonDecode(response.body);
        setState(() {
          _generatedLink = data['link'] ?? '';
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Payment link generated successfully')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to generate link: ${response.body}')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error generating link: $e')));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _copyLink() async {
    if (_generatedLink == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('No link yet')));
      return;
    }
    await Clipboard.setData(ClipboardData(text: _generatedLink!));
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Link copied')));
  }

  Future<void> _shareLink() async {
    if (_generatedLink == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('No link yet')));
      return;
    }
    await Share.share('Pay link: $_generatedLink');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: Toolbar(
        title: AppStrings.paymentLinkTransfer,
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
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 18),
              const Text(
                AppStrings.initiatePaymentLink,
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 10),
              const Text(
                AppStrings.enterAmountAndRecipientDetails,
                style: TextStyle(fontSize: 14, color: Colors.black54),
              ),
              const SizedBox(height: 22),
              Form(
                key: _formKey,
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 10,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 18,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Transaction Details',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Amount',
                        style: TextStyle(fontSize: 13, color: Colors.black54),
                      ),
                      const SizedBox(height: 8),
                      CustomTextFormField(
                        controller: _amountController,
                        readOnly: true,
                        enabled: false,
                        hintText: 'e.g., 50.00',
                        validatorText: '',
                        errorText: '',
                        hint: null,
                      ),
                      const SizedBox(height: 18),
                      const Text(
                        'Recipient',
                        style: TextStyle(fontSize: 13, color: Colors.black54),
                      ),
                      const SizedBox(height: 8),
                      CustomTextFormField(
                        controller: _recipientController,
                        readOnly: true,
                        enabled: false,
                        keyboardType: TextInputType.number,
                        hintText: 'e.g., +260 ...',
                        validatorText: '',
                        errorText: '',
                        hint: null,
                      ),
                      const SizedBox(height: 18),
                      const Text(
                        'Note',
                        style: TextStyle(fontSize: 13, color: Colors.black54),
                      ),
                      const SizedBox(height: 8),
                      CustomTextFormField(
                        controller: _noteController,
                        readOnly: true,
                        enabled: false,
                        hintText: 'Note',
                        validatorText: '',
                        errorText: '',
                        hint: null,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Text(
                    'Status: ',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    _status,
                    style: TextStyle(
                      fontSize: 14,
                      color: _status == 'SUCCESSFUL'
                          ? Colors.green
                          : Colors.orange,
                    ),
                  ),
                  if (_status == 'PENDING' || _status == 'PENDING_INIT') ...[
                    const SizedBox(width: 12),
                    Text(
                      'Timeout in: $_countdownSeconds s',
                      style: const TextStyle(fontSize: 13),
                    ),
                  ],
                  const Spacer(),
                  ElevatedButton(
                    onPressed: _isLoading ? null : _retryNow,
                    child: _isLoading
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Retry'),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              if (_generatedLink != null && _generatedLink!.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsets.only(bottom: 12.0),
                  child: Row(
                    children: [
                      Expanded(
                        child: SelectableText(
                          _generatedLink!,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.blue.shade700,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: _copyLink,
                        icon: const Icon(Icons.copy_outlined),
                      ),
                    ],
                  ),
                ),
              ],
              CustomElevatedButton(
                height: 54,
                cornerRadiusOfButton: 6,
                onPressed: () async {
                  print('clicked pin');

                  if (!(_status == 'SUCCESSFUL' &&
                      !_isAutoCancelled &&
                      !_isLoading)) {
                    return; // button looks active but conditions not met
                  }

                  // Step 1: open PIN screen
                  final pin = await Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const PinCodeWidget()),
                  );

                  if (pin == null) return; // user backed out

                  // Step 2: verify PIN
                  final isValid = await verifyPin(pin);
                  if (!isValid) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Incorrect PIN ❌")),
                    );
                    return;
                  }

                  // Step 3: now generate link ✅
                  await _generateLink();
                },
                // disable button if status not success
                foregroundColor: Colors.black87,
                backgroundColor: const Color(0xFFF2C200),
                titleOfButton: 'Generate Payment Link',
                horizontalSymmetricPadding: 10,
                fontWeight: FontWeight.w700,
                verticalSymmetricPadding: 4,
                fontSize: 16,
              ),

              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _customInkWell(
                    title: 'Copy Link',
                    icon: Icons.copy_outlined,
                    onTap: _copyLink,
                  ),
                  const SizedBox(width: 24),
                  _customInkWell(
                    title: 'Share Link',
                    icon: Icons.share_outlined,
                    onTap: _shareLink,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _customInkWell({
    required String title,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.black54),
        borderRadius: BorderRadius.circular(8),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
          child: Row(
            children: [
              Icon(icon, size: 20, color: Colors.black54),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(fontSize: 13, color: Colors.black54),
              ),
            ],
          ),
        ),
      ),
    );
  }
}




// import 'dart:convert';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:http/http.dart' as http;
// import 'package:momoapp/components/buttons/elevated_button.dart';
// import 'package:momoapp/components/general_text_form_field.dart';
// import 'package:momoapp/components/toolbar.dart';
// import 'package:momoapp/model/transaction_data.dart';
// import 'package:momoapp/utils/app_strings.dart';
// import 'package:share_plus/share_plus.dart';

// class PaymentLinkScreen extends StatefulWidget {
//   const PaymentLinkScreen({super.key});

//   @override
//   State<PaymentLinkScreen> createState() => _PaymentLinkScreenState();
// }

// class _PaymentLinkScreenState extends State<PaymentLinkScreen> {
//   final _firestore = FirebaseFirestore.instance;
//   final _formKey = GlobalKey<FormState>();
//   final _amountController = TextEditingController();
//   final _recipientController = TextEditingController();

//   String? _generatedLink;

//   Future<void> _sendToFirestore() async {
//     try {
//       final _credential = await _firestore.collection('recipientInfo').add({
//         'amount': _amountController.text.trim(),
//         'recipient_phone': _recipientController.text.trim(),
//         'createdAt': FieldValue.serverTimestamp(),
//         // 'txnId':
//       });
//       print(_credential);
//     } on FirebaseException catch (e) {
//       SnackBar(content: Text('${e.message}'));
//     }
//   }
//  late String referenceId;
//   @override
//   void didChangeDependencies() {
//     super.didChangeDependencies();
//     final args =
//         ModalRoute.of(context)?.settings.arguments as Map<dynamic, dynamic>?;

   
//     if (args != null) {
//       // only set once
//       if ((_amountController.text.trim()).isEmpty &&
//           (_recipientController.text).isEmpty) {
//         final String argAmount = (args['amount'] ?? '').toString();
//         final String argPhone = (args['recipientPhone'] ?? '').toString();
//         final String argNote = (args['note'] ?? '').toString();
//         final String argReference = (args['referenceId'] ?? '').toString();
//         final String argLink = (args['generatedLink'] ?? '').toString();
//         referenceId = args['referenceId'];
//         // Populate controllers & local variables
//         _amountController.text = argAmount;
//         _recipientController.text = argPhone;
//         note = argNote;
//         referenceId = argReference;
//         _generatedLink = argLink;
//         // no network calls here
//       }
//     }
//   }

//   @override
//   void dispose() {
//     _amountController.dispose();
//     _recipientController.dispose();
//     super.dispose();
//   }

//   late String amount;
//   late String recipientPhone;
//   String? note;

//   Future<void> _fetchGeneratedLink(String referenceId) async {
//     try {
//       final response = await http.get(
//         Uri.parse(
//           'https://cloque-sovranly-bobbye.ngrok-free.dev/confirm-payment/$referenceId',
//         ),
//         headers: {'Content-Type': 'application/json'},
//       );

//       if (response.statusCode == 200) {
//         final data = jsonDecode(response.body);
//         setState(() {
//           _amountController.text = data['amount'] ?? '';
//           _recipientController.text = data['phone'] ?? '';
//           note = data['payerMessage'] ?? '';
//           _generatedLink = data['link'] ?? '';
//         });
//       } else {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(content: Text('Failed to fetch link data')),
//         );
//       }
//     } catch (e) {
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text('Error: $e')));
//     }
//   }



//   void _confirmAndGenerateLink() async {

//   final response = await http.post(
//     Uri.parse('https://cloque-sovranly-bobbye.ngrok-free.dev/generate-payment-link'),
//     headers: {'Content-Type': 'application/json'},
//     body: jsonEncode({
//       'referenceId': referenceId,
//     }),
//   );

//   if (response.statusCode == 200) {
//     final data = jsonDecode(response.body);

//     setState(() {
//       _generatedLink = data['link'];
//     });
//   }
// }


//   // Future<void> _generatePaymentLink() async {
//   //   final response = await http.post(
//   //     Uri.parse(
//   //       'https://cloque-sovranly-bobbye.ngrok-free.dev/generate-link-qr',
//   //     ),
//   //     headers: {'Content-Type': 'application/json'},
//   //     body: jsonEncode({
//   //       'amount': amount,
//   //       'phone': recipientPhone,
//   //       'note': note ?? '',
//   //     }),
//   //   );
//   //   if (response.statusCode == 200) {
//   //     final data = jsonDecode(response.body);
//   //     setState(() {
//   //       _generatedLink = data['link'];
//   //     });
//   //   } else {
//   //     // show error
//   //   }
//   // }

//   void _createPaymentLink() async {
//     if (_formKey.currentState!.validate()) {
//       final amount = _amountController.text.trim();
//       final recipient = _recipientController.text.trim();
//       final response = await http.post(
//         Uri.parse(
//           'https://cloque-sovranly-bobbye.ngrok-free.dev/make-payment/$referenceId',
//         ),
//         headers: {'Content-Type': 'application/json'},
//         body: jsonEncode({
//           'amount': amount,
//           'phone': recipient,
//           'note': '', // optional note
//         }),
//       );

//       if (response.statusCode == 200 ||
//           response.statusCode == 201 ||
//           response.statusCode == 202) {
//         final data = jsonDecode(response.body);
//         final link = data['link']; // <-- use link from backend
//         setState(() {
//           _generatedLink = link;
//         });

//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text(AppStrings.paymentLinkCreated),
//             backgroundColor: Colors.green.shade600,
//           ),
//         );

//         _sendToFirestore();
//       } else {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('Failed to generate link. Try again.'),
//             backgroundColor: Colors.red.shade600,
//           ),
//         );
//       }
//     }
//   }

//   Future<void> _copyLink() async {
//     if (_generatedLink == null) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text(AppStrings.pleaseCreateLinkFirst)),
//       );
//       return;
//     }

//     await Clipboard.setData(ClipboardData(text: _generatedLink!));
//     ScaffoldMessenger.of(
//       // ignore: use_build_context_synchronously
//       context,
//     ).showSnackBar(const SnackBar(content: Text(AppStrings.linkCopied)));
//   }

//   Future<void> _shareLink() async {
//     if (_generatedLink == null) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text(AppStrings.pleaseCreateLinkFirst)),
//       );
//       return;
//     }
//     await Share.share('${AppStrings.hereIsYourLink} $_generatedLink');
//   }

//   @override
//   Widget build(BuildContext context) {
//     final double horizontalPadding = 20;
//     return Scaffold(
//       appBar: Toolbar(
//         title: AppStrings.paymentLinkTransfer,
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
//             padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Divider(height: 12),
//                 const SizedBox(height: 18),
//                 const Text(
//                   AppStrings.initiatePaymentLink,
//                   style: TextStyle(
//                     fontSize: 28,
//                     fontWeight: FontWeight.w800,
//                     color: Colors.black87,
//                     height: 1.05,
//                   ),
//                 ),
//                 const SizedBox(height: 10),
//                 const Text(
//                   AppStrings.enterAmountAndRecipientDetails,
//                   style: TextStyle(
//                     fontSize: 14,
//                     color: Colors.black54,
//                     height: 1.4,
//                   ),
//                 ),
//                 const SizedBox(height: 22),

//                 Form(
//                   key: _formKey,
//                   child: Container(
//                     width: double.infinity,
//                     decoration: BoxDecoration(
//                       color: Colors.white,
//                       borderRadius: BorderRadius.circular(12),
//                       boxShadow: [
//                         BoxShadow(
//                           color: Colors.black.withOpacity(0.04),
//                           blurRadius: 10,
//                           offset: const Offset(0, 6),
//                         ),
//                       ],
//                     ),
//                     padding: const EdgeInsets.symmetric(
//                       horizontal: 16,
//                       vertical: 18,
//                     ),
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         const Text(
//                           AppStrings.transactionDetails,
//                           style: TextStyle(
//                             fontSize: 16,
//                             fontWeight: FontWeight.w700,
//                             color: Colors.black87,
//                           ),
//                         ),

//                         Divider(indent: 4, endIndent: 10, height: 50),

//                         // Amount
//                         const Text(
//                           AppStrings.amount,
//                           style: TextStyle(
//                             fontSize: 13,
//                             color: Colors.black54,
//                             fontWeight: FontWeight.w600,
//                           ),
//                         ),
//                         const SizedBox(height: 8),

//                         CustomTextFormField(
//                           controller: _amountController,
//                           readOnly: true,
//                           enabled: false,
//                           hintText: 'e.g., 50.00',
//                           validatorText: AppStrings.pleaseEnterAmount,
//                           errorText: AppStrings.enterValidAmount,
//                           hint: null,
//                         ),
//                         const SizedBox(height: 18),

//                         // Recipient Details
//                         const Text(
//                           AppStrings.recipientDetails,
//                           style: TextStyle(
//                             fontSize: 13,
//                             color: Colors.black54,
//                             fontWeight: FontWeight.w600,
//                           ),
//                         ),
//                         const SizedBox(height: 8),
//                         CustomTextFormField(
//                           controller: _recipientController,
//                           readOnly: true,
//                           enabled: false,
//                           keyboardType: TextInputType.number,
//                           hintText: 'e.g. +260 123 456 789',
//                           validatorText: AppStrings.pleaseEnterRecipientDetails,
//                           errorText: AppStrings.pleaseEnterRecipientDetails,
//                           hint: null,
//                         ),
//                         const SizedBox(height: 18),
//                       ],
//                     ),
//                   ),
//                 ),

//                 const SizedBox(height: 28),
//                 const SizedBox(height: 8),

//                 if (_generatedLink != null && _generatedLink!.isNotEmpty) ...[
//                   Padding(
//                     padding: const EdgeInsets.only(bottom: 12.0),
//                     child: Row(
//                       children: [
//                         Expanded(
//                           child: SelectableText(
//                             _generatedLink!,
//                             style: TextStyle(
//                               fontSize: 14,
//                               color: Colors.blue.shade700,
//                               decoration: TextDecoration.underline,
//                             ),
//                           ),
//                         ),
//                         IconButton(
//                           onPressed: () async {
//                             await Clipboard.setData(
//                               ClipboardData(text: _generatedLink!),
//                             );
//                             ScaffoldMessenger.of(context).showSnackBar(
//                               const SnackBar(
//                                 content: Text(AppStrings.linkCopied),
//                               ),
//                             );
//                           },
//                           icon: const Icon(Icons.copy_outlined),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ],

//                 // Create Payment Link Button
//                 CustomElevatedButton(
//                   height: 54,
//                   cornerRadiusOfButton: 6,
//                   onPressed: _createPaymentLink,
//                   foregroundColor: Colors.black87,
//                   backgroundColor: const Color(0xFFF2C200),
//                   titleOfButton: AppStrings.createPaymentLink,
//                   horizontalSymmetricPadding: 10,
//                   fontWeight: FontWeight.w700,
//                   verticalSymmetricPadding: 4,
//                   fontSize: 16,
//                 ),

//                 const SizedBox(height: 14),
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                   children: [
//                     _customInkWell(
//                       title: AppStrings.copyLink,
//                       icon: Icons.copy_outlined,
//                       onTap: _copyLink,
//                     ),
//                     const SizedBox(width: 24),
//                     _customInkWell(
//                       title: AppStrings.shareLink,
//                       icon: Icons.share_outlined,
//                       onTap: _shareLink,
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _customInkWell({
//     required String title,
//     required IconData icon,
//     required VoidCallback onTap,
//   }) {
//     return Container(
//       padding: EdgeInsets.all(8),
//       decoration: BoxDecoration(
//         border: Border.all(color: Colors.black54),
//         borderRadius: BorderRadius.all(Radius.circular(8)),
//       ),
//       child: InkWell(
//         onTap: onTap,
//         borderRadius: BorderRadius.circular(8),
//         child: Padding(
//           padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
//           child: Row(
//             children: [
//               Icon(icon, size: 20, color: Colors.black54),
//               SizedBox(width: 8),
//               Text(
//                 title,
//                 style: TextStyle(fontSize: 13, color: Colors.black54),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
