import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class ConfirmUpgradeProvider with ChangeNotifier {
  late String idPlans;
  late FirebaseFirestore firestore;
  late FirebaseAuth auth;

  ConfirmUpgradeProvider({FirebaseFirestore? firestore, FirebaseAuth? auth}) {
    // If you want to use a specific Firestore instance for testing, you can pass it here.
    // Otherwise, it will use the default instance.
    this.firestore = firestore ?? FirebaseFirestore.instance;
    this.auth = auth ?? FirebaseAuth.instance;
  }

  Future<void> sendPlanChangeRequest(String plans) async {
    final user = auth.currentUser;

    if (user != null) {
      // First, we need to get the entity of the plan
      try {
        var docs = await firestore
            .collection('plans')
            .where("name", isEqualTo: plans)
            .get();

        for (var doc in docs.docs) {
          idPlans = doc.id;
        }

        print('Client successfully updated!');
      } catch (e) {
        //print('Error while updating the client: $e');
      }

      // Once the plan ID is obtained, assign it to the client
      try {
        print("Client to update: ${user.uid}");

        QuerySnapshot querySnapshot = await firestore
            .collection('users')
            .where('authId', isEqualTo: user!.uid)
            .get(); // Retrieve the corresponding document

        if (querySnapshot.docs.isNotEmpty) {
          String docId = querySnapshot
              .docs.first.id; // Get the ID of the first document found

          await firestore
              .collection('users')
              .doc(docId)
              .update({'planId': idPlans}); // Update the field

          await firestore
              .collection('users')
              .doc(docId)
              .update({'plan': plans}); // Update the field

          print('Client ${user!.uid} successfully updated to plan $plans');
        } else {
          //print('No client found with userId: ${user!.uid}');
        }
      } catch (e) {
        print('Error while updating the client: $e');
      }
    } else {
      print("No user is currently signed in.");
    }
  }
}
