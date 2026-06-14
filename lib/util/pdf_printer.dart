import 'package:device_info_plus/device_info_plus.dart';
import 'package:dima_project/models/invoice_model.dart';
import 'package:dima_project/models/ticket_model.dart';
import 'package:dima_project/util/date_formatter.dart';
import 'package:external_path/external_path.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:permission_handler/permission_handler.dart';
import 'dart:async';
import 'package:universal_html/html.dart' as html;
import 'package:flutter/services.dart' show rootBundle;

class PlatformService {
  bool get isWeb => kIsWeb;
  bool get isMobile => !kIsWeb && (Platform.isAndroid || Platform.isIOS);
}

class PdfPrinter {
  final PlatformService? platformService;

  PdfPrinter({this.platformService});

  static Future<bool> _requestPer(Permission permission) async {
    AndroidDeviceInfo build = await DeviceInfoPlugin().androidInfo;
    if (build.version.sdkInt >= 33) {
      var re =
          await requestPermissionFunction(Permission.manageExternalStorage);
      if (re.isGranted) {
        return true;
      } else {
        return false;
      }
    } else {
      if (await checkPermissionFunction(permission)) {
        return true;
      } else {
        var re = await requestPermissionFunction(permission);
        if (re.isGranted) {
          return true;
        } else {
          return false;
        }
      }
    }
  }

  static Future<void> generateAndSavePDFTic(
      Ticket ticket, BuildContext context) async {
    try {
      final pdf = await _createTicketPDF(ticket);
      await saveAndOpenPDFForTest(
        pdf: pdf,
        filename: "ticket_${ticket.id}.pdf",
        context: context,
        platformService: PlatformService(),
      );
    } catch (e) {
      showErrorFunction(context, "Error generating Ticket PDF: $e");
    }
  }

  static Future<void> generateAndSavePDFInv(
      Invoice invoice, BuildContext context) async {
    try {
      final pdf = await _createInvoicePDF(invoice);
      await saveAndOpenPDFForTest(
        pdf: pdf,
        filename: "invoice_${invoice.id}.pdf",
        context: context,
        platformService: PlatformService(),
      );
    } catch (e) {
      showErrorFunction(context, "Error generating Invoice PDF: $e");
    }
  }

