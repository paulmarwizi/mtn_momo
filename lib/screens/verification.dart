import 'package:flutter/material.dart';
import 'package:momoapp/components/buttons/elevated_button.dart';
import 'package:momoapp/components/buttons/text_button.dart';
import 'package:momoapp/components/pinput.dart';
import 'package:momoapp/utils/app_strings.dart';

class VerificationScreen extends StatefulWidget {
  const VerificationScreen({super.key});

  @override
  State<VerificationScreen> createState() => _VerificationScreenState();
}

class _VerificationScreenState extends State<VerificationScreen> {
  final verificationController = TextEditingController();
  final formKey = GlobalKey<FormState>();
  final String _validPin = '1234';

  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              AppStrings.verifyNumber,
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 22),
            ),
            Column(
              children: [
                Text(
                  '+260 766 279 786',
                  style: TextStyle(
                    fontWeight: FontWeight.w500,
                    color: Colors.black87,
                  ),
                ),
                Text(
                  AppStrings.sentVerificationMessage,
                  style: TextStyle(
                    fontWeight: FontWeight.w400,
                    fontSize: 16,
                    color: Colors.black54,
                  ),
                ),
              ],
            ),
            SizedBox(height: 30),
            Form(
              key: formKey,
              child: CustomPinPut(
                controllers: verificationController,
                validPin: _validPin,
              ),
            ),
            SizedBox(height: 30),
            CustomElevatedButton(
              onPressed: () {
                formKey.currentState!.validate()
                    ? Navigator.of(
                        context,
                      ).pushReplacementNamed(AppStrings.mainScreenRoute)
                    : null;
              },
              titleOfButton: AppStrings.verify,
              horizontalSymmetricPadding: 30,
              verticalSymmetricPadding: 10,
              foregroundColor: Colors.black45,
              fontWeight: FontWeight.w600,
              height: 70,
              fontSize: 16,
            ),

            SizedBox(height: 18),
            Text(
              AppStrings.didNotReceiveCode,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w400,
                color: Colors.black87,
              ),
            ),
            CustomTextButton(
              onPressed: () {},
              titleOfButton: AppStrings.resendVerificationCode,
              fontSize: 15,
              fontWeight: FontWeight.w500,
            ),
          ],
        ),
      ),
    );
  }
}
