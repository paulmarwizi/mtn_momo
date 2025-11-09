import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:momoapp/components/buttons/elevated_button.dart';
import 'package:momoapp/components/cards/card_register_screen.dart';
import 'package:momoapp/components/cards/feature_card_sliver_grid.dart';
import 'package:momoapp/components/general_text_form_field.dart';
import 'package:momoapp/components/phone_text_field.dart';
import 'package:momoapp/model/transaction_data.dart';
import 'package:momoapp/screens/pin_code_screen.dart';
import 'package:momoapp/utils/app_strings.dart';

class SendMoneyScreen extends StatefulWidget {
  const SendMoneyScreen({super.key});

  @override
  State<SendMoneyScreen> createState() => _SendMoneyScreenState();
}

class _SendMoneyScreenState extends State<SendMoneyScreen> {
  // Persist controllers and state across rebuilds
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController amountController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();

  String? userName;
  String? lastName;
  bool loading = false;

  static const String backendUrl =
      'https://cloque-sovranly-bobbye.ngrok-free.dev';

  final features = [
    {
      'title': 'NFC Payments',
      'icon': Icons.contactless_outlined,
      'color': Colors.orangeAccent,
      'description': 'Tap to send instantly',
    },
    {
      'title': 'Payment Links',
      'icon': Icons.link_rounded,
      'color': Colors.amberAccent,
      'description': 'Share a link for easy payment',
    },
    {
      'title': 'QR Codes',
      'icon': Icons.qr_code_2,
      'color': Colors.orangeAccent,
      'description': 'Scan recipient\'s QR for quick transfer',
    },
    {
      'title': 'Recent Contacts',
      'icon': Icons.contacts_outlined,
      'color': Colors.amberAccent,
      'description': 'Send to recent recipients',
    },
  ];

