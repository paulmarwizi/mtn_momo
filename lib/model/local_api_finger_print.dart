import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';

class LocalAuthApi {
  static final _auth = LocalAuthentication();

  static Future<bool> hasBiometrics() async {
    try {
      return await _auth.canCheckBiometrics;
    } on PlatformException {
      return false;
    }
  }

  static Future<List<BiometricType>> getBiometrics() async {
    try {
      return await _auth.getAvailableBiometrics();
    } on PlatformException {
      return <BiometricType>[];
    }
  }

  static Future<bool> authenticate() async {
    try {
      final authenticated = await _auth.authenticate(
        localizedReason: 'Scan your fingerprint to authenticate',
        biometricOnly: true,           // Only biometric authentication
        sensitiveTransaction: true,    // For sensitive transactions
        persistAcrossBackgrounding: true, // Keep auth active in background
      );
      return authenticated;
    } on PlatformException catch (e) {
      print('Authentication error: $e');
      return false;
    }
  }

  static Future<void> cancelAuthentication() async {
    try {
      await _auth.stopAuthentication();
    } catch (_) {}
  }
}
