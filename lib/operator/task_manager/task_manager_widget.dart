import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dima_project/generic/custom_appbar.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:dima_project/models/ticket_model.dart';
import 'package:dima_project/models/user_model.dart';
import 'package:dima_project/operator/user_provider.dart';
import 'task_provider.dart';
import 'task_card_widget.dart';

class TaskManagerWidget extends StatefulWidget {
  final String? name;
  final String? surname;
  final FirebaseAuth? auth;
  final FirebaseFirestore? firestore;

  TaskManagerWidget(
      {Key? key,
      this.name,
      this.surname,
      FirebaseAuth? auth,
      FirebaseFirestore? firestore})
      : auth = auth ?? FirebaseAuth.instance,
        firestore = firestore ?? FirebaseFirestore.instance,
        super(key: key);

  @override
  _TaskManagerWidgetState createState() => _TaskManagerWidgetState();
}

class _TaskManagerWidgetState extends State<TaskManagerWidget> {
  TextEditingController searchController = TextEditingController();
  String searchQuery = '';
  List<Ticket> _filteredTickets = [];
  Map<String, UserModel?> userMap = {}; // Cache for user data
  bool isLoading = true;

  @override
  void initState() {
    super.initState();

    // Initialize the search query from the name and surname if provided
    if (widget.name != null && widget.surname != null) {
      searchQuery = "${widget.name} ${widget.surname}";
      searchController.text = searchQuery;

      _filterTickets(searchQuery);
    }

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final taskProvider = Provider.of<TaskProvider>(context, listen: false);
      await taskProvider.fetchTicket();
      await _fetchAllUsers(taskProvider.tickets);

      setState(() {
        _filteredTickets = List.from(taskProvider.tickets);

        if (searchQuery.isNotEmpty) {
          _filterTickets(searchQuery);
        }
        isLoading = false;
      });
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
    setState(() {}); // Ensures UI update after all users are fetched
  }

  void _filterTickets(String query) {
    print("Filtering tickets with query: $query"); // Debugging

    setState(() {
      searchQuery = query;
      _filteredTickets.clear();

      _filteredTickets = Provider.of<TaskProvider>(context, listen: false)
          .tickets
          .where((ticket) {
        final user = userMap[ticket.authId];

        if (user == null) {
          print(
              "No user found for ticket ID: ${ticket.id}, authId: ${ticket.authId}");
          return false;
        }

        final nameSurnameMatch = "${user.name} ${user.surname}";
        final surnameNameMatch = "${user.surname} ${user.name}";

        final nameMatch =
            nameSurnameMatch.toLowerCase().contains(query.toLowerCase());
        final surnameMatch =
            surnameNameMatch.toLowerCase().contains(query.toLowerCase());
        return nameMatch || surnameMatch;
      }).toList();

      // Debugging: Print filtered ticket details
      //print("Filtered tickets count: ${_filteredTickets.length}");
      // for (var ticket in _filteredTickets) {
      //   final user = userMap[ticket.authId];
      //   print(
      //       "Ticket: ${ticket.title}, Client: ${user?.name} ${user?.surname}");
      // }
    });
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ThemeData theme = Theme.of(context);
    final taskProvider = Provider.of<TaskProvider>(context);

    return Scaffold(
      appBar: CustomAppBar(
        title: 'Task Management',
      ),
      body: Column(
        children: [
          const SizedBox(height: 15),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: TextField(
              controller: searchController,
              decoration: InputDecoration(
                labelText: 'Filter by client ...',
                labelStyle: TextStyle(color: Colors.grey),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: BorderSide(color: theme.colorScheme.primary)),
                prefixIcon:
                    const Icon(Icons.search, color: Colors.grey), // Search icon
              ),
              onChanged: _filterTickets,
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredTickets.isEmpty
                    ? const Center(child: Text("No tickets found"))
                    : RefreshIndicator(
                        onRefresh: () async {
                          await taskProvider.fetchTicket();
                          await _fetchAllUsers(taskProvider.tickets);
                          setState(() {
                            _filteredTickets = List.from(taskProvider.tickets);
                          });
                        },
                        child: ListView(
                          children: [
                            _buildTicketSection(
                                "Pending", _filteredTickets, theme),
                            const Divider(),
                            _buildTicketSection(
                                "In Progress", _filteredTickets, theme),
                            const Divider(),
                            _buildTicketSection(
                                "Closed", _filteredTickets, theme),
                          ],
                        ),
                      ),
          )
        ],
      ),
    );
  }

  Widget _buildTicketSection(
      String status, List<Ticket> tickets, ThemeData theme) {
    final filteredTickets =
        tickets.where((ticket) => ticket.status == status).toList();
    if (filteredTickets.isEmpty) return const SizedBox();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: filteredTickets.map((ticket) {
        final assignedUser = userMap[ticket.authId];
        return TaskCardWidget(
          task: ticket,
          user: assignedUser ?? null,
          auth: widget.auth,
          firestore: widget.firestore,
        );
      }).toList(),
    );
  }
}
