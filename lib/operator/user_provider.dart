import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../models/user_model.dart';

class UserProvider extends ChangeNotifier {
  UserModel? user;
  UserModel? operator;
  List<UserModel?> userList = [];
  bool isLoading = true;
  late FirebaseFirestore firestore;
  late FirebaseAuth auth;

  UserProvider({FirebaseFirestore? firestore, FirebaseAuth? auth}) {
    // If you want to use a specific Firestore instance for testing, you can pass it here.
    // Otherwise, it will use the default instance.
    this.firestore = firestore ?? FirebaseFirestore.instance;
    this.auth = auth ?? FirebaseAuth.instance;
  }

  Future<UserModel?> retrieveUserData(String userId) async {
    try {
      // Recupera l'Operatore
      var userQuery = (await firestore.collection('users').doc(userId).get());

      if (userQuery.exists) {
        user = UserModel.fromFirestore(
            userQuery.data() as Map<String, dynamic>, userQuery.id);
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
    return user;
  }

  Future<UserModel?> fetchOperator(String userId) async {
    try {
      final doc = await firestore.collection('users').doc(userId).get();

      if (doc.exists && doc.data()?['isUser'] == false) {
        operator = UserModel.fromFirestore(doc.data()!, doc.id);
        print("[fetchOperator] Operator found: ${operator!.name}");
      } else {
        print("[fetchOperator] No operator found with ID: $userId");
      }
    } catch (e, stackTrace) {
      print("Error fetching operator: $e\n$stackTrace");
    } finally {
      isLoading = false;
      notifyListeners();
    }
    return operator;
  }

  fetchUserList() async {
    isLoading = true;
    notifyListeners();

    try {
      print("Attempting to fetch users");

      final querySnapshot = await firestore
          .collection('users')
          .where('isUser', isEqualTo: true)
          .get()
          .timeout(const Duration(seconds: 10));

      userList = querySnapshot.docs
          .map((doc) => UserModel.fromFirestore(doc.data(), doc.id))
          .toList();

      // Sort users alphabetically
      userList.sort((a, b) => a!.surname.compareTo(b!.surname));

      print("Fetched ${userList.length} users.");
    } catch (e) {
      print("Error fetching tickets: ${e.toString()}");
      userList = [];
    }

    isLoading = false;
    notifyListeners();
  }

  User? getFirebaseUser() {
    return auth.currentUser!;
  }

  void updateUserProfile(
      String userId, String name, String surname, String number) {
    final Map<String, dynamic> updates = {};

    if (name.isNotEmpty) updates['name'] = name;
    if (surname.isNotEmpty) updates['surname'] = surname;
    if (number.isNotEmpty) updates['number'] = number;

    if (updates.isNotEmpty) {
      firestore.collection('users').doc(userId).update(updates).then((_) {
        print("[updateUserProfile] Updated user $userId with $updates");

        if (user != null && user!.id == userId) {
          user = UserModel(
            id: userId,
            name: name,
            surname: surname,
            email: user!.email,
            number: number,
            isUser: user!.isUser,
            balance: user!.balance,
            authId: user!.authId,
            plan: user!.plan,
            planId: user!.planId,
            notificationsEnabled: user!.notificationsEnabled,
          );
          notifyListeners();
        }
      }).catchError((error) {
        print("Error updating user profile: $error");
      });
    }
  }
}
