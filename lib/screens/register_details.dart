import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:momoapp/components/buttons/elevated_button.dart';
import 'package:momoapp/components/circle_avatar.dart';
import 'package:momoapp/components/general_text_form_field.dart';
import 'package:momoapp/components/toolbar.dart';
import 'package:momoapp/utils/app_strings.dart';

enum Gender { none, male, female, other }

class RegisterDetailsScreen extends StatefulWidget {
  const RegisterDetailsScreen({super.key});

  @override
  State<RegisterDetailsScreen> createState() => _RegisterDetailsScreen();
}

class _RegisterDetailsScreen extends State<RegisterDetailsScreen> {
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _phoneNumberController = TextEditingController();
  final _nrcController = TextEditingController();

  final _firestore = FirebaseFirestore.instance;

  Future<void> _submitUserData() async {
    try {
      final data = await _firestore.collection('userInfo').add({
        'first_name': _firstNameController.text.trim(),
        'last_name': _lastNameController.text.trim(),
        'phone_number': _phoneNumberController.text.trim(),
        'nrc_ID': _nrcController.text.trim(),
        // 'gender':
      });
      print(data);
    } on FirebaseException catch (e) {
      SnackBar(content: Text('${e.message}'));
    }
  }

  var gender = Gender.none;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: Toolbar(title: AppStrings.editProfile),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              Stack(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: CustomCircleAvatar(radius: 120),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.amber,
                        borderRadius: BorderRadius.all(Radius.circular(6)),
                      ),
                      child: Icon(Icons.edit, size: 20, color: Colors.black),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 60),
              CustomTextFormField(
                controller: _firstNameController,
                hintText: AppStrings.firstName,
                validatorText: '',
                errorText: '',
                hint: AppStrings.firstName,
              ),
              SizedBox(height: 16),
              CustomTextFormField(
                controller: _lastNameController,
                hintText: AppStrings.lastName,
                validatorText: '',
                errorText: '',
                hint: AppStrings.lastName,
              ),
              SizedBox(height: 16),
              CustomTextFormField(
                controller: _phoneNumberController,
                hintText: AppStrings.phoneNumber,
                validatorText: '',
                errorText: '',
                hint: AppStrings.phoneNumber,
              ),
              SizedBox(height: 16),
              CustomTextFormField(
                controller: _nrcController,
                hintText: AppStrings.nrc,
                validatorText: '',
                errorText: '',
                hint: AppStrings.nrc,
              ),
              SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.only(left: 12, right: 12, top: 6),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.all(Radius.circular(12)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppStrings.gender,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: RadioListTile(
                            title: Text(AppStrings.male),
                            value: Gender.male,
                            visualDensity: const VisualDensity(
                              horizontal: VisualDensity.minimumDensity,
                              vertical: VisualDensity.minimumDensity,
                            ),
                            contentPadding: EdgeInsets.zero,
                            groupValue: gender,
                            onChanged: (value) {
                              setState(() {
                                gender = Gender.male;
                              });
                            },
                          ),
                        ),
                        Expanded(
                          child: RadioListTile(
                            visualDensity: const VisualDensity(
                              horizontal: VisualDensity.minimumDensity,
                              vertical: VisualDensity.minimumDensity,
                            ),
                            title: Text(AppStrings.female),
                            value: Gender.female,
                            contentPadding: EdgeInsets.zero,
                            groupValue: gender,
                            onChanged: (value) {
                              setState(() {
                                gender = Gender.female;
                              });
                            },
                          ),
                        ),
                        Expanded(
                          child: RadioListTile(
                            visualDensity: const VisualDensity(
                              horizontal: VisualDensity.minimumDensity,
                              vertical: VisualDensity.minimumDensity,
                            ),
                            title: Text(AppStrings.other),
                            value: Gender.other,
                            contentPadding: EdgeInsets.zero,
                            groupValue: gender,
                            onChanged: (value) {
                              setState(() {
                                gender = Gender.other;
                              });
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              CustomElevatedButton(
                onPressed: () async {
                  await _submitUserData();
                  Navigator.of(
                    context,
                  ).pushNamed(AppStrings.registerPhoneScreenRoute);
                },
                titleOfButton: 'Save',
                horizontalSymmetricPadding: 10,
                fontWeight: FontWeight.normal,
                verticalSymmetricPadding: 10,
                fontSize: 14,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
