import 'package:dima_project/home/home_provider.dart';
import 'package:dima_project/util/date_formatter.dart';
import 'package:dima_project/util/get_color_widget.dart';
import 'package:flutter/material.dart';
import '../../models/invoice_model.dart';

class InvoiceDetailsBody extends StatelessWidget {
  final Invoice invoice;
  final HomeProvider user;

  const InvoiceDetailsBody(
      {Key? key, required this.invoice, required this.user})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (invoice.id == 'unknown') {
      return const Center(
          child: Text(
        "Invoice not found",
        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ));
    }

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (invoice.type == 0)
            Text(
              "Invoice for charge",
              style: Theme.of(context).textTheme.titleLarge,
            ),
          if (invoice.type == 1)
            Text(
              "Invoice for plan upgrade",
              style: Theme.of(context).textTheme.titleLarge,
            ),
          const SizedBox(height: 16),
          Text(
            "Invoice ID:",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          Text("${invoice.id}"),
          const Divider(),
          Text(
            "Client:",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          Text(
              "${user.user?.name ?? 'Unknown'} ${user.user?.surname ?? 'Unknown'}"),
          const Divider(),
          Text(
            "Total:",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          Text("€ ${invoice.amount}"),
          const Divider(),
          Text(
            "Issue date:",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          Text(DateFormatter.formatDate(invoice.issueDate)),
          const Divider(),
          Text(
            "Due date:",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          Text(DateFormatter.formatDate(invoice.dueDate)),
          if (invoice.payedDate != null) ...[
            const Divider(),
            Text(
              "Payed date:",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            Text(DateFormatter.formatDate(invoice.payedDate!)),
          ],
          const Divider(),
          Container(
            decoration: BoxDecoration(
              color: GetColorWidget.getStatusColor(
                invoice.status,
                'payed',
                'pending',
                'overdue',
              ).withAlpha(38),
              borderRadius: BorderRadius.circular(8),
            ),
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: GetColorWidget.getStatusColor(
                      invoice.status,
                      'payed',
                      'pending',
                      'overdue',
                    ),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 10),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text(invoice.status),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
