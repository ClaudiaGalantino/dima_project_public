import 'package:cloud_firestore/cloud_firestore.dart';

class CoordinatesModel {
  final String id;
  final String city;
  final double latitude;
  final double longitude;
  final Timestamp timestamp;

  CoordinatesModel({
    required this.id,
    required this.city,
    required this.latitude,
    required this.longitude,
    required this.timestamp,
  });

  // Factory constructor to create a CoordinatesModel from Firestore data
  factory CoordinatesModel.fromFirestore(
      Map<String, dynamic> data, String documentId) {
    return CoordinatesModel(
      id: documentId,
      city: data['city'] ?? 'Unknown',
      latitude: data['latitude'] ?? 0.0,
      longitude: data['longitude'] ?? 0.0,
      timestamp: data['timestamp'] ?? Timestamp.now(),
    );
  }
}
