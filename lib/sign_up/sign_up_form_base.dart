import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dima_project/sign_up/plan_selection_section.dart';
import 'package:dima_project/sign_up/sign_up_form_section.dart';
import 'package:dima_project/util/screen_size_provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:math';

class SignUpFormBase extends StatefulWidget {
  final FirebaseAuth auth;
  final FirebaseFirestore firestore;

  SignUpFormBase({Key? key, FirebaseAuth? auth, FirebaseFirestore? firestore})
      : auth = auth ?? FirebaseAuth.instance,
        firestore = firestore ?? FirebaseFirestore.instance,
        super(key: key);

  @override
  _SignUpFormState createState() => _SignUpFormState();
}

class _SignUpFormState extends State<SignUpFormBase> {
  final _signUpFormKey = GlobalKey<FormState>();
  final _planSelectionFormKey = GlobalKey<FormState>();
  bool showForm = false;

  // Controllers for form fields
  final nameController = TextEditingController();
  final surnameController = TextEditingController();
  final numberController = TextEditingController();
  final genderController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();
    // Generate a random number for the numberController
    numberController.text = _generateRandomNumber();
  }

  String _generateRandomNumber() {
    final random = Random();
    String number = '3' + (random.nextInt(900000000) + 100000000).toString();
    return '+39 ' + number;
  }

  @override
  Widget build(BuildContext context) {
    ScreenSizeProvider screenSizeProvider =
        Provider.of<ScreenSizeProvider>(context);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F9BB7),
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Stack(
          alignment: Alignment.center,
          children: [
            // First form (sign up details)
            AnimatedPositioned(
              duration: const Duration(milliseconds: 300),
              left: showForm ? -screenSizeProvider.width : 0,
              right: showForm ? screenSizeProvider.width : 0,
              child: SignUpFormSection(
                formKey: _signUpFormKey,
                nameController: nameController,
                surnameController: surnameController,
                numberController: numberController,
                genderController: genderController,
                emailController: emailController,
                passwordController: passwordController,
                confirmPasswordController: confirmPasswordController,
                obscurePassword: _obscurePassword,
                auth: widget.auth,
                firestore: widget.firestore,
                togglePasswordVisibility: () {
                  setState(() {
                    _obscurePassword = !_obscurePassword;
                  });
                },
                onNext: () {
                  if (_signUpFormKey.currentState!.validate()) {
                    if (passwordController.text !=
                        confirmPasswordController.text) {
                      setState(() {});
                    } else {
                      setState(() {
                        showForm = true;
                      });
                    }
                  }
                },
                screenSizeProvider: screenSizeProvider,
              ),
            ),

            // Second form (plan selection)
            AnimatedPositioned(
              duration: const Duration(milliseconds: 300),
              left: showForm ? 0 : MediaQuery.of(context).size.width,
              right: showForm ? 0 : -MediaQuery.of(context).size.width,
              child: PlanSelectionSection(
                formKey: _planSelectionFormKey,
                nameController: nameController,
                surnameController: surnameController,
                numberController: numberController,
                genderController: genderController,
                emailController: emailController,
                passwordController: passwordController,
                screenSizeProvider: screenSizeProvider,
                auth: widget.auth,
                firestore: widget.firestore,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