  static Future<pw.Document> _createTicketPDF(Ticket ticket) async {
    final pdf = pw.Document(
      // Configurazione per gestire meglio pagine multiple e overflow
      pageMode: PdfPageMode.outlines,
      version: PdfVersion.pdf_1_5,
    );
    final robotoRegular =
        pw.Font.ttf(await rootBundle.load("assets/fonts/Roboto-Regular.ttf"));
    final robotoBold =
        pw.Font.ttf(await rootBundle.load("assets/fonts/Roboto-Bold.ttf"));

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: pw.EdgeInsets.all(32),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Center(
                child: pw.Text('Ticket Details',
                    style: pw.TextStyle(
                      fontSize: 24,
                      fontWeight: pw.FontWeight.bold,
                      font: robotoBold,
                    )),
              ),
              pw.SizedBox(height: 20),
              pw.Divider(),
              pw.SizedBox(height: 10),
              pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text('Problem type: ',
                      style: pw.TextStyle(
                          fontSize: 16,
                          font: robotoBold,
                          fontWeight: pw.FontWeight.bold)),
                  pw.Expanded(
                    child: pw.Text(ticket.title,
                        style: pw.TextStyle(fontSize: 16, font: robotoRegular)),
                  ),
                ],
              ),
              pw.SizedBox(height: 10),
              pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text('ticket ID: ',
                      style: pw.TextStyle(
                          fontSize: 16,
                          font: robotoBold,
                          fontWeight: pw.FontWeight.bold)),
                  pw.Expanded(
                    child: pw.Text(ticket.id,
                        style: pw.TextStyle(fontSize: 16, font: robotoRegular)),
                  ),
                ],
              ),
              pw.SizedBox(height: 10),
              pw.Container(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text('Description: ',
                        style: pw.TextStyle(
                            fontSize: 16,
                            font: robotoBold,
                            fontWeight: pw.FontWeight.bold)),
                    pw.SizedBox(height: 5),
                    pw.Container(
                      child: pw.Text(
                        ticket.description,
                        style: pw.TextStyle(fontSize: 16, font: robotoRegular),
                        textAlign: pw.TextAlign.justify,
                        maxLines: null,
                      ),
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 10),
              pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text('Status: ',
                      style: pw.TextStyle(
                          fontSize: 16,
                          font: robotoBold,
                          fontWeight: pw.FontWeight.bold)),
                  pw.Expanded(
                    child: pw.Text(ticket.status,
                        style: pw.TextStyle(fontSize: 16, font: robotoRegular)),
                  ),
                ],
              ),
              pw.SizedBox(height: 10),
              pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text('Created: ',
                      style: pw.TextStyle(
                          fontSize: 16,
                          font: robotoBold,
                          fontWeight: pw.FontWeight.bold)),
                  pw.Expanded(
                    child: pw.Text(DateFormatter.formatDate(ticket.createdAt),
                        style: pw.TextStyle(fontSize: 16, font: robotoRegular)),
                  ),
                ],
              ),
              pw.SizedBox(height: 10),
              pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text('Note from operator: ',
                      style: pw.TextStyle(
                          fontSize: 16,
                          font: robotoBold,
                          fontWeight: pw.FontWeight.bold)),
                  pw.Expanded(
                    child: pw.Text(ticket.operNote ?? 'No notes available yet',
                        style: pw.TextStyle(fontSize: 16, font: robotoRegular)),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
    return pdf;
  }

  static Future<pw.Document> _createInvoicePDF(Invoice invoice) async {
    final pdf = pw.Document(
      // Configurazione per gestire meglio pagine multiple e overflow
      pageMode: PdfPageMode.outlines,
      version: PdfVersion.pdf_1_5,
    );
    final robotoRegular =
        pw.Font.ttf(await rootBundle.load("assets/fonts/Roboto-Regular.ttf"));
    final robotoBold =
        pw.Font.ttf(await rootBundle.load("assets/fonts/Roboto-Bold.ttf"));

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: pw.EdgeInsets.all(32),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Center(
                child: pw.Text('Invoice Details',
                    style: pw.TextStyle(
                        fontSize: 24,
                        fontWeight: pw.FontWeight.bold,
                        font: robotoBold)),
              ),
              pw.SizedBox(height: 20),
              pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text('Invoice type: ',
                      style: pw.TextStyle(
                          fontSize: 16,
                          font: robotoBold,
                          fontWeight: pw.FontWeight.bold)),
                  pw.Expanded(
                    child: pw.Text(
                      invoice.type == 0
                          ? 'Charge'
                          : invoice.type == 1
                              ? 'New plan'
                              : 'Renewal',
                      style: pw.TextStyle(fontSize: 16, font: robotoRegular),
                    ),
                  ),
                ],
              ),
              pw.SizedBox(height: 10),
              pw.Divider(),
              pw.SizedBox(height: 10),
              pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text('Invoice ID: ',
                      style: pw.TextStyle(
                          fontSize: 16,
                          font: robotoBold,
                          fontWeight: pw.FontWeight.bold)),
                  pw.Expanded(
                    child: pw.Text(invoice.id,
                        style: pw.TextStyle(fontSize: 16, font: robotoRegular)),
                  ),
                ],
              ),
              pw.SizedBox(height: 10),
              pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text('Amount: ',
                      style: pw.TextStyle(
                          fontSize: 16,
                          font: robotoBold,
                          fontWeight: pw.FontWeight.bold)),
                  pw.Expanded(
                    child: pw.Text('${invoice.amount} €',
                        style: pw.TextStyle(fontSize: 16, font: robotoRegular)),
                  ),
                ],
              ),
              pw.SizedBox(height: 10),
              pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text('Issued: ',
                      style: pw.TextStyle(
                          fontSize: 16,
                          font: robotoBold,
                          fontWeight: pw.FontWeight.bold)),
                  pw.Expanded(
                    child: pw.Text(DateFormatter.formatDate(invoice.issueDate),
                        style: pw.TextStyle(fontSize: 16, font: robotoRegular)),
                  ),
                ],
              ),
              pw.SizedBox(height: 10),
              pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text('Due: ',
                      style: pw.TextStyle(
                          fontSize: 16,
                          font: robotoBold,
                          fontWeight: pw.FontWeight.bold)),
                  pw.Expanded(
                    child: pw.Text(DateFormatter.formatDate(invoice.dueDate),
                        style: pw.TextStyle(fontSize: 16, font: robotoRegular)),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
    return pdf;
  }

  static Future<void> savePDFtoDownloads(
      pw.Document pdf, String filename, BuildContext context) async {
    final bytes = await pdf.save();

    // Richiesta permessi su Android 13+
    final status = await Permission.manageExternalStorage.request();
    if (!status.isGranted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text("Permesso negato. Impossibile salvare il PDF. :((("),
        backgroundColor: Colors.red,
      ));
      return;
    }

    try {
      final downloadsPath =
          await ExternalPath.getExternalStoragePublicDirectory(
              ExternalPath.DIRECTORY_DOWNLOAD);
      final file = File('$downloadsPath/$filename');
      await file.writeAsBytes(bytes);

      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text("PDF salvato in:\n$downloadsPath/$filename"),
      ));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text("Errore nel salvataggio: $e"),
        backgroundColor: Colors.red,
      ));
    }
  }

  static void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  static void _showError(BuildContext context, String error) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(error), backgroundColor: Colors.red),
    );
  }

  static Future<void> _saveAndOpenPDF({
    required pw.Document pdf,
    required String filename,
    required BuildContext context,
    required PlatformService platformService,
  }) async {
    final bytes = await pdf.save();

    if (platformService.isWeb) {
      final blob = html.Blob([bytes], 'application/pdf');
      final url = html.Url.createObjectUrlFromBlob(blob);
      final anchor = html.AnchorElement(href: url)
        ..setAttribute('download', filename)
        ..click();
      await Future.delayed(const Duration(seconds: 2));
      html.Url.revokeObjectUrl(url);

      _showMessage(context, "PDF scaricato: $filename");
    } else {
      try {
        // Request permissions
        if (platformService.isMobile) {
          if (!await _requestPer(Permission.storage)) {
            _showError(context, "Storage permission denied.");
            return;
          }
        }

        Directory? directory;

        if (Platform.isAndroid) {
          // Use external_path package to get Downloads directory
          final downloadsPath =
              await ExternalPath.getExternalStoragePublicDirectory(
                  ExternalPath.DIRECTORY_DOWNLOAD);
          directory = Directory(downloadsPath);
        } else {
          // For iOS and other platforms, use the application documents directory
          directory = await getApplicationDocumentsDirectory();
        }

        final path = "${directory.path}/$filename";
        final file = File(path);
        await file.writeAsBytes(bytes);

        _showMessage(
          context,
          "PDF salvato in: ${directory.path}\n\nAprilo dalla cartella Download.",
        );
      } catch (e) {
        _showError(context, "Errore nel salvataggio: $e");
      }
    }
  }

  /// Exposed only for unit testing
  @visibleForTesting
  static Future<pw.Document> createTicketPDFForTest(Ticket ticket) async {
    return await _createTicketPDF(ticket);
  }

  /// Exposed only for unit testing
  @visibleForTesting
  static Future<pw.Document> createInvoicePDFForTest(Invoice invoice) async {
    return await _createInvoicePDF(invoice);
  }

  /// Exposed only for unit testing
  @visibleForTesting
  static Future<void> savePDFtoDownloadsForTest({
    required pw.Document pdf,
    required String filename,
    required BuildContext context,
  }) async {
    await savePDFtoDownloads(pdf, filename, context);
  }

  @visibleForTesting
  static Future<bool> Function(Permission) requestPermissionForTest =
      _requestPer;

  @visibleForTesting
  static Future<void> Function({
    required pw.Document pdf,
    required String filename,
    required BuildContext context,
    required PlatformService platformService,
  }) saveAndOpenPDFForTest = _saveAndOpenPDF;

  // For testing only
  static Future<PermissionStatus> requestPermission(
      Permission permission) async {
    return permission.request();
  }

  static Future<bool> checkPermission(Permission permission) async {
    return permission.isGranted;
  }

  // For test mocking
  static Future<PermissionStatus> Function(Permission)
      requestPermissionFunction = requestPermission;
  static Future<bool> Function(Permission) checkPermissionFunction =
      checkPermission;

  // Expose testable functions for error and message handling
  static void Function(BuildContext, String) showErrorFunction = _showError;
  static void Function(BuildContext, String) showMessageFunction = _showMessage;

  // Public accessors for testing
  @visibleForTesting
  static void Function(BuildContext, String) get defaultShowError => _showError;

  @visibleForTesting
  static void Function(BuildContext, String) get defaultShowMessage =>
      _showMessage;

  // For testing only
  static void showErrorForTest(BuildContext context, String message) {
    showErrorFunction(context, message);
  }

  static void showMessageForTest(BuildContext context, String message) {
    showMessageFunction(context, message);
  }
}
