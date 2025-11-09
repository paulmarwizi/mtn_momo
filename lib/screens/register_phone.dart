import 'package:country_picker/country_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:momoapp/components/buttons/elevated_button.dart';
import 'package:momoapp/components/cards/card_register_screen.dart';
import 'package:momoapp/utils/app_strings.dart';
import 'package:momoapp/components/phone_text_field.dart';
import 'package:momoapp/components/toolbar.dart';

// ignore: must_be_immutable
class RegisterPhoneScreen extends StatefulWidget {
  const RegisterPhoneScreen({super.key});

  @override
  State<RegisterPhoneScreen> createState() => _RegisterPhoneScreenState();
}

class _RegisterPhoneScreenState extends State<RegisterPhoneScreen> {
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController otpController = TextEditingController();

  final _auth = FirebaseAuth.instance;
  String? verificationId;
  bool codeSent = false;

  Future<void> _sendCode() async {
    await _auth.verifyPhoneNumber(
      verificationCompleted: (PhoneAuthCredential credentials) async {
        await _auth.signInWithCredential(credentials);
      },
      verificationFailed: (FirebaseAuthException e) {
        SnackBar(content: Text('${e.message}'));
      },
      codeSent: (String id, int? resendToken) {
        setState(() {
          verificationId = id;
          codeSent = true;
        });
      },
      codeAutoRetrievalTimeout: (String id) {
        verificationId = id;
      },
    );
    try {} on FirebaseAuth catch (e) {
      print(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: Toolbar(title: AppStrings.signIn),
      body: SingleChildScrollView(
        child: SizedBox(
          height: MediaQuery.of(context).size.height,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 38.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Spacer(),
                Text(
                  AppStrings.getStarted,
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900),
                ),
                Image.asset('assets/images/mtnlogo.png'),
                CustomCard(
                  child: Padding(
                    padding: const EdgeInsets.all(10.0),
                    child: Column(
                      children: [
                        CustomPhoneTextFormField(
                          phoneController: _phoneController,
                          onChanged: (value) {
                            setState(() {
                              _phoneController.text = value;
                            });
                          },
                          onTap: () {
                            showCountryPicker(
                              context: context,
                              countryListTheme: const CountryListThemeData(
                                bottomSheetHeight: 550,
                              ),
                              onSelect: (value) {
                                setState(() {
                                  selectedCountry = value;
                                });
                              },
                            );
                          },
                        ),
                        SizedBox(height: 12),
                        Text(
                          AppStrings.youGetOTP,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                        SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 28),
                CustomElevatedButton(
                  onPressed: () {
                    Navigator.of(
                      context,
                    ).pushReplacementNamed(AppStrings.verificationScreenRoute);
                  },
                  height: 65,
                  titleOfButton: AppStrings.pressToContinue,
                  fontWeight: FontWeight.w500,
                  horizontalSymmetricPadding: 10,
                  verticalSymmetricPadding: 8,
                  fontSize: 14,
                ),
                Spacer(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
