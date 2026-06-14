import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dima_project/generic/main_screen_widget.dart';
import 'package:dima_project/operator/main_screen_op_widget.dart';
import 'package:dima_project/login/login.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthGate extends StatelessWidget {
  final FirebaseAuth auth;
  final FirebaseFirestore firestore;

  const AuthGate({Key? key, required this.auth, required this.firestore})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: auth.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        } else if (snapshot.hasData) {
          return FutureBuilder<DocumentSnapshot>(
            future: firestore.collection('users').doc(snapshot.data!.uid).get(),
            builder: (context, userSnapshot) {
              if (userSnapshot.connectionState == ConnectionState.waiting) {
                return const Scaffold(
                  body: Center(child: CircularProgressIndicator()),
                );
              } else if (userSnapshot.hasError ||
                  !userSnapshot.hasData ||
                  userSnapshot.data!.data() == null) {
                return const Scaffold(
                  body: Center(child: Text("Error fetching user data")),
                );
              } else {
                final userData =
                    userSnapshot.data!.data() as Map<String, dynamic>;
                final isUser = userData['isUser'] ?? true;

                return isUser
                    ? MainScreenWidget(
                        inverseColor: false, auth: auth, firestore: firestore)
                    : MainScreenOpWidget(
                        inverseColor: false, auth: auth, firestore: firestore);
              }
            },
          );
        } else {
          return Login(
            auth: auth,
            firestore: firestore,
          );
        }
      },
    );
  }
}
