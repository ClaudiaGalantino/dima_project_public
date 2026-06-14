import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../util/show_dialog.dart';
import '../tickets_provider.dart';
import 'new_ticket_provider.dart';

class NewTicketWidget extends StatefulWidget {
  const NewTicketWidget({super.key});

  @override
  _NewTicketWidgetState createState() => _NewTicketWidgetState();
}

class _NewTicketWidgetState extends State<NewTicketWidget> {
  final _formKey = GlobalKey<FormState>();
  bool showForm = false;
  int motivationChoice = 0;
  String selectedOption = "";
  TextEditingController descriptionController =
      TextEditingController(); // Controller per la descrizione

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: const Color(0xFF0F9BB7),
      appBar: AppBar(
        title: const Text("Create a new ticket"),
        backgroundColor: const Color(0xFF0F9BB7),
        foregroundColor: theme.colorScheme.onPrimary,
      ),
      body: Center(
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Schermata opzioni
            AnimatedPositioned(
              duration: const Duration(milliseconds: 300),
              left: showForm ? -MediaQuery.of(context).size.width : 0,
              right: showForm ? MediaQuery.of(context).size.width : 0,
              child: SingleChildScrollView(
                child: SizedBox(
                  height: MediaQuery.of(context).size.height -
                      AppBar().preferredSize.height -
                      MediaQuery.of(context).padding.top -
                      MediaQuery.of(context).padding.bottom,
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(
                              vertical: 20, horizontal: 30),
                          child: Text(
                            "Select the type of problem",
                            style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: theme.colorScheme.onPrimary),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                              vertical: 10, horizontal: 20),
                          child: ElevatedButton(
                            onPressed: () {
                              setState(() {
                                motivationChoice = 1;
                                selectedOption = "Internet";
                                showForm = true;
                              });
                            },
                            style: ElevatedButton.styleFrom(
                              minimumSize: const Size(double.infinity, 60),
                            ),
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                const Align(
                                  alignment: Alignment.center,
                                  child: Text("Internet",
                                      style: TextStyle(fontSize: 18)),
                                ),
                                const Align(
                                  alignment: Alignment.centerRight,
                                  child:
                                      Icon(Icons.arrow_forward_ios, size: 20),
                                ),
                              ],
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                              vertical: 10, horizontal: 20),
                          child: ElevatedButton(
                            onPressed: () {
                              setState(() {
                                motivationChoice = 2;
                                selectedOption = "Invoices";
                                showForm = true;
                              });
                            },
                            style: ElevatedButton.styleFrom(
                              minimumSize: const Size(double.infinity, 60),
                            ),
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                const Align(
                                  alignment: Alignment.center,
                                  child: Text("Invoices",
                                      style: TextStyle(fontSize: 18)),
                                ),
                                const Align(
                                  alignment: Alignment.centerRight,
                                  child:
                                      Icon(Icons.arrow_forward_ios, size: 20),
                                ),
                              ],
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                              vertical: 10, horizontal: 20),
                          child: ElevatedButton(
                            onPressed: () {
                              setState(() {
                                motivationChoice = 3;
                                selectedOption = "Contract";
                                showForm = true;
                              });
                            },
                            style: ElevatedButton.styleFrom(
                              minimumSize: const Size(double.infinity, 60),
                            ),
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                const Align(
                                  alignment: Alignment.center,
                                  child: Text("Contract",
                                      style: TextStyle(fontSize: 18)),
                                ),
                                const Align(
                                  alignment: Alignment.centerRight,
                                  child:
                                      Icon(Icons.arrow_forward_ios, size: 20),
                                ),
                              ],
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                              vertical: 10, horizontal: 20),
                          child: ElevatedButton(
                            onPressed: () {
                              setState(() {
                                motivationChoice = 4;
                                selectedOption = "Other";
                                showForm = true;
                              });
                            },
                            style: ElevatedButton.styleFrom(
                              minimumSize: const Size(double.infinity, 60),
                            ),
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                const Align(
                                  alignment: Alignment.center,
                                  child: Text("Other",
                                      style: TextStyle(fontSize: 18)),
                                ),
                                const Align(
                                  alignment: Alignment.centerRight,
                                  child:
                                      Icon(Icons.arrow_forward_ios, size: 20),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // Form
            AnimatedPositioned(
              duration: const Duration(milliseconds: 300),
              left: showForm ? 0 : MediaQuery.of(context).size.width,
              right: showForm ? 0 : -MediaQuery.of(context).size.width,
              child: SingleChildScrollView(
                // Add this SingleChildScrollView wrapper
                child: Form(
                  key: _formKey,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      // This is the Column that's overflowing (line 211)
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Your for
                        Padding(
                          padding: const EdgeInsets.only(bottom: 16.0),
                          child: Text(
                            "Problem: $selectedOption",
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: theme.colorScheme.onPrimary,
                            ),
                          ),
                        ),
                        Container(
                          decoration: BoxDecoration(
                            color: theme.colorScheme.onPrimary,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: TextFormField(
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter a description of the problem';
                              }
                              return null;
                            },
                            controller: descriptionController,
                            decoration: InputDecoration(
                              labelText: "Description",
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              filled: true,
                              fillColor: Color.fromRGBO(255, 255, 255, 0.3),
                            ),
                            maxLines: 4,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Column(
                          children: [
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 0, vertical: 10),
                              child: ElevatedButton(
                                onPressed: () {
                                  setState(() {
                                    showForm = false;
                                  });
                                },
                                style: ElevatedButton.styleFrom(
                                  minimumSize: const Size(double.infinity, 60),
                                ),
                                child: const Center(
                                  child: Text("Back"),
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 0, vertical: 10),
                              child: Consumer<NewTicketProvider>(
                                builder: (context, provider, child) {
                                  return ElevatedButton(
                                    onPressed: provider.isLoading
                                        ? null
                                        : () async {
                                            if (_formKey.currentState!
                                                .validate()) {
                                              String description =
                                                  descriptionController.text;
                                              bool sendResult =
                                                  await provider.sendTicket(
                                                      selectedOption,
                                                      description);
                                              if (sendResult) {
                                                AlertHelper.showSimpleAlert(
                                                  context,
                                                  "Success!",
                                                  "Your ticket was successfully delivered.",
                                                  onClose: () {
                                                    Provider.of<TicketProvider>(
                                                            context,
                                                            listen: false)
                                                        .fetchTicket();
                                                    Navigator.pop(context);
                                                  },
                                                );
                                              }
                                            }
                                          },
                                    style: ElevatedButton.styleFrom(
                                      minimumSize:
                                          const Size(double.infinity, 60),
                                    ),
                                    child: provider.isLoading
                                        ? SizedBox(
                                            width: 24,
                                            height: 24,
                                            child: CircularProgressIndicator(
                                              color:
                                                  theme.colorScheme.onPrimary,
                                              strokeWidth: 2,
                                            ),
                                          )
                                        : const Center(
                                            child: Text("Send"),
                                          ),
                                  );
                                },
                              ),
                            ),
                          ],
                        )
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
