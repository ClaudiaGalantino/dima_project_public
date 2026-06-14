import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dima_project/models/coordinates_model.dart';
import 'package:dima_project/util/italian_cities.dart';
import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import 'dart:convert';
import 'package:http/http.dart' as http;

class MapProvider with ChangeNotifier {
  bool isLoading = false;
  List<LatLng> coordinates = [];
  List<CoordinatesModel> coordinatesModels = [];
  late FirebaseFirestore firestore;
  late http.Client httpClient;

  MapProvider({FirebaseFirestore? firestore, http.Client? httpClient}) {
    // If you want to use a specific Firestore instance for testing, you can pass it here.
    // Otherwise, it will use the default instance.
    this.firestore = firestore ?? FirebaseFirestore.instance;
    this.httpClient = httpClient ?? http.Client();
  }

  // Function to save coordinates to Firestore
  Future<void> saveCoordinates(
      String city, double latitude, double longitude) async {
    isLoading = true;
    notifyListeners();

    try {
      CollectionReference locations = firestore.collection('locations');

      await locations.add({
        'city': capitalizeFirst(
            city), // You can set a default city or modify this as needed
        'latitude': latitude,
        'longitude': longitude,
        'timestamp': FieldValue.serverTimestamp(),
      });

      print("Coordinates saved to Firestore successfully.");
    } catch (e) {
      print("Error saving coordinates to Firestore: $e");
    }

    isLoading = false;
    notifyListeners();
  }

  Future<void> fetchCoordinates() async {
    isLoading = true;
    notifyListeners();

    try {
      CollectionReference locations = firestore.collection('locations');

      QuerySnapshot querySnapshot = await locations.get();

      coordinates.clear();
      coordinatesModels.clear();

      for (var doc in querySnapshot.docs) {
        final data = doc.data() as Map<String, dynamic>;

        if (data['latitude'] != null && data['longitude'] != null) {
          coordinates.add(LatLng(
            data['latitude'] as double,
            data['longitude'] as double,
          ));
        } else {
          //print("Skipping document with null values: ${doc.id}");
        }

        coordinatesModels.add(
          CoordinatesModel.fromFirestore(data, doc.id),
        );
      }

      print("Coordinates and models from Firestore fetched successfully.");
    } catch (e) {
      print("Error fetching coordinates from Firestore: $e");
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // Function to get coordinates from OpenStreetMap
  Future<void> getCoordinatesFromCity(String city) async {
    isLoading = true;
    notifyListeners();

    try {
      final response = await httpClient.get(Uri.parse(
          'https://nominatim.openstreetmap.org/search?city=$city&format=json&addressdetails=1&limit=1'));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data.isNotEmpty) {
          double latitude = double.parse(data[0]['lat']);
          double longitude = double.parse(data[0]['lon']);

          // Save coordinates to Firestore
          await saveCoordinates(city, latitude, longitude);
          await fetchCoordinates();

          print(
              "Coordinates for $city: Latitude: $latitude, Longitude: $longitude");
        } else {
          print("No data found for $city");
        }
      } else {
        print("Failed to fetch coordinates: ${response.statusCode}");
      }
    } catch (e) {
      print("Error fetching coordinates: $e");
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  //function to remove coordinates from Firestore
  Future<void> removeCoordinates(String documentId) async {
    isLoading = true;
    notifyListeners();

    try {
      CollectionReference locations = firestore.collection('locations');

      await locations.doc(documentId).delete();
      await fetchCoordinates();

      print("Coordinates removed from Firestore successfully.");
    } catch (e) {
      print("Error removing coordinates from Firestore: $e");
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  String capitalizeFirst(String text) {
    if (text.isEmpty) return text;
    return text
        .split(' ')
        .map((word) => word[0].toUpperCase() + word.substring(1).toLowerCase())
        .join(' ');
  }

//function to check if the city already exists in firestore
  bool doesCityExist(String text) {
    for (var coord in coordinatesModels) {
      if (coord.city.toLowerCase() == text.toLowerCase()) {
        return true;
      }
    }
    return false;
  }

//function to check if the city is in the list of italian cities
  bool isCityInList(String text) {
    for (var city in italian_cities) {
      if (city.toLowerCase() == text.toLowerCase()) {
        return true;
      }
    }
    return false;
  }
}
