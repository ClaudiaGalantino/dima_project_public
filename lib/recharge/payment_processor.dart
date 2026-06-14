import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class PaymentSuccessScreen extends StatefulWidget {
  const PaymentSuccessScreen({super.key});

  @override
  _PaymentSuccessScreenState createState() => _PaymentSuccessScreenState();
}

class _PaymentSuccessScreenState extends State<PaymentSuccessScreen> {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  @override
  void initState() {
    super.initState();
    processPendingPayments();
  }

  Future<void> processPendingPayments() async {
    print("Elaborazione dei pagamenti in corso...");

    try {
      QuerySnapshot<Map<String, dynamic>> pendingPayments = await firestore
          .collection('payments')
          .where('status', isEqualTo: 'pending')
          .get();

      for (var doc in pendingPayments.docs) {
        var paymentData = doc.data();
        String userId = paymentData['userId'];
        double amount = (paymentData['amount'] as num).toDouble();

        DocumentReference userRef = firestore.collection('users').doc(userId);
        DocumentSnapshot userSnapshot = await userRef.get();

        if (userSnapshot.exists) {
          String userName = userSnapshot['name'];
          String userEmail = userSnapshot['email'];
          double currentBalance = (userSnapshot['balance'] as num).toDouble();

          await userRef.update({'balance': currentBalance + amount});
          await doc.reference.update({'status': 'completed'});

          print(
              "Pagamento da €$amount elaborato per l'utente $userName ( $userId ).");

          //sendEmail(userName, userEmail, amount, userId);
        } else {
          print("Errore: Utente con ID $userId non trovato.");
        }
      }
    } catch (e) {
      print("Errore durante l'elaborazione dei pagamenti: $e");
    }
  }

  Future<void> sendEmail(
      String userName, String userEmail, double amount, String userId) async {
    // Stampa i dettagli dell'utente e dell'importo
    print(
        "Sending email. Username: $userName, UserEmail: $userEmail, Amount: $amount");

    try {
      DocumentSnapshot userSnapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .get();

      if (userSnapshot.exists) {
        bool notificationEnabled = userSnapshot['notificationEnabled'] ?? false;

        if (notificationEnabled) {
          final String firebaseFunctionUrl =
              dotenv.get('SEND_EMAIL_FUNCTION_URL');

          final Map<String, dynamic> emailData = {
            "userName": userName,
            "userEmail": userEmail,
            "amount": amount,
          };

          final response = await Dio().post(
            firebaseFunctionUrl,
            data: emailData,
          );

          if (response.statusCode == 200) {
            print("Email inviata con successo!");
          } else {
            print("Errore: ${response.statusCode} - ${response.data}");
          }
        } else {
          print(
              "L'email non verrà mandata perche le notifiche non sono abilitate per $userName.");
        }
      } else {
        print("Utente non trovato per $userEmail.");
      }
    } catch (e) {
      print("Errore nella richiesta: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Text(
          "Payment success, now you can close this page.",
          style: TextStyle(color: Colors.green, fontSize: 24),
        ),
      ),
    );
  }
}
