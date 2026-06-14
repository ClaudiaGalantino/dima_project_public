import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dima_project/models/user_model.dart';
import 'package:dima_project/operator/clients_manager/pending_button.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class NarrowScreenClientCard extends StatelessWidget {
  final UserModel user;
  final int overdueCount;
  final int pendingCount;
  final FirebaseAuth? auth;
  final FirebaseFirestore? firestore;

  NarrowScreenClientCard({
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with name and status indicators
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    "${user.name} ${user.surname}",
                    style: theme.textTheme.titleLarge,
                  ),
                ),
                Row(
                  children: [
                    PendingButton(
                      count: pendingCount,
                      userName: user.name,
                      userSurname: user.surname,
                      isCompact: true,
                      auth: auth,
                      firestore: firestore,
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 16),

            // User details
            InfoRow(
              icon: Icons.dangerous_outlined,
              text: 'Overdue invoices: ${overdueCount.toString()}',
              style: TextStyle(
                color: overdueCount > 0 ? Colors.red : Colors.green,
              ),
            ),
            const SizedBox(height: 8),
            InfoRow(icon: Icons.email, text: user.email),
            const SizedBox(height: 8),
            InfoRow(icon: Icons.phone, text: user.number),
            const SizedBox(height: 8),
            InfoRow(icon: Icons.assignment, text: user.plan),
          ],
        ),
      ),
    );
  }
}

class InfoRow extends StatelessWidget {
  final IconData icon;
  final String text;
  final TextStyle? style;

  const InfoRow({
    Key? key,
    required this.icon,
    required this.text,
    this.style,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: Colors.grey[600]),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: style ??
                TextStyle(
                  fontSize: 16,
                  color: Colors.grey[800],
                ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
