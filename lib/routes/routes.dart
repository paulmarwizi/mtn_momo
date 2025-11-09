import 'package:flutter/material.dart';
import 'package:momoapp/screens/edit_screen.dart';
import 'package:momoapp/screens/main_screen.dart';
import 'package:momoapp/screens/nfc_screen.dart';
import 'package:momoapp/screens/payment_links.dart';
import 'package:momoapp/screens/pin_code_screen.dart';
import 'package:momoapp/screens/profile.dart';
import 'package:momoapp/screens/qr_code.dart';
import 'package:momoapp/screens/register_details.dart';
import 'package:momoapp/screens/register_phone.dart';
import 'package:momoapp/screens/send_money.dart';
import 'package:momoapp/screens/settings.dart';
import 'package:momoapp/screens/splash_screen.dart';
import 'package:momoapp/screens/transactions.dart';
import 'package:momoapp/screens/transactions_two.dart';
import 'package:momoapp/screens/verification.dart';
import 'package:momoapp/utils/app_strings.dart';

class Routes {
  static Map<String, WidgetBuilder> routes = {
    AppStrings.splashScreenRoute: (context) => SplashScreen(),
    AppStrings.mainScreenRoute: (context) => MainPage(),
    AppStrings.verificationScreenRoute: (context) => VerificationScreen(),
    AppStrings.transactionScreenRoute: (context) => MyTransactionsScreen(),
    AppStrings.enterPinScreenRoute: (context) => PinCodeWidget(),
    AppStrings.transactionTwoScreenRoute: (context) =>
        TransactionsHistoryScreen(),
    AppStrings.settingsScreenRoute: (context) => SettingsScreen(),
    AppStrings.sendMoneyScreenRoute: (context) => SendMoneyScreen(),
    AppStrings.registerPhoneScreenRoute: (context) => RegisterPhoneScreen(),
    AppStrings.registerDetailsScreenRoute: (context) => RegisterDetailsScreen(),
    AppStrings.profileScreenRoute: (context) => MyProfileScreen(),
    AppStrings.qrcodeScreenRoute: (context) => QRCodeScreen(),
    AppStrings.paymentLinkScreenRoute: (context) => PaymentLinkScreen(),
    AppStrings.nfcScreenRoute: (context) => NfcTransferScreen(),
    AppStrings.editScreenRoute: (context) => EditProfileScreen(),
  };
}
