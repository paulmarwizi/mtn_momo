import 'package:flutter/material.dart';
import 'package:momoapp/utils/app_strings.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Spacer(),
          Text(AppStrings.welcome),

          Image.asset(
            'assets/images/mtn-logo-design.png',
            width: 300,
            height: 300,
          ),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(AppStrings.pressToContinue),
              Align(
                alignment: Alignment.bottomRight,
                child: TextButton(
                  onPressed: () {
                    Navigator.of(
                      context,
                    ).pushReplacementNamed(AppStrings.registerDetailsScreenRoute);
                  },
                  child: Icon(Icons.navigate_next_sharp),
                ),
              ),
            ],
          ),
          Spacer(),
        ],
      ),
    );
  }
}
