import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dima_project/models/phone_plan_model.dart';
import 'package:flutter/material.dart';
import '../models/user_model.dart';

class HomeProvider extends ChangeNotifier {
  UserModel? user;
  PhonePlan? plan;
  bool isLoading = true;
  late FirebaseFirestore firestore;

  HomeProvider({FirebaseFirestore? firestore}) {
    // If you want to use a specific Firestore instance for testing, you can pass it here.
    // Otherwise, it will use the default instance.
    this.firestore = firestore ?? FirebaseFirestore.instance;
    //replace Firebase.instance with firestore
  }

  Future<void> fetchUserData(String userId) async {
    try {
      QuerySnapshot userQuery = await firestore
          .collection('users')
          .where('authId', isEqualTo: userId)
          .get();

      if (userQuery.docs.isNotEmpty) {
        DocumentSnapshot userDoc = userQuery.docs.first;
        user = UserModel.fromFirestore(
            userDoc.data() as Map<String, dynamic>, userDoc.id);
        print("User found!");

        // Recupera il plan se esiste
        if (user!.plan.isNotEmpty) {
          print("Fetching plan: ${user!.planId}," " for user: ${user!.name}");
          DocumentSnapshot planDoc =
              await firestore.collection('plans').doc(user!.planId).get();

          if (planDoc.exists) {
            plan = PhonePlan.fromFirestore(
                planDoc.data() as Map<String, dynamic>, planDoc.id);
          }
        }
      } else {
        print("No user found with ID: $userId");
      }
    } catch (e, stackTrace) {
      print('Error fetching user data: $e');
      print('StackTrace: $stackTrace');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateUserNotificationEnabled(bool value) async {
    if (user == null) return;

    try {
      await firestore.collection('users').doc(user?.id).update({
        'notificationsEnabled': value,
      });

      user?.notificationsEnabled = value;

      print("Notification Enabled updated to: $value");
      notifyListeners();
    } catch (e) {
      print('Error updating notificationEnabled: $e');
    }
  }

  // Metodo per i test
  void setUserForTest({required UserModel user, required PhonePlan plan}) {
    this.user = user;
    this.plan = plan;
    isLoading = false;
    notifyListeners();
  }
}
