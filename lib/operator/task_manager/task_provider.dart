import 'package:flutter/material.dart';
import '../../models/ticket_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class TaskProvider with ChangeNotifier {
  List<Ticket> tickets = [];

  bool isLoading = false;
  late FirebaseFirestore firestore;

  TaskProvider({FirebaseFirestore? firestore}) {
    // If you want to use a specific Firestore instance for testing, you can pass it here.
    // Otherwise, it will use the default instance.
    this.firestore = firestore ?? FirebaseFirestore.instance;
  }

  // Ticket's fetch from Firestore
  Future<void> fetchTicket() async {
    isLoading = true;
    notifyListeners();

    try {
      print("Attempting to fetch open tickets");

      final querySnapshot = await firestore
          .collection('tickets')
          .get()
          .timeout(const Duration(seconds: 10));

      tickets = querySnapshot.docs
          .map((doc) => Ticket.fromFirestore(doc.data(), doc.id))
          .toList();

      print("Fetched ${tickets.length} tickets.");
    } catch (e) {
      print("Error fetching tickets: ${e.toString()}");
      tickets = [];
    }

    isLoading = false;
    notifyListeners();
  }

  Ticket? getTicketById(String id) {
    try {
      return tickets.firstWhere((ticket) => ticket.id == id);
    } catch (e) {
      return null;
    }
  }
}
