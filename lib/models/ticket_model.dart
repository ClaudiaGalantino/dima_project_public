//Ticket model class
import 'package:cloud_firestore/cloud_firestore.dart';

class Ticket {
  final String title;
  final String id;
  String status;
  final String description;
  final Timestamp createdAt;
  final String authId;
  final String? operNote;
  final Timestamp? operNoteDate;
  final bool newMessageNotification;

  Ticket({
    required this.title,
    required this.status,
    required this.description,
    required this.createdAt,
    required this.id,
    required this.authId,
    required this.newMessageNotification,
    this.operNote,
    this.operNoteDate,
  });

  factory Ticket.fromFirestore(Map<String, dynamic> data, String documentId) {
    return Ticket(
      title: data['title'] ?? 'Unknown',
      status: data['status'] ?? 'Unknown',
      description: data['description'] ?? '...',
      createdAt: data['createdAt'] ?? DateTime.now(),
      id: documentId,
      authId: data['authId'] ?? 'Unknown',
      operNote: data['operNote'] ?? 'Not available',
      operNoteDate: data['operNoteDate'] ?? null,
      newMessageNotification: data['newMessageNotification'] ?? false,
    );
  }
}
