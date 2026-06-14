import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dima_project/models/user_model.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../models/ticket_model.dart';

class TicketProvider with ChangeNotifier {
  List<Ticket> tickets = []; // Lista dei ticket aperti o in corso
  List<Ticket> ticketsHistory = []; // Lista dei ticket chiusi
  bool isLoading = false;
  late FirebaseFirestore firestore;
  late FirebaseAuth auth;

  TicketProvider({FirebaseFirestore? firestore, FirebaseAuth? auth}) {
    // If you want to use a specific Firestore instance for testing, you can pass it here.
    // Otherwise, it will use the default instance.
    this.firestore = firestore ?? FirebaseFirestore.instance;
    this.auth = auth ?? FirebaseAuth.instance;
  }

  // Fetch dei ticket da Firestore
  Future<void> fetchTicket() async {
    final user = auth.currentUser;

    isLoading = true;
    notifyListeners();

    if (user != null) {
      try {
        print("Attempting to fetch tickets");

        final querySnapshot = await firestore
            .collection('tickets')
            .where("authId", isEqualTo: user.uid)
            .get()
            .timeout(const Duration(seconds: 10));

        List<Ticket> allTickets = querySnapshot.docs
            .map((doc) => Ticket.fromFirestore(doc.data(), doc.id))
            .toList();

        // Order tickets by creation date, most recent first
        allTickets.sort((a, b) => b.createdAt.compareTo(a.createdAt));

        // Separate tickets based on their status
        tickets =
            allTickets.where((ticket) => ticket.status != 'Closed').toList();
        ticketsHistory =
            allTickets.where((ticket) => ticket.status == 'Closed').toList();

        print(
            "Fetched ${tickets.length} active tickets and ${ticketsHistory.length} closed tickets.");
      } catch (e) {
        print("Error fetching tickets: ${e.toString()}");
        tickets = [];
        ticketsHistory = [];
      }
    } else {
      print("User is not logged in. No tickets to fetch.");
      tickets = [];
      ticketsHistory = [];
    }

    isLoading = false;
    notifyListeners();
  }

  Future<Map<String, int>> fetchAllUsersTickets(List<UserModel> users) async {
    isLoading = true;
    notifyListeners();

    Map<String, int> pendingCountMap = {}; // Stores pending counts per user

    try {
      print("Fetching tickets for all users...");

      // Fetch all tickets where status is "Pending"
      final querySnapshot = await firestore
          .collection('tickets')
          .where("status", isEqualTo: "Pending")
          .get()
          .timeout(const Duration(seconds: 10));

      List<Ticket> allPendingTickets = querySnapshot.docs
          .map((doc) => Ticket.fromFirestore(doc.data(), doc.id))
          .toList();

      // Order tickets by creation date, most recent first
      allPendingTickets.sort((a, b) => b.createdAt.compareTo(a.createdAt));

      print("Total pending tickets found: ${allPendingTickets.length}");

      // Count pending tickets for each user
      for (var user in users) {
        int count = allPendingTickets
            .where((ticket) => ticket.authId == user.authId)
            .length;

        pendingCountMap[user.authId] = count;
        print("User: ${user.authId} has $count pending tickets.");
      }
    } catch (e) {
      print("Error fetching tickets for all users: ${e.toString()}");
    }

    isLoading = false;
    notifyListeners();
    return pendingCountMap;
  }

  void setTicketsForTest({
    required List<Ticket> open,
    required List<Ticket> history,
  }) {
    tickets = open;
    ticketsHistory = history;
    isLoading = false;
    notifyListeners();
  }
}
