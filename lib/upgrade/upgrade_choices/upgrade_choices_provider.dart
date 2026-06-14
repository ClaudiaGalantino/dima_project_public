import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dima_project/models/phone_plan_model.dart';
import 'package:flutter/material.dart';

class UpgradeChoicesProvider with ChangeNotifier {
  List<PhonePlan> plans = [];
  bool isLoading = false;
  late FirebaseFirestore firestore;

  UpgradeChoicesProvider({FirebaseFirestore? firestore}) {
    // If you want to use a specific Firestore instance for testing, you can pass it here.
    // Otherwise, it will use the default instance.
    this.firestore = firestore ?? FirebaseFirestore.instance;
  }

  Future<void> fetchPlans(String userPlanId) async {
    isLoading = true;
    notifyListeners();

    try {
      print("Attempting to fetch plans");

      final querySnapshot = await firestore
          .collection('plans')
          .get()
          .timeout(const Duration(seconds: 10)); // Timeout di 10 secondi

      List<PhonePlan> allPlans = querySnapshot.docs
          .map((doc) => PhonePlan.fromFirestore(doc.data(), doc.id))
          .toList();

      // Exclude the plan with id equal to userPlanId
      plans = allPlans.where((plan) => plan.planId != userPlanId).toList();

      print("Fetched ${plans.length} plans (excluding user plan).");
    } catch (e) {
      print("Error fetching plans: ${e.toString()}");
      plans = [];
    }

    isLoading = false;
    notifyListeners();
  }
}
