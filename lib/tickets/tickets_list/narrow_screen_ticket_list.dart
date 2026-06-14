import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dima_project/operator/clients_manager/narrow_screen_client_card.dart';
import 'package:dima_project/tickets/tickets_list/help_tickets_widget.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:dima_project/models/ticket_model.dart';
import 'package:intl/intl.dart';

class NarrowScreenTicketList extends StatelessWidget {
  final Ticket ticket;
  final ThemeData theme;
  final FirebaseFirestore firestore;
  final FirebaseAuth auth;

  NarrowScreenTicketList({
    Key? key,
    required this.ticket,
    required this.theme,
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : firestore = firestore ?? FirebaseFirestore.instance,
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with name and status indicators
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      "Date: ${DateFormat('dd/MM/yyyy').format(ticket.createdAt.toDate())}",
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                  Row(
                    children: [
                      if (ticket.newMessageNotification)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.green,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            "New message!",
                            style: TextStyle(
                              color: theme.colorScheme.onPrimary,
                              fontSize: 12,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 16),
              InfoRow(icon: Icons.info, text: ticket.status),
            ],
          ),
        ),
      ),
    );
  }
}
