import 'package:flutter/material.dart';

class AlertHelper {
  static void showSimpleAlert(
      BuildContext context, String title, String message,
      {VoidCallback? onClose}) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Chiude l'alert
                if (onClose != null) {
                  onClose(); // Esegue l'azione di chiusura (es. Navigator.pop() della schermata)
                }
              },
              child: Text("OK"),
            ),
          ],
        );
      },
    );
  }
}
