import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dima_project/login/auth_gate.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:dima_project/upgrade/upgrade_choices/upgrade_choices_provider.dart';
import 'package:provider/provider.dart';
import 'package:dima_project/models/phone_plan_model.dart';
import 'package:dima_project/util/screen_size_provider.dart';

class PlanSelectionSection extends StatefulWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController nameController;
  final TextEditingController surnameController;
  final TextEditingController genderController;
  final TextEditingController numberController;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final ScreenSizeProvider screenSizeProvider;
  final FirebaseAuth auth;
  final FirebaseFirestore firestore;

  PlanSelectionSection({
    Key? key,
    required this.formKey,
    required this.nameController,
    required this.surnameController,
    required this.genderController,
    required this.numberController,
    required this.emailController,
    required this.passwordController,
    required this.screenSizeProvider,
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  })  : auth = auth ?? FirebaseAuth.instance,
        firestore = firestore ?? FirebaseFirestore.instance,
        super(key: key);

  @override
  _PlanSelectionSectionState createState() => _PlanSelectionSectionState();
}

class _PlanSelectionSectionState extends State<PlanSelectionSection> {
  PhonePlan? selectedPlan;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<UpgradeChoicesProvider>(context, listen: false)
          .fetchPlans('');
    });
  }

  @override
  Widget build(BuildContext context) {
    ThemeData theme = Theme.of(context);
    return Form(
      key: widget.formKey,
      child: SizedBox(
        height: MediaQuery.of(context).size.height -
            AppBar().preferredSize.height -
            MediaQuery.of(context).padding.top -
            MediaQuery.of(context).padding.bottom,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: 16.0),
                  child: Center(
                    child: Text(
                      "Please select your initial plan",
                      style: TextStyle(
                        fontSize: widget.screenSizeProvider.textSmall * 0.8,
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ),
                ),
                Consumer<UpgradeChoicesProvider>(
                  builder: (context, provider, child) {
                    if (provider.isLoading) {
                      return Center(
                        child: CircularProgressIndicator(
                          color: theme.colorScheme.primary,
                        ),
                      );
                    }

                    if (provider.plans.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.error_outline,
                                size: 48, color: theme.colorScheme.primary),
                            SizedBox(height: 16),
                            Text(
                              "No plans available",
                              style: TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.w500),
                            ),
                            SizedBox(height: 8),
                            ElevatedButton(
                              onPressed: () {
                                provider.fetchPlans('');
                              },
                              child: Text("Refresh"),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: theme.colorScheme.primary,
                                foregroundColor: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    return Expanded(
                      child: GridView.builder(
                        padding: const EdgeInsets.symmetric(vertical: 16.0),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount:
                              widget.screenSizeProvider.screenType ==
                                      ScreenType.mobile
                                  ? 1
                                  : widget.screenSizeProvider.screenType ==
                                          ScreenType.tablet
                                      ? 2
                                      : 3, // Add a third column for desktop
                          crossAxisSpacing: 16.0,
                          mainAxisSpacing: 16.0,
                          childAspectRatio:
                              widget.screenSizeProvider.screenType ==
                                      ScreenType.desktop
                                  ? 1.8 // Wider ratio for desktop
                                  : 1.43, // Current ratio for mobile/tablet
                        ),
                        itemCount: provider.plans.length,
                        itemBuilder: (context, index) {
                          PhonePlan plan = provider.plans[index];
                          bool isSelected = selectedPlan == plan;

                          return PlanCard(
                            plan: plan,
                            isSelected: isSelected,
                            onTap: () {
                              setState(() {
                                selectedPlan = plan;
                              });
                            },
                          );
                        },
                      ),
                    );
                  },
                ),
                const SizedBox(height: 20),

                // Submit Button
                if (selectedPlan != null)
                  Center(
                    child: ElevatedButton(
                      onPressed: () async {
                        if (widget.passwordController.text.trim().length < 6) {
                          showDialog(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: Text("Password Error"),
                              content: Text(
                                  "Password must be at least 6 characters long."),
                              actions: [
                                TextButton(
                                  onPressed: () {
                                    Navigator.pop(context);
                                    setState(() {
                                      selectedPlan = null;
                                    });
                                  },
                                  child: Text("OK"),
                                ),
                              ],
                            ),
                          );
                          return;
                        }
                        try {
                          // Firebase Authentication
                          print("Creating Firebase Auth user");
                          UserCredential userCredential =
                              await widget.auth.createUserWithEmailAndPassword(
                            email: widget.emailController.text.trim(),
                            password: widget.passwordController.text.trim(),
                          );

                          print("Firebase Auth user created successfully");

                          // Ensure user is signed in before proceeding
                          User? user = widget.auth.currentUser;
                          if (user == null) {
                            // print("User is null after sign-up");
                            return;
                          }

                          print("User signed in: ${user.uid}");

                          // Firestore Document Creation
                          print("Creating Firestore document");
                          await widget.firestore
                              .collection('users')
                              .doc(user.uid)
                              .set({
                            'authId': user.uid,
                            'name': widget.nameController.text,
                            'surname': widget.surnameController.text,
                            'email': widget.emailController.text.trim(),
                            'gender': widget.genderController.text.toLowerCase() == 'true',
                            'plan': selectedPlan!.name,
                            'planId': selectedPlan!.planId,
                            'balance': 10, // Default balance
                            'number': widget.numberController.text,
                            'isUser': true, // Is a regular user not operator
                          });

                          print("Firestore document created successfully");

                          // Ensure navigation works
                          print("Attempting navigation to login page");
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                                builder: (context) => AuthGate(
                                      auth: widget.auth,
                                      firestore: widget.firestore,
                                    )),
                          );
                        } on FirebaseAuthException catch (e) {
                          setState(() {});
                          print(
                              "FirebaseAuthException: ${e.code} - ${e.message}");
                        } catch (e) {
                          setState(() {});
                          print("Error: $e");
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: theme.colorScheme.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 50, vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Sign Up',
                        style: TextStyle(
                          fontSize: 25,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Plan Card Widget for displaying individual plans
class PlanCard extends StatelessWidget {
  final PhonePlan plan;
  final bool isSelected;
  final VoidCallback onTap;

  const PlanCard({
    Key? key,
    required this.plan,
    required this.isSelected,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    ThemeData theme = Theme.of(context);
    ScreenSizeProvider screenSizeProvider =
        Provider.of<ScreenSizeProvider>(context);
    screenSizeProvider.updateSize(context, MediaQuery.of(context));
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        // height: screenSizeProvider.height * 0.8,
        duration: Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: theme.colorScheme.onPrimary,
          borderRadius: BorderRadius.circular(16.0),
          boxShadow: [
            BoxShadow(
              color: isSelected
                  ? theme.colorScheme.primary.withAlpha(127)
                  : Colors.black12,
              blurRadius: 8,
              spreadRadius: isSelected ? 2 : 0,
            ),
          ],
          border: Border.all(
            color:
                isSelected ? theme.colorScheme.primary : Colors.grey.shade300,
            width: 2.0,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(14),
                  topRight: Radius.circular(14),
                ),
              ),
              child: Text(
                plan.name,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),

            // Price
            Padding(
              padding: EdgeInsets.only(top: 12, bottom: 8),
              child: Text(
                "€${plan.price}",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.primary,
                ),
              ),
            ),

            // Divider
            Divider(height: 8, thickness: 1, indent: 16, endIndent: 16),

            // Plan details
            Padding(
              padding: EdgeInsets.all(12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Row(
                    children: [
                      Icon(Icons.wifi, size: 18, color: Colors.grey.shade700),
                      SizedBox(width: 8),
                      Text("${plan.gb} GB", style: TextStyle(fontSize: 14)),
                    ],
                  ),
                  Row(
                    children: [
                      Icon(Icons.phone, size: 18, color: Colors.grey.shade700),
                      SizedBox(width: 8),
                      Text("${plan.minutes} min",
                          style: TextStyle(fontSize: 14)),
                    ],
                  ),
                  Row(
                    children: [
                      Icon(Icons.message,
                          size: 18, color: Colors.grey.shade700),
                      SizedBox(width: 8),
                      Text("${plan.sms} SMS", style: TextStyle(fontSize: 14)),
                    ],
                  ),
                ],
              ),
            ),

            // Selection indicator
            Container(
              height: 30,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isSelected
                    ? theme.colorScheme.primary.withAlpha(25)
                    : Colors.transparent,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(14),
                  bottomRight: Radius.circular(14),
                ),
              ),
              child: isSelected
                  ? Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.check_circle,
                            size: 16, color: theme.colorScheme.primary),
                        SizedBox(width: 4),
                        Text(
                          "Selected",
                          style: TextStyle(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    )
                  : Text(
                      "Tap to select",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 12,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
