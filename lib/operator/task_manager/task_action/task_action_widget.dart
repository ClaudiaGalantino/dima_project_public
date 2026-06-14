import 'package:dima_project/operator/task_manager/task_action/task_action_dialogs.dart';
import 'package:dima_project/operator/task_manager/task_action/task_action_services.dart';
import 'package:dima_project/util/date_formatter.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dima_project/models/ticket_model.dart';
import 'package:dima_project/models/user_model.dart';
import 'package:dima_project/operator/task_manager/task_provider.dart';
import 'package:dima_project/util/get_color_widget.dart';

class TaskActionWidget extends StatefulWidget {
  final String taskId;
  final FirebaseAuth auth;
  final FirebaseFirestore firestore;

  TaskActionWidget(
      {Key? key,
      required this.taskId,
      FirebaseAuth? auth,
      FirebaseFirestore? firestore})
      : this.auth = auth ?? FirebaseAuth.instance,
        this.firestore = firestore ?? FirebaseFirestore.instance,
        super(key: key);

  @override
  _TaskActionWidgetState createState() => _TaskActionWidgetState();
}

class _TaskActionWidgetState extends State<TaskActionWidget> {
  UserModel? user;
  late Ticket task;
  bool isLoading = true;
  final TextEditingController _noteController = TextEditingController();
  late TaskActionServices _services =
      TaskActionServices(firestore: widget.firestore);

  @override
  void initState() {
    super.initState();
    _services = TaskActionServices(firestore: widget.firestore);
    task = Provider.of<TaskProvider>(context, listen: false)
        .getTicketById(widget.taskId)!;
    _fetchUser();
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _fetchUser() async {
    try {
      final userDoc =
          await widget.firestore.collection('users').doc(task.authId).get();

      if (userDoc.exists) {
        setState(() {
          user = UserModel.fromFirestore(userDoc.data()!, userDoc.id);
        });
      }
    } catch (e) {
      // print("Error fetching user: ${e.toString()}");
    }
    setState(() {
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    ThemeData theme = Theme.of(context);
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (task.id == 'unknown' || user == null) {
      return const Center(
        child: Text(
          "Ticket not found",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      );
    }

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight),
        child: ClipRRect(
          borderRadius: const BorderRadius.only(
            bottomLeft: Radius.circular(20),
            bottomRight: Radius.circular(20),
          ),
          child: AppBar(
            backgroundColor: theme.colorScheme.primary,
            foregroundColor: theme.colorScheme.onPrimary,
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Problem type: ${task.title}",
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 30),
              _buildTicketInfoTable(theme),
              const SizedBox(height: 60),
              _buildActionButtons(theme),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTicketInfoTable(ThemeData theme) {
    return Table(
      columnWidths: const {
        0: IntrinsicColumnWidth(),
        1: FlexColumnWidth(),
      },
      children: [
        _buildTableRow("Client:", "${user!.name} ${user!.surname}"),
        _buildTableRow("Client email:", user!.email),
        _buildTableRow("Description:", task.description),
        _buildTableRow("Created at:", DateFormatter.formatDate(task.createdAt)),
        _buildStatusRow(theme),
        if (task.operNote != null && task.operNote!.isNotEmpty)
          _buildNoteRow(theme),
      ],
    );
  }

  TableRow _buildTableRow(String label, String value) {
    return TableRow(
      children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Text(value),
        ),
      ],
    );
  }

  TableRow _buildStatusRow(ThemeData theme) {
    return TableRow(
      children: [
        const Padding(
          padding: EdgeInsets.all(8.0),
          child: Text(
            "Status:",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        Row(
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: GetColorWidget.getStatusColor(
                  task.status,
                  'closed',
                  'in progress',
                  'pending',
                ),
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 10),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(task.status),
            ),
          ],
        ),
      ],
    );
  }

  TableRow _buildNoteRow(ThemeData theme) {
    return TableRow(
      children: [
        const Padding(
          padding: EdgeInsets.all(8.0),
          child: Text(
            "Notes of the operator:",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: Container(
                  padding: const EdgeInsets.all(8.0),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withAlpha(25),
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        task.operNote ?? '',
                        style: const TextStyle(fontSize: 14),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "Added on:",
                        style: TextStyle(
                          fontSize: 12,
                          fontStyle: FontStyle.italic,
                          color: theme.colorScheme.tertiary,
                        ),
                      ),
                      Text(
                        task.operNoteDate != null
                            ? DateFormatter.formatDate(task.operNoteDate!)
                            : '',
                        style: TextStyle(
                          fontSize: 12,
                          fontStyle: FontStyle.italic,
                          color: theme.colorScheme.tertiary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons(ThemeData theme) {
    if (task.status.toLowerCase() != 'closed') {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            ElevatedButton(
              onPressed: () {
                TaskActionDialogs.showStatusUpdateDialog(context, () {
                  _services.updateStatus(context, task, setState, () {
                    Provider.of<TaskProvider>(context, listen: false)
                        .fetchTicket();
                  });
                });
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.colorScheme.secondary,
                foregroundColor: theme.colorScheme.onPrimary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                padding: const EdgeInsets.symmetric(
                  vertical: 20,
                  horizontal: 35,
                ),
              ),
              child: const Text("Update Status"),
            ),
            const SizedBox(height: 20),
            (task.operNote != 'Not available')
                ? ElevatedButton(
                    onPressed: () {
                      TaskActionDialogs.showAddNoteDialog(
                          context, _noteController, (noteText) {
                        _services.addNote(context, task, noteText,
                            (updatedTicket) {
                          setState(() {
                            task = updatedTicket;
                          });
                          Provider.of<TaskProvider>(context, listen: false)
                              .fetchTicket();
                        }, () {
                          TaskActionDialogs.showStatusUpdateDialog(context, () {
                            _services.updateStatus(context, task, setState, () {
                              Provider.of<TaskProvider>(context, listen: false)
                                  .fetchTicket();
                            });
                          });
                        });
                      });
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.colorScheme.primary,
                      foregroundColor: theme.colorScheme.onPrimary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: const EdgeInsets.symmetric(
                        vertical: 20,
                        horizontal: 35,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Icon(Icons.edit), // Edit icon
                        SizedBox(width: 8), // Space between icon and text
                        Text("Edit note"),
                      ],
                    ),
                  )
                : ElevatedButton(
                    onPressed: () {
                      TaskActionDialogs.showAddNoteDialog(
                          context, _noteController, (noteText) {
                        _services.addNote(context, task, noteText,
                            (updatedTicket) {
                          setState(() {
                            task = updatedTicket;
                          });
                          Provider.of<TaskProvider>(context, listen: false)
                              .fetchTicket();
                        }, () {
                          TaskActionDialogs.showStatusUpdateDialog(context, () {
                            _services.updateStatus(context, task, setState, () {
                              Provider.of<TaskProvider>(context, listen: false)
                                  .fetchTicket();
                            });
                          });
                        });
                      });
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.colorScheme.primary,
                      foregroundColor: theme.colorScheme.onPrimary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: const EdgeInsets.symmetric(
                        vertical: 20,
                        horizontal: 35,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Icon(Icons.add), // Add icon
                        SizedBox(width: 8),
                        Text("Add a note"),
                      ],
                    ),
                  )
          ],
        ),
      );
    } else {
      return Center();
    }
  }
}
