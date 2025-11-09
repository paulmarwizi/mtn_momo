import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:momoapp/components/buttons/elevated_button.dart';
import 'package:momoapp/components/circle_avatar.dart';
import 'package:momoapp/components/general_text_form_field.dart';
import 'package:momoapp/components/toolbar.dart';
import 'package:momoapp/utils/app_strings.dart';

enum Gender { none, male, female, other }

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _phoneNumberController = TextEditingController();
  final _nrcController = TextEditingController();

  // final _firestore = FirebaseFirestore.instance;
  final currentUserUid = FirebaseAuth.instance.currentUser?.uid;

  bool _isEditing = false;

  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchUserData();
  }

  Future<void> _fetchUserData() async {
    try {
      final currentUserPhone = FirebaseAuth.instance.currentUser?.uid;
      if (currentUserPhone == null) return;

      final snapshot = await FirebaseFirestore.instance
          .collection('userInfo')
          .where('phone_number', isEqualTo: currentUserPhone)
          .get();

      if (snapshot.docs.isNotEmpty) {
        final userData = snapshot.docs.first.data();
        setState(() {
          _firstNameController.text = userData['first_name'] ?? '';
          _lastNameController.text = userData['last_name'] ?? '';
          _phoneNumberController.text = userData['phone_number'] ?? '';
          _nrcController.text = userData['nrc_ID'] ?? '';
          _isLoading = false;
        });
      } else {
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      print("Error fetching user data: $e");
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _updateUserData() async {
    try {
      final currentUserPhone = FirebaseAuth.instance.currentUser?.uid;
      if (currentUserPhone == null) return;

      final snapshot = await FirebaseFirestore.instance
          .collection('userInfo')
          .where('phone_number', isEqualTo: currentUserPhone)
          .get();

      if (snapshot.docs.isNotEmpty) {
        final docId = snapshot.docs.first.id;
        await FirebaseFirestore.instance
            .collection('userInfo')
            .doc(docId)
            .update({
              'first_name': _firstNameController.text.trim(),
              'last_name': _lastNameController.text.trim(),
              'phone_number': _phoneNumberController.text.trim(),
              'nrc_ID': _nrcController.text.trim(),
            });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile updated successfully')),
        );
        setState(() {
          _isEditing = false;
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error updating profile: $e')));
    }
  }

  // Future<void> _fetchUserData() async {
  //   final user = FirebaseAuth.instance.currentUser;
  //   if (user != null) {
  //     final doc = await FirebaseFirestore.instance
  //         .collection('userInfo')
  //         .doc(user.uid) // assuming doc ID = UID
  //         .get();
  //     if (doc.exists) {
  //       final data = doc.data()!;
  //       _firstNameController.text = data['first_name'] ?? '';
  //       _lastNameController.text = data['last_name'] ?? '';
  //       _phoneNumberController.text = data['phone_number'] ?? '';
  //       _nrcController.text = data['nrc_ID'] ?? '';
  //     }
  //   }
  // }

  // Future<void> _updateUserData() async {
  //   final user = FirebaseAuth.instance.currentUser;
  //   if (user != null) {
  //     await FirebaseFirestore.instance
  //         .collection('userInfo')
  //         .doc(user.uid)
  //         .update({
  //           'first_name': _firstNameController.text.trim(),
  //           'last_name': _lastNameController.text.trim(),
  //           'phone_number': _phoneNumberController.text.trim(),
  //           'nrc_ID': _nrcController.text.trim(),
  //         });
  //     ScaffoldMessenger.of(
  //       context,
  //     ).showSnackBar(SnackBar(content: Text("Profile updated successfully!")));
  //   }
  // }

  var gender = Gender.none;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: Toolbar(title: AppStrings.editProfile),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Dismissible(
            key: ValueKey('edit_profile'),
            confirmDismiss: (direction) async {
              setState(() {
                _isEditing = true;
              });
              return false;
            },
            background: Container(
              color: Colors.green,
              alignment: Alignment.centerLeft,
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Icon(Icons.edit_outlined, color: Colors.white),
            ),
            direction: DismissDirection.startToEnd,
            child: Container(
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
                          child: Icon(
                            Icons.edit,
                            size: 20,
                            color: Colors.black,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 60),
                  CustomTextFormField(
                    controller: _firstNameController,
                    enabled: _isEditing,
                    hintText: AppStrings.firstName,
                    validatorText: '',
                    errorText: '',
                    hint: AppStrings.firstName,
                  ),

                  SizedBox(height: 16),
                  CustomTextFormField(
                    controller: _lastNameController,
                    enabled: _isEditing,
                    hintText: AppStrings.lastName,
                    validatorText: '',
                    errorText: '',
                    hint: AppStrings.lastName,
                  ),
                  SizedBox(height: 16),
                  CustomTextFormField(
                    controller: _phoneNumberController,
                    enabled: _isEditing,
                    hintText: AppStrings.phoneNumber,
                    validatorText: '',
                    errorText: '',
                    hint: AppStrings.phoneNumber,
                  ),

                  SizedBox(height: 16),
                  CustomTextFormField(
                    controller: _nrcController,
                    enabled: _isEditing,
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
                      await _updateUserData();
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
        ),
      ),
    );
  }
}
