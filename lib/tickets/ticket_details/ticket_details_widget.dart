import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dima_project/generic/basic_empty_card_widget.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/ticket_model.dart';
import 'package:dima_project/util/pdf_printer.dart';
import '../tickets_list/tickets_provider.dart';
import 'tickets_details_body.dart';

class TicketDetailsWidget extends StatefulWidget {
  final Ticket ticket;
  final FirebaseFirestore firestore;
  final FirebaseAuth auth;

  TicketDetailsWidget(
      {Key? key,
      required this.ticket,
      FirebaseFirestore? firestore,
      FirebaseAuth? auth})
      : auth = auth ?? FirebaseAuth.instance,
        firestore = firestore ?? FirebaseFirestore.instance,
        super(key: key);

  @override
  State<TicketDetailsWidget> createState() => _TicketDetailsWidgetState();
}

class _TicketDetailsWidgetState extends State<TicketDetailsWidget> {
  @override
  void initState() {
    super.initState();
    _markMessageAsRead();
  }

  Future<void> _markMessageAsRead() async {
    widget.firestore
        .collection('tickets')
        .doc(widget.ticket.id)
        .update({'newMessageNotification': false}).catchError((e) {
      debugPrint("Error updating newMessageNotification: $e");
    }).whenComplete(() {
      if (mounted) {
        Provider.of<TicketProvider>(context, listen: false).fetchTicket();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    ThemeData theme = Theme.of(context);
    return Stack(
      children: [
        BasicEmptyCardWidget(
          title: "Tickets Details",
          body: TicketsDetailsBody(
              ticket: widget.ticket,
              auth: widget.auth,
              firestore: widget.firestore),
        ),
        Positioned(
          bottom: 20,
          left: 20,
          right: 20,
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: theme.colorScheme.primary,
              foregroundColor: theme.colorScheme.onPrimary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            onPressed: () async {
              print("Generazione PDF del ticket in corso...");
              await PdfPrinter.generateAndSavePDFTic(widget.ticket, context);
            },
            icon:
                Icon(Icons.picture_as_pdf, color: theme.colorScheme.onPrimary),
            label: const Text("Generate PDF", style: TextStyle(fontSize: 16)),
          ),
        ),
      ],
    );
  }
}
