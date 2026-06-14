import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dima_project/models/ticket_model.dart';
import 'package:dima_project/tickets/tickets_list/narrow_screen_ticket_list.dart';
import 'package:dima_project/tickets/tickets_list/wide_screen_ticket_list.dart';
import 'package:dima_project/util/screen_size_provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../generic/double_face_tab_widget.dart';
import '../ticket_details/ticket_details_widget.dart';
import 'tickets_provider.dart';

class HelpTicketWidget extends StatefulWidget {
  final FirebaseFirestore firestore;
  final FirebaseAuth auth;
  HelpTicketWidget({Key? key, FirebaseFirestore? firestore, FirebaseAuth? auth})
      : auth = auth ?? FirebaseAuth.instance,
        firestore = firestore ?? FirebaseFirestore.instance,
        super(key: key);

  @override
  _HelpTicketWidgetState createState() => _HelpTicketWidgetState();
}

class _HelpTicketWidgetState extends State<HelpTicketWidget> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<TicketProvider>(context, listen: false).fetchTicket();
    });
  }

  @override
  Widget build(BuildContext context) {
    return DoubleFaceTabWidget(
      bodyForFace1: TicketList(
          type: 'open', firestore: widget.firestore, auth: widget.auth),
      bodyForFace2: TicketList(
          type: 'history', firestore: widget.firestore, auth: widget.auth),
      face1Title: 'Open',
      face2Title: 'History',
      inverseColor: false,
      isFloatingButton: true,
    );
  }
}

class TicketList extends StatelessWidget {
  final String type;
  final FirebaseFirestore firestore;
  final FirebaseAuth auth;

  TicketList(
      {Key? key,
      required this.type,
      FirebaseFirestore? firestore,
      FirebaseAuth? auth})
      : auth = auth ?? FirebaseAuth.instance,
        firestore = firestore ?? FirebaseFirestore.instance,
        super(key: key);

  @override
  Widget build(BuildContext context) {
    final ticketProvider = Provider.of<TicketProvider>(context);
    final theme = Theme.of(context);
    final screenSizeProvider = Provider.of<ScreenSizeProvider>(context);
    bool isWideScreen = screenSizeProvider.width > 1200;

    final tickets =
        type == 'open' ? ticketProvider.tickets : ticketProvider.ticketsHistory;

    return RefreshIndicator(
      onRefresh: () async {
        await ticketProvider.fetchTicket();
      },
      child: ticketProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : tickets.isEmpty
              ? const Center(child: Text("No tickets yet"))
              : ListView.builder(
                  itemCount: tickets.length,
                  itemBuilder: (context, index) {
                    final ticket = tickets[index];

                    return isWideScreen
                        ? WideScreenTicketList(
                            ticket: ticket,
                            theme: theme,
                            firestore: firestore,
                            auth: auth,
                            onTap: () {
                              navigateToTicketDetails(
                                  context, ticket, auth, firestore);
                            },
                          )
                        : NarrowScreenTicketList(
                            ticket: ticket,
                            theme: theme,
                            firestore: firestore,
                            auth: auth,
                          );
                  },
                ),
    );
  }
}

void navigateToTicketDetails(BuildContext context, Ticket ticket,
    FirebaseAuth? auth, FirebaseFirestore? firestore) {
  Navigator.push(
    context,
    PageRouteBuilder(
      transitionDuration: Duration(milliseconds: 500),
      pageBuilder: (context, animation, secondaryAnimation) {
        return FadeTransition(
          opacity: animation,
          child: TicketDetailsWidget(
            ticket: ticket,
            auth: auth,
            firestore: firestore,
          ),
        );
      },
    ),
  );
}
