import 'package:dima_project/generic/basic_empty_card_widget.dart';
import 'package:dima_project/home/home_provider.dart';
import 'package:dima_project/invoices_area/invoice_details/invoice_details_body_widget.dart';
import 'package:flutter/material.dart';
import 'package:dima_project/util/pdf_printer.dart';
import 'package:dima_project/models/invoice_model.dart';

class InvoiceDetailsWidget extends StatelessWidget {
  final Invoice invoice;
  final HomeProvider user;

  const InvoiceDetailsWidget(
      {Key? key, required this.invoice, required this.user})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    ThemeData theme = Theme.of(context);
    return Stack(children: [
      BasicEmptyCardWidget(
        title: "Invoice Details",
        body: InvoiceDetailsBody(invoice: invoice, user: user),
      ),
      Positioned(
        bottom: 20,
        left: 20,
        right: 20,
        child: ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: theme.colorScheme.primary,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
          onPressed: () async {
            print("Generating PDF invoice...");
            await PdfPrinter.generateAndSavePDFInv(invoice, context);
          },
          icon: Icon(Icons.picture_as_pdf, color: theme.colorScheme.onPrimary),
          label: Text("Generate PDF",
              style:
                  TextStyle(fontSize: 16, color: theme.colorScheme.onPrimary)),
        ),
      ),
    ]);
  }
}
