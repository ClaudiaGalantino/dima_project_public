import 'package:flutter/material.dart';

class TaskActionDialogs {
  static void showAddNoteDialog(
    BuildContext context,
    TextEditingController controller,
    Function(String) onSave,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Add a Note"),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: "Enter your note here...",
            border: OutlineInputBorder(),
          ),
          maxLines: 5,
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              controller.clear();
            },
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                onSave(controller.text.trim());
                Navigator.of(context).pop();
                controller.clear();
              }
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

  static void showStatusUpdateDialog(
    BuildContext context,
    VoidCallback onConfirm,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Status Updating!"),
        content: const Text("Are you sure you want to update the status?"),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              onConfirm();
            },
            child: const Text("Confirm"),
          ),
        ],
      ),
    );
  }

  static void showNoteSuccessDialog(
    BuildContext context,
    VoidCallback onUpdateStatus,
  ) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text("Success"),
          content: const Text(
              "Note added successfully. Do you want to update the status?"),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text("No"),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                onUpdateStatus();
              },
              child: const Text("Update ticket status"),
            ),
          ],
        );
      },
    );
  }
}
