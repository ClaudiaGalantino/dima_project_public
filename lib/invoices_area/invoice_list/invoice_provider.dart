import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dima_project/models/invoice_model.dart';
import 'package:dima_project/models/user_model.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class InvoiceListProvider with ChangeNotifier {
  List<Invoice> invoices = []; //Lista di invoice da pagare
  List<Invoice> invoicesHistory = []; //Lista di invoice pagate
  bool isLoading = false;
  late FirebaseFirestore firestore;
  late FirebaseAuth auth;

  InvoiceListProvider({FirebaseFirestore? firestore, FirebaseAuth? auth}) {
    // If you want to use a specific Firestore instance for testing, you can pass it here.
    // Otherwise, it will use the default instance.
    this.firestore = firestore ?? FirebaseFirestore.instance;
    this.auth = auth ?? FirebaseAuth.instance;
  }

  // Fetch delle invoices da Firestore
  Future<void> fetchInvoices() async {
    final user = auth.currentUser;

    isLoading = true;
    notifyListeners();

    if (user != null) {
      try {
        final querySnapshot = await firestore
            .collection('invoices')
            .where("authId", isEqualTo: user.uid)
            .get()
            .timeout(const Duration(seconds: 10));

        List<Future<void>> updateTasks = [];

        for (var doc in querySnapshot.docs) {
          Invoice invoice = Invoice.fromFirestore(doc.data(), doc.id);

          // Check if invoice is overdue
          if (invoice.status.toLowerCase() == 'pending' &&
              DateTime.now().isAfter(invoice.dueDate.toDate())) {
            updateTasks.add(_updateInvoiceStatus(invoice));
          }
        }

        // Wait for all overdue updates to complete
        await Future.wait(updateTasks);

        // Fetch updated invoices from Firestore again
        final updatedQuerySnapshot = await firestore
            .collection('invoices')
            .where("authId", isEqualTo: user.uid)
            .get();

        List<Invoice> allInvoice = updatedQuerySnapshot.docs
            .map((doc) => Invoice.fromFirestore(doc.data(), doc.id))
            .toList();

        // Order tickets by creation date, most recent first
        allInvoice.sort((a, b) => b.issueDate.compareTo(a.issueDate));

        invoices =
            allInvoice.where((invoice) => invoice.status != 'Payed').toList();
        invoicesHistory =
            allInvoice.where((invoice) => invoice.status == 'Payed').toList();

        print(
            "Fetched ${invoices.length} to-pay invoices and ${invoicesHistory.length} paid invoices.");
      } catch (e) {
        print("Error fetching Invoices: ${e.toString()}");
        invoices = [];
        invoicesHistory = [];
      }
    } else {
      print("User is not logged in. No invoices to fetch.");
      invoices = [];
      invoicesHistory = [];
    }

    isLoading = false;
    notifyListeners();
  }

  Future<void> _updateInvoiceStatus(Invoice invoice) async {
    try {
      await firestore
          .collection('invoices')
          .doc(invoice.id)
          .update({'status': "Overdue"});

      print("Invoice ${invoice.id} marked as Overdue in Firestore.");
    } catch (e) {
      print("Error updating invoice status: ${e.toString()}");
    }
  }

  Future<Map<String, int>> fetchAllUsersInvoices(List<UserModel> users) async {
    isLoading = true;
    notifyListeners();

    Map<String, int> overdueCountMap = {}; // Stores overdue counts per user

    try {
      print("Fetching invoices for all users...");

      // Fetch all invoices where status is "Overdue"
      final querySnapshot = await firestore
          .collection('invoices')
          .where("status", isEqualTo: "Overdue")
          .get()
          .timeout(const Duration(seconds: 10));

      List<Invoice> allOverdueInvoices = querySnapshot.docs
          .map((doc) => Invoice.fromFirestore(doc.data(), doc.id))
          .toList();

      print("Total overdue invoices found: ${allOverdueInvoices.length}");

      // Count overdue invoices for each user
      for (var user in users) {
        int count = allOverdueInvoices
            .where((invoice) => invoice.authId == user.authId)
            .length;

        overdueCountMap[user.authId] = count;
        print("User: ${user.authId} has $count overdue invoices.");
      }
    } catch (e) {
      print("Error fetching invoices for all users: ${e.toString()}");
    }

    isLoading = false;
    notifyListeners();
    return overdueCountMap;
  }

  void setInvoicesForTest(
      List<Invoice> openInvoices, List<Invoice> historyInvoices) {
    invoices = openInvoices;
    invoicesHistory = historyInvoices;
    isLoading = false;
    notifyListeners();
  }
}
