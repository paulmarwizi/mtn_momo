import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:momoapp/firebase_options.dart';
import 'package:momoapp/routes/routes.dart';
import 'package:momoapp/utils/app_strings.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      // home: FingerprintPage(),
      initialRoute: AppStrings.splashScreenRoute,
      routes: Routes.routes,
      theme: ThemeData(brightness: Brightness.light),
    );
  }
}
