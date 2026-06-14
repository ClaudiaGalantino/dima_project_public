import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class NewTicketProvider with ChangeNotifier {
  bool isLoading = false;
  late FirebaseFirestore firestore;
  late FirebaseAuth auth;

  NewTicketProvider({FirebaseFirestore? firestore, FirebaseAuth? auth}) {
    // If you want to use a specific Firestore instance for testing, you can pass it here.
    // Otherwise, it will use the default instance.
    this.firestore = firestore ?? FirebaseFirestore.instance;
    this.auth = auth ?? FirebaseAuth.instance;
  }

  // Fetch all ticket from Firestore
  Future<bool> sendTicket(String selectedOption, String description) async {
    isLoading = true;
    notifyListeners();

    final user = auth.currentUser;

    if (user != null) {
      try {
        print("Attempting to create a new ticket.");

        await firestore.collection('tickets').add({
          'authId': user.uid,
          'title': selectedOption,
          'description': description,
          'status': 'Pending',
          'createdAt': FieldValue.serverTimestamp(),
          'newMessageNotification': false,
        });
        print("Ticket created and associated with user: ${user.uid}");
        isLoading = false;

        return true;
      } catch (e) {
        print("Error creating ticket: ${e.toString()}");
        isLoading = false;
        return false;
      }
    } else {
      print("No user logged in.");
      return false;
    }
  }
}
