import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dima_project/generic/custom_appbar.dart';
import 'package:dima_project/invoices_area/invoice_list/invoice_provider.dart';
import 'package:dima_project/operator/clients_manager/narrow_screen_client_card.dart';
import 'package:dima_project/operator/clients_manager/wide_screen_client_card.dart';
import 'package:dima_project/tickets/tickets_list/tickets_provider.dart';
import 'package:dima_project/util/screen_size_provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:dima_project/models/user_model.dart';
import 'package:dima_project/operator/user_provider.dart';

class ClientInfoWidget extends StatefulWidget {
  final FirebaseAuth? auth;
  final FirebaseFirestore? firestore;

  ClientInfoWidget({Key? key, FirebaseAuth? auth, FirebaseFirestore? firestore})
      : auth = auth ?? FirebaseAuth.instance,
        firestore = firestore ?? FirebaseFirestore.instance,
        super(key: key);

  @override
  _ClientInfoWidgetState createState() => _ClientInfoWidgetState();
}

class _ClientInfoWidgetState extends State<ClientInfoWidget> {
  List<UserModel> _allUser = [];
  Map<String, int> overdueCountMap = {};
  Map<String, int> pendingCountMap = {};
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _loadData();
    });
  }

  Future<void> _loadData() async {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    await userProvider.fetchUserList();

    setState(() {
      _allUser = List.from(userProvider.userList);
    });

    await _fetchInvoices(_allUser);
    await _fetchTickets(_allUser);
  }

  Future<void> _fetchInvoices(List<UserModel> userList) async {
    final invoiceProvider =
        Provider.of<InvoiceListProvider>(context, listen: false);
    print("Fetching overdue invoices for all users...");
    Map<String, int> overdueCounts =
        await invoiceProvider.fetchAllUsersInvoices(userList);

    setState(() {
      overdueCountMap = overdueCounts;
      isLoading = false;
    });
  }

  Future<void> _fetchTickets(List<UserModel> userList) async {
    final ticketProvider = Provider.of<TicketProvider>(context, listen: false);
    print("Fetching pending tickets for all users...");
    Map<String, int> pendingCounts =
        await ticketProvider.fetchAllUsersTickets(userList);

    setState(() {
      pendingCountMap = pendingCounts;
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    Theme.of(context);
    final screenSizeProvider = Provider.of<ScreenSizeProvider>(context);
    bool isWideScreen = screenSizeProvider.width > 1200;

    return Scaffold(
      appBar: CustomAppBar(title: "Clients Information"),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: _allUser.length,
              itemBuilder: (context, index) {
                final user = _allUser[index];
                final overdueCount = overdueCountMap[user.authId] ?? 0;
                final pendingCount = pendingCountMap[user.authId] ?? 0;

                return isWideScreen
                    ? WideScreenClientCard(
                        user: user,
                        overdueCount: overdueCount,
                        pendingCount: pendingCount,
                        auth: widget.auth,
                        firestore: widget.firestore,
                      )
                    : NarrowScreenClientCard(
                        user: user,
                        overdueCount: overdueCount,
                        pendingCount: pendingCount,
                        auth: widget.auth,
                        firestore: widget.firestore,
                      );
              },
            ),
    );
  }
}
