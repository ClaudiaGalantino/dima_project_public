import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dima_project/operator/user_provider.dart';
import 'package:dima_project/util/get_color_widget.dart';
import 'package:dima_project/util/screen_size_provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:dima_project/models/ticket_model.dart';
import 'package:dima_project/models/user_model.dart';
import 'package:dima_project/operator/task_manager/task_action/task_action_widget.dart';
import 'package:provider/provider.dart';

class TaskCardWidget extends StatefulWidget {
  final Ticket task;
  final UserModel? user;
  final FirebaseFirestore firestore;
  final FirebaseAuth auth;

  TaskCardWidget(
      {Key? key,
      required this.task,
      this.user,
      FirebaseAuth? auth,
      FirebaseFirestore? firestore})
      : auth = auth ?? FirebaseAuth.instance,
        firestore = firestore ?? FirebaseFirestore.instance,
        super(key: key);

  @override
  _TaskCardWidgetState createState() => _TaskCardWidgetState();
}

class _TaskCardWidgetState extends State<TaskCardWidget> {
  late UserModel? user;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();

    // IMPORTANT: Always use the passed user if available
    if (widget.user != null) {
      user = widget.user;
      isLoading = false;
    } else {
      // Only fetch if no user was passed
      context
          .read<UserProvider>()
          .retrieveUserData(widget.task.authId)
          .then((fetchedUser) {
        if (mounted) {
          setState(() {
            user = fetchedUser;
            isLoading = false;
          });
        }
      });
    }
  }

  @override
  void didUpdateWidget(covariant TaskCardWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.user != widget.user) {
      setState(() {
        user = widget.user;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = Provider.of<ScreenSizeProvider>(context);
    final theme = Theme.of(context);

    return screenSize.width > 1200
        ? Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.all(12),
              title: Row(
                children: [
                  // Status indicator
                  Container(
                    width: 120,
                    height: 80,
                    decoration: BoxDecoration(
                      color: GetColorWidget.getStatusColorTransparent(
                        widget.task.status,
                        'closed',
                        'in progress',
                        'pending',
                      ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Center(
                      child: Text(
                        widget.task.status,
                        style: TextStyle(
                          color: theme.colorScheme.tertiary,
                          fontSize: 18,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 40),
                  // Task Details
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.task.title,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 5),
                        if (isLoading)
                          const CircularProgressIndicator()
                        else if (user != null)
                          Row(
                            children: [
                              const Icon(Icons.person, color: Colors.grey),
                              const SizedBox(width: 8),
                              Text(
                                '${user!.name} ${user!.surname}',
                                style: const TextStyle(
                                  fontSize: 16,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        const SizedBox(height: 5),
                        Text(
                          'Description: ${widget.task.description}',
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => TaskActionWidget(
                        taskId: widget.task.id,
                        firestore: widget.firestore,
                        auth: widget.auth),
                  ),
                );
              },
            ),
          )
        : Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.all(12),
              title: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            color: GetColorWidget.getStatusColorTransparent(
                              widget.task.status,
                              'closed',
                              'in progress',
                              'pending',
                            ),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Center(
                            child: Text(
                              widget.task.status,
                              style: TextStyle(
                                color: theme.colorScheme.tertiary,
                                fontSize: 18,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        // Task Details
                        Text(
                          widget.task.title,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 5),
                        if (isLoading)
                          const CircularProgressIndicator()
                        else if (user != null)
                          Row(
                            children: [
                              const Icon(Icons.person, color: Colors.grey),
                              const SizedBox(width: 8),
                              Text(
                                '${user!.name} ${user!.surname}',
                                style: const TextStyle(
                                  fontSize: 16,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        const SizedBox(height: 5),
                        Text(
                          'Description: ${widget.task.description}',
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => TaskActionWidget(
                        taskId: widget.task.id,
                        firestore: widget.firestore,
                        auth: widget.auth),
                  ),
                );
              },
            ),
          );
  }
}
