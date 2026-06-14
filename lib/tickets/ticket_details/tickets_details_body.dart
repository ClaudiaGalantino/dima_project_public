import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dima_project/tickets/ticket_details/build_wide_ticket_details.dart';
import 'package:dima_project/tickets/ticket_details/build_narrow_ticket_details.dart';
import 'package:dima_project/util/screen_size_provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/ticket_model.dart';

class TicketsDetailsBody extends StatelessWidget {
  final Ticket ticket;
  final FirebaseFirestore firestore;
  final FirebaseAuth auth;

  TicketsDetailsBody({
    Key? key,
    required this.ticket,
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : firestore = firestore ?? FirebaseFirestore.instance,
        auth = auth ?? FirebaseAuth.instance,
        super(key: key);

  @override
  Widget build(BuildContext context) {
    final ScreenSizeProvider screenSizeProvider =
        Provider.of<ScreenSizeProvider>(context);

    if (ticket.id == 'unknown') {
      return const Center(
        child: Text(
          "Ticket not found",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      );
    }

    return screenSizeProvider.width > 1200
        ? BuildWideTicketDetails(
            ticket: ticket, firestore: firestore, auth: auth)
        : BuildNarrowTicketDetails(
            ticket: ticket, firestore: firestore, auth: auth);
  }
}
