import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dima_project/models/ticket_model.dart';
import 'package:dima_project/models/user_model.dart';
import 'package:dima_project/operator/task_manager/task_card_widget.dart';
import 'package:dima_project/operator/task_manager/task_provider.dart';

import 'package:dima_project/operator/user_provider.dart';
import 'package:dima_project/util/screen_size_provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ToDoWidget extends StatefulWidget {
  final ScreenSizeProvider screenSize;
  final FirebaseAuth auth;
  final FirebaseFirestore firestore;

  ToDoWidget({
    Key? key,
    required this.screenSize,
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  })  : auth = auth ?? FirebaseAuth.instance,
        firestore = firestore ?? FirebaseFirestore.instance,
        super(key: key);

  @override
  _ToDoWidgetState createState() => _ToDoWidgetState();
}

class _ToDoWidgetState extends State<ToDoWidget> {
  List<Ticket> _pendingTickets = [];
  Map<String, UserModel?> userMap = {}; // Cache for user data
  bool isLoading = true;
  bool _isActive = true; // Flag to track widget activity

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final taskProvider = Provider.of<TaskProvider>(context, listen: false);
      await taskProvider.fetchTicket();
      await _fetchAllUsers(taskProvider.tickets);

      if (_isActive && mounted) {
        // Check if the widget is still active
        setState(() {
          _pendingTickets = List.from(taskProvider.tickets
              .where((ticket) => ticket.status.toLowerCase() == 'pending'));
          isLoading = false;
        });
      }
    });
  }

  Future<void> _fetchAllUsers(List<Ticket> tickets) async {
    final userProvider = Provider.of<UserProvider>(context, listen: false);

    List<Future<void>> fetchTasks = tickets.map((ticket) async {
      if (!userMap.containsKey(ticket.authId)) {
        userMap[ticket.authId] =
            await userProvider.retrieveUserData(ticket.authId);
      }
    }).toList();

    await Future.wait(fetchTasks);

    if (_isActive && mounted) {
      // Check if the widget is still active
      setState(() {});
    }
  }

  @override
  void dispose() {
    _isActive = false; // Mark the widget as inactive
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer<TaskProvider>(
        builder: (context, taskProvider, child) {
          _pendingTickets = taskProvider.tickets
              .where((ticket) => ticket.status.toLowerCase() == 'pending')
              .toList();

          return isLoading
              ? const Center(child: CircularProgressIndicator())
              : _pendingTickets.isEmpty
                  ? const Center(child: Text('No pending tickets'))
                  : ListView.builder(
                      itemCount: _pendingTickets.length,
                      itemBuilder: (context, index) {
                        Ticket ticket = _pendingTickets[index];
                        UserModel? user = userMap[ticket.authId];
                        return TaskCardWidget(
                          task: ticket,
                          user: user,
                          auth: widget.auth,
                          firestore: widget.firestore,
                        );
                      },
                    );
        },
      ),
    );
  }
}
