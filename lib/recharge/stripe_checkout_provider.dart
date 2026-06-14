import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class StripeCheckoutProvider with ChangeNotifier {
  String _checkoutUrl = "";
  String get checkoutUrl => _checkoutUrl;

  late Dio dio;
  late FirebaseFirestore firestore;
  late FirebaseAuth auth;

  StripeCheckoutProvider({
    Dio? dio,
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  }) {
    this.dio = dio ?? Dio();
    this.firestore = firestore ?? FirebaseFirestore.instance;
    this.auth = auth ?? FirebaseAuth.instance;
  }

  Future<void> createCheckoutSession(double amount) async {
    final cloudFunctionUrl = dotenv.get('STRIPE_CLOUD_FUNCTION_URL');
    final originDomain = dotenv.get('STRIPE_ORIGIN_DOMAIN');
    final url = '$cloudFunctionUrl/?amount=${(amount * 100).toInt()}&origin=$originDomain';

    //qui si fa la chiamata al server per creare la sessione di pagamento

    print("Creating checkout session for amount: $amount");

    await firestore.collection('payments').add({
      'userId': auth.currentUser!.uid,
      'status': 'pending',
      'createdAt': FieldValue.serverTimestamp(),
      'amount': amount
    });

    try {
      final response = await dio.get(
        url,
        options: Options(
          headers: {"Content-Type": "application/json"},
        ),
      );

      // Verifica se la risposta è OK (status code 200)
      if (response.statusCode == 200) {
        // `response.data` contiene i dati della risposta JSON
        final responseData = response.data;
        print(responseData);

        if (responseData != null && responseData is Map<String, dynamic>) {
          _checkoutUrl = responseData['url'];
          notifyListeners();
        } else {
          throw Exception(
              'La risposta del server non contiene il campo "url".');
        }
      } else {
        throw Exception(
            'Errore nella richiesta a Firebase, status code: ${response.statusCode}');
      }
    } catch (e) {
      if (e is DioException) {
        print("Errore nella richiesta Dio: ${e.message}");
        print("Dettagli: ${e.response?.data}");
      } else {
        print("Errore: $e");
      }
      throw Exception('Errore nella richiesta a Firebase');
    }
  }
}
