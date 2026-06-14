import 'package:dima_project/operator/task_manager/task_action/task_action_dialogs.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dima_project/models/ticket_model.dart';

class TaskActionServices {
  final FirebaseFirestore firestore;
  TaskActionServices({FirebaseFirestore? firestore})
      : firestore = firestore ?? FirebaseFirestore.instance;

  Future<void> addNote(
    BuildContext context,
    Ticket ticket,
    String noteText,
    Function(Ticket) onSuccess,
    VoidCallback onShowStatusDialog,
  ) async {
    if (ticket.id.isEmpty || ticket.id == 'unknown') {
      // print("Error: Invalid Ticket ID");
      return;
    }

    try {
      final docRef = firestore.collection('tickets').doc(ticket.id);

      // Update Firestore
      await docRef.update({
        'operNote': noteText,
        'operNoteDate': Timestamp.now(),
        'newMessageNotification': true,
      });

      // Fetch updated ticket data
      final updatedDoc = await docRef.get();
      final updatedTicket = Ticket.fromFirestore(
        updatedDoc.data()!,
        updatedDoc.id,
      );

      onSuccess(updatedTicket);

      // Show success dialog
      TaskActionDialogs.showNoteSuccessDialog(context, onShowStatusDialog);
    } catch (e) {
      print("Error adding note: ${e.toString()}");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error adding note: ${e.toString()}")),
      );
    }
  }

  Future<void> updateStatus(
    BuildContext context,
    Ticket ticket,
    Function(void Function()) setState,
    VoidCallback onUpdateComplete,
  ) async {
    if (ticket.id.isEmpty || ticket.id == 'unknown') {
      //print("Error: Invalid Ticket ID");
      return;
    }

    final docRef = firestore.collection('tickets').doc(ticket.id);
    final doc = await docRef.get();

    if (!doc.exists) {
      // print(
      //     "Error: The ticket with ID ${ticket.id} does not exist in Firestore.");
      return;
    }

    String newStatus;
    if (ticket.status.toLowerCase() == 'pending') {
      newStatus = 'In Progress';
    } else if (ticket.status.toLowerCase() == 'in progress') {
      newStatus = 'Closed';
    } else {
      newStatus = ticket.status;
      // print("The status cannot be updated further.");
      return;
    }

    try {
      await docRef.update({'status': newStatus});

      setState(() {
        ticket.status = newStatus;
      });

      // Trigger provider update
      onUpdateComplete();

      print("Ticket ${ticket.id} updated to ${ticket.status}.");
    } catch (e) {
      // print("Error updating the ticket: ${e.toString()}");
    }
  }
}
