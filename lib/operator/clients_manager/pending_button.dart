import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dima_project/operator/task_manager/task_manager_widget.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class PendingButton extends StatelessWidget {
  final int count;
  final String userName;
  final String userSurname;
  final bool isCompact;
  final FirebaseAuth auth;
  final FirebaseFirestore firestore;

  PendingButton({
    Key? key,
    required this.count,
    required this.userName,
    required this.userSurname,
    this.isCompact = false,
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  })  : auth = auth ?? FirebaseAuth.instance,
        firestore = firestore ?? FirebaseFirestore.instance,
        super(key: key);

  @override
  Widget build(BuildContext context) {
    ThemeData theme = Theme.of(context);
    return TextButton(
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => TaskManagerWidget(
              name: userName,
              surname: userSurname,
              auth: auth,
              firestore: firestore,
            ),
          ),
        );
      },
      style: TextButton.styleFrom(
        backgroundColor: count > 0 ? Colors.red[300] : Colors.green[300],
        foregroundColor: theme.colorScheme.onPrimary,
        padding: EdgeInsets.symmetric(
            horizontal: isCompact ? 10 : 14, vertical: isCompact ? 8 : 12),
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      child: Text(
        "Pending: $count",
        style: TextStyle(
          fontSize: isCompact ? 12 : 14,
          fontWeight: FontWeight.bold,
          color: theme.colorScheme.onPrimary,
        ),
      ),
    );
  }
}
