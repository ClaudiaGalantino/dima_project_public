import 'package:cloud_firestore/cloud_firestore.dart';

class Invoice {
  final String id;
  final String authId;
  final int amount;
  final Timestamp issueDate;
  final Timestamp dueDate;
  final Timestamp? payedDate;
  final String status;
  final int type;

  Invoice({
    required this.id,
    required this.authId,
    required this.amount,
    required this.issueDate,
    required this.dueDate,
    this.payedDate, //since is nullable
    required this.status,
    required this.type, // 0 = charge, 1 = newPlan
  });

  // Factory constructor to create an Invoice from Firestore data
  factory Invoice.fromFirestore(Map<String, dynamic> data, String documentId) {
    return Invoice(
      id: documentId,
      authId: data['authId'] ?? 'Unknown',
      amount: (data['amount'] as num?)?.toInt() ?? 0,
      issueDate: data['issueDate'] is Timestamp
          ? data['issueDate'] as Timestamp
          : Timestamp.now(),
      dueDate: data['dueDate'] is Timestamp
          ? data['dueDate'] as Timestamp
          : Timestamp.now(),
      payedDate: (data.containsKey('payedDate') && data['payedDate'] != null)
          ? data['payedDate'] as Timestamp
          : null,
      status: data['status'] ?? "Invalid",
      type: (data['type'] as num?)?.toInt() ?? 0,
    );
  }

  //get title => null;
}
