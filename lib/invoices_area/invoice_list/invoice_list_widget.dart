import 'package:dima_project/generic/double_face_tab_widget.dart';
import 'package:dima_project/invoices_area/invoice_list/invoice_provider.dart';
import 'package:dima_project/invoices_area/invoice_list/narrow_screen_invoice_list.dart';
import 'package:dima_project/invoices_area/invoice_list/wide_screen_invoice_list.dart';

import 'package:dima_project/models/invoice_model.dart';
import 'package:dima_project/util/screen_size_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../invoice_details/invoice_details_widget.dart';
import 'package:dima_project/home/home_provider.dart';

class InvoiceListWidget extends StatefulWidget {
  final bool testMode;
  const InvoiceListWidget({super.key, this.testMode = false});

  @override
  State<InvoiceListWidget> createState() => _InvoiceListWidgetState();
}

class _InvoiceListWidgetState extends State<InvoiceListWidget> {
  @override
  void initState() {
    super.initState();
    if (!widget.testMode) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Provider.of<InvoiceListProvider>(context, listen: false)
            .fetchInvoices();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return DoubleFaceTabWidget(
      bodyForFace1: InvoiceList(type: "open"),
      bodyForFace2: InvoiceList(type: "history"),
      face1Title: "Open",
      face2Title: "History",
      inverseColor: true,
      isFloatingButton: false,
    );
  }
}

class InvoiceList extends StatelessWidget {
  final String type;

  const InvoiceList({Key? key, required this.type}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final invoiceProvider = Provider.of<InvoiceListProvider>(context);
    final theme = Theme.of(context);
    final screenSizeProvider = Provider.of<ScreenSizeProvider>(context);
    bool isWideScreen = screenSizeProvider.width > 1200;

    final invoices = type == 'open'
        ? invoiceProvider.invoices
        : invoiceProvider.invoicesHistory;

    return RefreshIndicator(
      onRefresh: () async {
        await invoiceProvider.fetchInvoices();
      },
      child: invoiceProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : invoices.isEmpty
              ? const Center(child: Text("No invoices yet"))
              : ListView.builder(
                  itemCount: invoices.length,
                  itemBuilder: (context, index) {
                    final invoice = invoices[index];
                    return isWideScreen
                        ? WideScreenInvoiceList(
                            invoice: invoice,
                            theme: theme,
                          )
                        : NarrowScreenInvoiceList(
                            invoice: invoice,
                            theme: theme,
                          );
                  },
                ),
    );
  }
}

void navigateToInvoiceDetails(
    BuildContext context, Invoice invoice, HomeProvider userProvider) {
  Navigator.push(
    context,
    PageRouteBuilder(
      transitionDuration: Duration(milliseconds: 500),
      pageBuilder: (context, animation, secondaryAnimation) {
        return FadeTransition(
          opacity: animation,
          child: InvoiceDetailsWidget(
            invoice: invoice,
            user: userProvider,
          ),
        );
      },
    ),
  );
}
