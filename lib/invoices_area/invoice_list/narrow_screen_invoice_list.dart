import 'package:dima_project/home/home_provider.dart';
import 'package:dima_project/invoices_area/invoice_list/invoice_list_widget.dart';
import 'package:dima_project/models/invoice_model.dart';
import 'package:dima_project/operator/clients_manager/narrow_screen_client_card.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class NarrowScreenInvoiceList extends StatelessWidget {
  final Invoice invoice;
  final ThemeData theme;

  const NarrowScreenInvoiceList({
    Key? key,
    required this.invoice,
    required this.theme,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    ThemeData theme = Theme.of(context);
    final userProvider = Provider.of<HomeProvider>(context);
    return GestureDetector(
      onTap: () {
        navigateToInvoiceDetails(context, invoice, userProvider);
      },
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      "Date: ${DateFormat('dd/MM/yyyy').format(invoice.dueDate.toDate())}",
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              InfoRow(icon: Icons.info, text: invoice.status),
            ],
          ),
        ),
      ),
    );
  }
}