  Future<void> _onQRCodeTap() async {
    final phone = phoneController.text.trim();
    final amount = amountController.text.trim();
    final note = _noteController.text.trim();

    // 1️⃣ Validate inputs
    if (phone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter phone number')),
      );
      return;
    }
    if (amount.isEmpty || double.tryParse(amount) == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid amount')),
      );
      return;
    }

    if (!mounted) return;
    setState(() => loading = true);

    try {
      // 2️⃣ Initiate transaction payload
      final payload = {
        "amount": double.parse(amount),
        "payer_number": phone,
        "currency": "EUR",
        "externalId": "txn_${DateTime.now().millisecondsSinceEpoch}",
        "payerMessage": note.isNotEmpty ? note : "Payment",
        "payeeNote": note.isNotEmpty ? note : "Payment",
      };

      final response = await http.post(
        Uri.parse("$backendUrl/initiate-payment"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(payload),
      );

      if (response.statusCode != 200 && response.statusCode != 202) {
        final msg = response.body.isNotEmpty
            ? response.body
            : "Initiate payment failed";
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(msg), backgroundColor: Colors.red),
        );
        return;
      }

      final data = jsonDecode(response.body);
      final referenceId = data["referenceId"] ?? data["reference_id"];
      if (referenceId == null || referenceId.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Failed to get reference id")),
        );
        return;
      }

      // 3️⃣ Prompt for PIN
      final pin = await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const PinCodeWidget()),
      );

      if (pin == null) return; // user backed out

      // 4️⃣ Verify PIN
      final isValid = await verifyPin(pin); // implement your logic
      if (!isValid) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Incorrect PIN ❌")));
        return;
      }

      // 5️⃣ Generate payment link (or use backend response)
      final link = "$backendUrl/preview-payment/$referenceId";

      // 6️⃣ Navigate to QRCodeScreen
      Navigator.pushNamed(
        context,
        AppStrings.qrcodeScreenRoute,
        arguments: {
          'recipientName': '$userName $lastName',
          'amount': amount,
          'referenceId': referenceId,
          'paymentLink': link,
        },
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

    Future<bool> verifyPin(String pin) async {
    const storedPin = "1234"; // temporary
    return pin == storedPin;
  }

  Future<void> _onPaymentLinkTap() async {
    final phone = phoneController.text.trim();
    final amount = amountController.text.trim();
    final note = _noteController.text.trim();

    // Validate inputs
    if (phone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter phone number')),
      );
      return;
    }
    if (amount.isEmpty || double.tryParse(amount) == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid amount')),
      );
      return;
    }

    if (!mounted) return;
    setState(() => loading = true);

    try {
      // 1️⃣ Initiate payment payload
      final payload = {
        "amount": double.parse(amount), // numeric value
        "payer_number": phone, // flat field, not nested
        "currency": "EUR", // optional if backend requires
        "externalId": "txn_${DateTime.now().millisecondsSinceEpoch}",
        "payerMessage": note.isNotEmpty ? note : "Payment",
        "payeeNote": note.isNotEmpty ? note : "Payment",
      };

      // 2️⃣ Send request to backend
      final response = await http.post(
        Uri.parse("$backendUrl/initiate-payment"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(payload),
      );

      if (response.statusCode != 200 && response.statusCode != 202) {
        final msg = response.body.isNotEmpty
            ? response.body
            : "Initiate payment failed";
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(msg), backgroundColor: Colors.red),
        );
        return;
      }

      final data = jsonDecode(response.body);
      final referenceId = data["referenceId"] ?? data["reference_id"];
      if (referenceId == null || referenceId.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Failed to get reference id")),
        );
        return;
      }

      // 3️⃣ Save user input to Firebase (optional)
      // Only if you want persistence
      try {
        // Uncomment and configure Firebase if needed
        await FirebaseFirestore.instance
            .collection('transactions')
            .doc(referenceId)
            .set({
              'amount': amount,
              'recipientPhone': phone,
              'note': note,
              'referenceId': referenceId,
              'status': 'PENDING',
              'createdAt': FieldValue.serverTimestamp(),
            });
      } catch (e) {
        print('Firebase save failed: $e');
      }

      // 4️⃣ Navigate to PaymentLinkScreen, pass user input + referenceId
      Navigator.pushNamed(
        context,
        AppStrings.paymentLinkScreenRoute,
        arguments: {
          'amount': amount,
          'recipientPhone': phone,
          'note': note,
          'referenceId': referenceId,
          'status': 'PENDING', // initially local
        },
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  /// Initiate transaction, then generate preview link, then navigate to PaymentLinkScreen
  // Future<void> _onPaymentLinkTap() async {
  //   final phone = phoneController.text.trim();
  //   final amount = amountController.text.trim();
  //   final note = _noteController.text.trim();

  //   // Validate inputs
  //   if (phone.isEmpty) {
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       const SnackBar(content: Text('Please enter phone number')),
  //     );
  //     return;
  //   }
  //   if (amount.isEmpty || double.tryParse(amount) == null) {
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       const SnackBar(content: Text('Please enter a valid amount')),
  //     );
  //     return;
  //   }

  //   if (!mounted) return;
  //   setState(() => loading = true);

  //   try {
  //     // Prepare payload
  // final payload = {
  //   "amount": double.parse(amount),  // numeric value
  //   "payer_number": phone,           // flat field, not nested
  //   "currency": "EUR",               // optional if backend requires
  //   "externalId": "txn_${DateTime.now().millisecondsSinceEpoch}",
  //   "payerMessage": note.isNotEmpty ? note : "Payment",
  //   "payeeNote": note.isNotEmpty ? note : "Payment",
  // };

  // // final payload = {
  // //   "amount": double.parse(amount), // numeric
  // //   "currency": "EUR",
  // //   "externalId": "txn_${DateTime.now().millisecondsSinceEpoch}",
  // //   "payer": {
  // //     "partyIdType": "MSISDN",
  // //     "partyId": "+260$phone", // must be +260xxxxxxxx
  // //   },
  // //   "payerMessage": note.isNotEmpty ? note : "Payment",
  // //   "payeeNote": note.isNotEmpty ? note : "Payment",
  // // };

  //     // Initiate payment -> backend returns referenceId
  //     final response = await http.post(
  //       Uri.parse("$backendUrl/initiate-payment"),
  //       headers: {"Content-Type": "application/json"},
  //       body: jsonEncode(payload),
  //     );

  //     if (response.statusCode != 200 && response.statusCode != 202) {
  //       final msg = response.body.isNotEmpty ? response.body : "Initiate payment failed";
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         SnackBar(content: Text(msg), backgroundColor: Colors.red),
  //       );
  //       return;
  //     }

  //     final data = jsonDecode(response.body);
  //     final referenceId = data["referenceId"] ?? data["reference_id"];
  //     if (referenceId == null || referenceId.isEmpty) {
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         const SnackBar(content: Text("Failed to get reference id")),
  //       );
  //       return;
  //     }

  //     // Navigate to PaymentLinkScreen with all required arguments
  //     Navigator.pushNamed(
  //       context,
  //       AppStrings.paymentLinkScreenRoute,
  //       arguments: {
  //         'amount': amount,
  //         'recipientPhone': phone,
  //         'note': note,
  //         'referenceId': referenceId,
  //       },
  //     );
  //   } catch (e) {
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red),
  //     );
  //   } finally {
  //     if (mounted) setState(() => loading = false);
  //   }
  // }

  void _verifyUser() {
    _handleVerify();
  }

  /// Searches Firestore for a user with [phoneNumber].
  /// Returns a Map with user data if found, otherwise null.
  Future<Map<String, dynamic>?> getNameOnUserVerification(
    String phoneNumber,
  ) async {
    final number = phoneNumber.trim();
    if (number.isEmpty) return null;

    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('userInfo')
          .where('phone_number', isEqualTo: number)
          .limit(1)
          .get();

      if (snapshot.docs.isNotEmpty) {
        return snapshot.docs.first.data();
      } else {
        return null;
      }
    } on FirebaseException catch (e) {
      // Re-throw or return null and let caller show the message
      throw FirebaseException(plugin: e.plugin, message: e.message);
    }
  }

  // Wrapper called by UI - handles loading and snackbars
  TransactionData? transferData;
  Future<void> _handleVerify() async {
    final number = phoneController.text.trim();

    if (number.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter phone number')),
      );
      return;
    }

    if (mounted) setState(() => loading = true);

    try {
      final data = await getNameOnUserVerification(number);

      if (data != null) {
        final amount = double.tryParse(amountController.text.trim()) ?? 0;
        if (mounted) {
          setState(() {
            userName = data['first_name']?.toString() ?? '';
            lastName = data['last_name']?.toString() ?? '';
            transferData = TransactionData(
              firstName: userName!,
              lastName: lastName!,
              phoneNumber: phoneController.text.trim(),
              amount: amount,
            );
          });
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Found: ${userName ?? ''} ${lastName ?? ''}')),
        );
      } else {
        if (mounted) {
          setState(() {
            userName = null;
            lastName = null;
          });
        }
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('User not found :(')));
      }
    } on FirebaseException catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Firebase error: ${e.message}')));
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  void dispose() {
    phoneController.dispose();
    amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            toolbarHeight: 65,
            floating: true,
            backgroundColor: Colors.white,
            elevation: 5,
            actions: [
              IconButton(
                onPressed: () {},
                icon: const Icon(Icons.notifications_none),
              ),
              const CircleAvatar(),
              const SizedBox(width: 10),
            ],
            flexibleSpace: const FlexibleSpaceBar(
              title: Text(AppStrings.sendMoney),
              centerTitle: true,
            ),
          ),

          // Recipient details card
          SliverPadding(
            padding: const EdgeInsets.only(top: 8, right: 15, left: 15),
            sliver: SliverToBoxAdapter(
              child: CustomCard(
                child: ListTile(
                  tileColor: Colors.white70,
                  title: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Padding(
                        padding: EdgeInsets.only(top: 10.0),
                        child: Text(
                          AppStrings.recipientDetails,
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 18,
                          ),
                        ),
                      ),
                      const Divider(endIndent: 10, indent: 5, height: 40),

                      // Show the found user (single read-only TextField)
                      if (userName != null && lastName != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12.0),
                          child: TextField(
                            readOnly: true,
                            enabled: false,
                            decoration: InputDecoration(
                              labelText: '$userName $lastName',
                              border: const OutlineInputBorder(),
                            ),
                          ),
                        ),

                      // Form with phone and amount
                      Form(
                        key: formKey,
                        child: Column(
                          children: [
                            CustomPhoneTextFormField(
                              phoneController: phoneController,
                              onChanged: (String p1) {},
                              onTap: () {},
                            ),
                            const SizedBox(height: 18),
                            CustomTextFormField(
                              controller: amountController,
                              hintText: 'Enter amount',
                              validatorText: '',
                              errorText: '',
                              hint: 'Enter amount',
                            ),
                            CustomTextFormField(
                              controller: _noteController,
                              hintText: 'Enter your note',
                              validatorText: '',
                              errorText: '',
                              hint: '',
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 10),

                      // Verify button
                      CustomElevatedButton(
                        onPressed: loading ? () {} : _verifyUser,
                        titleOfButton: AppStrings.verifyRecipient,
                        horizontalSymmetricPadding: 4,
                        fontWeight: FontWeight.normal,
                        verticalSymmetricPadding: 8,
                        fontSize: 14,
                        // You can modify the button widget to internally show loading spinner if you want.
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // "Choose Transfer Method" header
          SliverAppBar(
            toolbarHeight: 50,
            pinned: true,
            leading: const SizedBox.shrink(),
            flexibleSpace: const FlexibleSpaceBar(
              title: Align(
                alignment: Alignment.bottomLeft,
                child: Padding(
                  padding: EdgeInsets.only(left: 10.0),
                  child: Text(
                    'Choose Transfer Method',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
              centerTitle: true,
            ),
          ),

          // Feature grid
          if (transferData != null) ...[
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverGrid(
                delegate: SliverChildBuilderDelegate((context, index) {
                  final feature = features[index];
                  return FeatureCard(
                    title: feature['title'] as String,
                    icon: feature['icon'] as IconData,
                    color: feature['color'] as Color,
                    description: feature['description'] as String,
                    onTap: () {
                      switch (feature['title']) {
                        case 'NFC Payments':
                          Navigator.pushNamed(
                            context,
                            AppStrings.nfcScreenRoute,
                            arguments: transferData,
                          );
                          break;
                        case 'Payment Links':

                          // Navigator.pushNamed(
                          //   context,
                          //   AppStrings.paymentLinkScreenRoute,
                          //   arguments: transferData,
                          // );
                          //                           Navigator.push(
                          //   context,
                          //   MaterialPageRoute(
                          //     builder: (_) => PaymentLinkScreen(),
                          //     settings: RouteSettings(
                          //       arguments: {
                          //         'amount': transferData!.amount.toString(),
                          //         'recipientPhone': transferData!.phoneNumber,
                          //         //'note': transferData?.note,
                          //       },
                          //     ),
                          //   ),
                          // );
                          _onPaymentLinkTap();
                          break;
                        case 'QR Codes':
                          _onQRCodeTap();
                          Navigator.pushNamed(
                            context,
                            AppStrings.qrcodeScreenRoute,
                          );
                          break;
                        case 'Recent Contacts':
                          Navigator.pushNamed(
                            context,
                            AppStrings.transactionTwoScreenRoute,
                          );
                          break;
                        default:
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Feature not implemented yet'),
                            ),
                          );
                      }
                    },
                  );
                }, childCount: features.length),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                  childAspectRatio: 1.1,
                ),
              ),
            ),
          ] else if (userName == null || lastName == null) ...[
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text('Verify a recipient to see transfer method'),
              ),
            ),
          ],
          // Send Now button
          SliverToBoxAdapter(
            child: CustomElevatedButton(
              onPressed: () {},
              titleOfButton: '${AppStrings.sendMoney} Now',
              horizontalSymmetricPadding: 14,
              fontWeight: FontWeight.w600,
              verticalSymmetricPadding: 6,
              height: 60,
              fontSize: 16,
              foregroundColor: Colors.black,
              cornerRadiusOfButton: 6,
            ),
          ),
        ],
      ),
    );
  }
}
