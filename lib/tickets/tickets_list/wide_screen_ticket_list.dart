import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dima_project/operator/clients_manager/user_details.dart';
import 'package:dima_project/tickets/tickets_list/help_tickets_widget.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:dima_project/models/ticket_model.dart';
import 'package:intl/intl.dart';

class WideScreenTicketList extends StatelessWidget {
  final Ticket ticket;
  final ThemeData theme;
  final FirebaseFirestore firestore;
  final FirebaseAuth auth;

  WideScreenTicketList(
      {Key? key,
      required this.ticket,
      required this.theme,
      required Null Function() onTap,
      FirebaseFirestore? firestore,
      FirebaseAuth? auth})
      : firestore = firestore ?? FirebaseFirestore.instance,
        auth = auth ?? FirebaseAuth.instance,
        super(key: key);

  @override
  Widget build(BuildContext context) {
    ThemeData theme = Theme.of(context);
    return GestureDetector(
      onTap: () {
        navigateToTicketDetails(
            context, ticket, auth, firestore); // Naviga ai dettagli del ticket
      },
      child: Card(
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
                    "Date: ${DateFormat('dd/MM/yyyy').format(ticket.createdAt.toDate())}",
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
                              child: UserDetail(
                                  label: "Status", value: ticket.status))),
                      Flexible(
                        child: SizedBox(
                          width: 200,
                          child: ticket.newMessageNotification
                              ? Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 2, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: Colors.green,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Center(
                                    child: Text(
                                      "New message!",
                                      style: TextStyle(
                                        color: theme.colorScheme.onPrimary,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                )
                              : null,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
