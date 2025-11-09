import 'package:country_picker/country_picker.dart';
import 'package:flutter/material.dart';
import 'package:momoapp/utils/app_strings.dart';


 Country selectedCountry = Country(
    phoneCode: AppStrings.phoneCode,
    countryCode: AppStrings.countryCode,
    e164Sc: 0,
    geographic: true,
    level: 1,
    name: AppStrings.name,
    example: AppStrings.countryCode,
    displayName: AppStrings.name,
    displayNameNoCountryCode: AppStrings.countryCode,
    e164Key: '',
  );
class CustomPhoneTextFormField extends StatelessWidget {
  final TextEditingController phoneController;
  final Function(String)? onChanged;
  final Function()? onTap;
  const CustomPhoneTextFormField({
    super.key,
    required this.phoneController,
    required this.onChanged, required this.onTap,
  });

 

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: phoneController,
      cursorColor: Colors.amberAccent,
      onChanged: onChanged,

      // (value) {
      //   setState(() {
      //     phoneController.text = value;
      //   });
      // },
      decoration: InputDecoration(
        hintText: AppStrings.enterNumber,
        hintStyle: TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 17,
          height: 2.5,
        ),
        prefixIcon: GestureDetector(
             onTap: onTap,
          child: Container(
            padding: EdgeInsets.all(8.0),
            child: Text(
              '${selectedCountry.flagEmoji} +${selectedCountry.phoneCode}',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
            ),
          ),
       
          
          // () {
          //   showCountryPicker(
          //     context: context,
          //     countryListTheme: const CountryListThemeData(
          //       bottomSheetHeight: 550,
          //     ),
          //     onSelect: (value) {
          //       setState(() {
          //         selectedCountry = value;
          //       });
          //     },
          //   );
          // },
        ),
        suffixIcon: phoneController.text.length == 9
            ? Container(
                margin: EdgeInsets.all(6),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.green,
                ),
                child: Icon(Icons.done_rounded, color: Colors.white),
              )
            : null,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(8)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(8)),
          borderSide: BorderSide(color: Colors.black12),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(8)),
          borderSide: BorderSide(color: Colors.black12),
        ),
      ),
    );
  }
}
