import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dima_project/models/user_model.dart';
import 'package:dima_project/operator/clients_manager/pending_button.dart';
import 'package:dima_project/operator/clients_manager/user_details.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class WideScreenClientCard extends StatelessWidget {
  final UserModel user;
  final int overdueCount;
  final int pendingCount;
  final FirebaseAuth? auth;
  final FirebaseFirestore? firestore;

  WideScreenClientCard({
    Key? key,
    required this.user,
    required this.overdueCount,
    required this.pendingCount,
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  })  : auth = auth ?? FirebaseAuth.instance,
        firestore = firestore ?? FirebaseFirestore.instance,
        super(key: key);

  @override
  Widget build(BuildContext context) {
    ThemeData theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                flex: 1,
                child: Text(
                  "${user.name} ${user.surname}",
                  style: theme.textTheme.titleLarge,
                ),
              ),
              Expanded(
                flex: 3,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Flexible(
                        child: SizedBox(
                            width: 300,
                            child:
                                UserDetail(label: "Email", value: user.email))),
                    Flexible(
                        child: SizedBox(
                            width: 300,
                            child: UserDetail(
                                label: "Phone", value: user.number))),
                    Flexible(
                        child: SizedBox(
                            width: 300,
                            child:
                                UserDetail(label: "Plan", value: user.plan))),
                    Flexible(
                        child: SizedBox(
                            width: 200,
                            child: UserDetail(
                                label: "Overdue count",
                                value: overdueCount.toString(),
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: overdueCount > 0
                                      ? Colors.red
                                      : Colors.green,
                                )))),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              PendingButton(
                count: pendingCount,
                userName: user.name,
                userSurname: user.surname,
                auth: auth,
                firestore: firestore,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
