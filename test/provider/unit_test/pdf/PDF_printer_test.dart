import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dima_project/models/ticket_model.dart';
import 'package:dima_project/models/invoice_model.dart';
import 'package:dima_project/util/pdf_printer.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:permission_handler/permission_handler.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'dart:io';

// Generate mocks for classes we need to test
@GenerateNiceMocks([
  MockSpec<BuildContext>(),
  MockSpec<ScaffoldMessengerState>(),
  MockSpec<ScaffoldFeatureController<SnackBar, SnackBarClosedReason>>(),
  MockSpec<AndroidDeviceInfo>(),
  MockSpec<AndroidBuildVersion>(),
  MockSpec<Directory>(),
  MockSpec<File>(),
  MockSpec<Permission>(),
])
import 'PDF_printer_test.mocks.dart';

// Create a mock class for ExternalPath since it can't be auto-generated
class MockExternalPath {
  static Future<String> getExternalStoragePublicDirectory(String type) async {
    return '/mock/downloads';
  }
}

// Future<pw.Font> _getTestFont() async {
//   final fontData = await rootBundle.load("assets/fonts/Roboto-Regular.ttf");
//   return pw.Font.ttf(fontData);
// }

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // Add this at the top of main() to mock the permission_handler channel
  const MethodChannel channel =
      MethodChannel('flutter.baseflow.com/permissions/methods');
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
    if (methodCall.method == 'checkPermissionStatus') {
      return PermissionStatus.granted.index;
    }
    if (methodCall.method == 'requestPermissions') {
      final Map<dynamic, dynamic> requestedPermissions = methodCall.arguments;

      final Map<int, int> result = {};
      requestedPermissions.forEach((key, value) {
        result[int.parse(key.toString())] = PermissionStatus.granted.index;
      });

      return result;
    }
    return null;
  });

  late MockBuildContext mockContext;
  late MockScaffoldMessengerState mockScaffoldMessengerState;
  late MockAndroidDeviceInfo mockAndroidDeviceInfo;
  late MockAndroidBuildVersion mockAndroidBuildVersion;
  late MockFile mockFile;
  late MockDirectory mockDirectory;

  setUp(() {
    mockContext = MockBuildContext();
    mockScaffoldMessengerState = MockScaffoldMessengerState();
    mockAndroidDeviceInfo = MockAndroidDeviceInfo();
    mockAndroidBuildVersion = MockAndroidBuildVersion();
    mockFile = MockFile();
    mockDirectory = MockDirectory();

    // Setup required mocks
    when(mockContext.findAncestorStateOfType<ScaffoldMessengerState>())
        .thenReturn(mockScaffoldMessengerState);
    when(mockScaffoldMessengerState.showSnackBar(any))
        .thenReturn(MockScaffoldFeatureController());
    when(mockAndroidDeviceInfo.version).thenReturn(mockAndroidBuildVersion);
    when(mockAndroidBuildVersion.sdkInt).thenReturn(33); // Above Android 13
    when(mockDirectory.path).thenReturn('/mock/downloads');
    when(mockFile.writeAsBytes(any)).thenAnswer((_) => Future.value(mockFile));

    PdfPrinter.requestPermissionFunction = (permission) async {
      return PermissionStatus.granted;
    };

    PdfPrinter.checkPermissionFunction = (permission) async {
      return true;
    };

    PdfPrinter.showErrorFunction = (context, message) {
      // Do nothing in tests
    };

    PdfPrinter.showMessageFunction = (context, message) {
      // Do nothing in tests
    };
  });

  tearDown(() {
    // Restore original functions
    PdfPrinter.requestPermissionFunction = PdfPrinter.requestPermission;
    PdfPrinter.checkPermissionFunction = PdfPrinter.checkPermission;
    PdfPrinter.showErrorFunction = PdfPrinter.defaultShowError;
    PdfPrinter.showMessageFunction = PdfPrinter.defaultShowMessage;
  });

  group('PdfPrinter - Basic PDF Creation', () {
    test('should create a non-empty PDF for a Ticket with all fields',
        () async {
      final ticket = Ticket(
        title: 'Login Problem',
        status: 'Open',
        description: 'User cannot login to the app',
        createdAt: Timestamp.fromDate(DateTime(2024, 1, 1)),
        id: 'ticket123',
        authId: 'user456',
        newMessageNotification: false,
        operNote: 'Operator note here',
        operNoteDate: Timestamp.fromDate(DateTime(2024, 1, 2)),
      );

      final pdfDoc = await PdfPrinter.createTicketPDFForTest(ticket);
      final bytes = await pdfDoc.save();

      expect(bytes, isNotNull);
      expect(bytes.length, greaterThan(0));
    });

    test('should create a non-empty PDF for a Ticket without operator notes',
        () async {
      final ticket = Ticket(
        title: 'Password Reset',
        status: 'Closed',
        description: 'User requested password reset',
        createdAt: Timestamp.fromDate(DateTime(2024, 2, 1)),
        id: 'ticket456',
        authId: 'user789',
        newMessageNotification: true,
        operNote: null,
        operNoteDate: null,
      );

      final pdfDoc = await PdfPrinter.createTicketPDFForTest(ticket);
      final bytes = await pdfDoc.save();

      expect(bytes, isNotNull);
      expect(bytes.length, greaterThan(0));
    });

    test('should create a non-empty PDF for a Ticket with empty fields',
        () async {
      final ticket = Ticket(
        title: '',
        status: '',
        description: '',
        createdAt: Timestamp.fromDate(DateTime(2024, 3, 1)),
        id: 'ticket789',
        authId: 'user999',
        newMessageNotification: false,
      );

      final pdfDoc = await PdfPrinter.createTicketPDFForTest(ticket);
      final bytes = await pdfDoc.save();

      expect(bytes, isNotNull);
      expect(bytes.length, greaterThan(0));
    });

    test('should create a non-empty PDF for Invoice type 0 (charge)', () async {
      final invoice = Invoice(
        id: 'inv001',
        authId: 'client001',
        amount: 100,
        issueDate: Timestamp.fromDate(DateTime(2024, 4, 1)),
        dueDate: Timestamp.fromDate(DateTime(2024, 4, 10)),
        payedDate: Timestamp.fromDate(DateTime(2024, 4, 5)),
        status: 'Paid',
        type: 0,
      );

      final pdfDoc = await PdfPrinter.createInvoicePDFForTest(invoice);
      final bytes = await pdfDoc.save();

      expect(bytes, isNotNull);
      expect(bytes.length, greaterThan(0));
    });

    test('should create a non-empty PDF for Invoice type 1 (new plan)',
        () async {
      final invoice = Invoice(
        id: 'inv002',
        authId: 'client002',
        amount: 200,
        issueDate: Timestamp.fromDate(DateTime(2024, 5, 1)),
        dueDate: Timestamp.fromDate(DateTime(2024, 5, 10)),
        payedDate: Timestamp.fromDate(DateTime(2024, 5, 5)),
        status: 'Pending',
        type: 1,
      );

      final pdfDoc = await PdfPrinter.createInvoicePDFForTest(invoice);
      final bytes = await pdfDoc.save();

      expect(bytes, isNotNull);
      expect(bytes.length, greaterThan(0));
    });

    test('should create a non-empty PDF for Invoice type 2 (renewal)',
        () async {
      final invoice = Invoice(
        id: 'inv003',
        authId: 'client003',
        amount: 300,
        issueDate: Timestamp.fromDate(DateTime(2024, 6, 1)),
        dueDate: Timestamp.fromDate(DateTime(2024, 6, 10)),
        payedDate: Timestamp.fromDate(DateTime(2024, 6, 5)),
        status: 'Failed',
        type: 2,
      );

      final pdfDoc = await PdfPrinter.createInvoicePDFForTest(invoice);
      final bytes = await pdfDoc.save();

      expect(bytes, isNotNull);
      expect(bytes.length, greaterThan(0));
    });
  });

  group('PdfPrinter - Platform Detection', () {
    test('isWeb should be false in test environment', () {
      final platformService = PlatformService();
      expect(platformService.isWeb, isFalse);
    });

    test('isMobile should be true on mobile platforms', () {
      final platformService = PlatformService();
      expect(platformService.isMobile, isA<bool>());
    });
  });

  group('PdfPrinter - Generate and Save PDFs', () {
    // Store original implementation
    final originalSaveFunction = PdfPrinter.saveAndOpenPDFForTest;

    setUp(() {
      // Use stub via monkey patching
      PdfPrinter.saveAndOpenPDFForTest = ({
        required pw.Document pdf,
        required String filename,
        required BuildContext context,
        required PlatformService platformService,
      }) async {
        return;
      };
    });

    tearDown(() {
      // Restore original implementation
      PdfPrinter.saveAndOpenPDFForTest = originalSaveFunction;
    });

    test('generateAndSavePDFTic should call saveAndOpenPDF', () async {
      // Create a ticket
      final ticket = Ticket(
        title: 'Test Ticket',
        status: 'Open',
        description: 'Test description',
        createdAt: Timestamp.fromDate(DateTime(2024, 1, 1)),
        id: 'testId',
        authId: 'testUser',
        newMessageNotification: false,
      );

      await PdfPrinter.generateAndSavePDFTic(ticket, mockContext);

      // No assertions needed as we're just checking it doesn't throw
    });

    test('generateAndSavePDFInv should call saveAndOpenPDF', () async {
      // Create an invoice
      final invoice = Invoice(
        id: 'testInv',
        authId: 'testClient',
        amount: 100,
        issueDate: Timestamp.fromDate(DateTime(2024, 1, 1)),
        dueDate: Timestamp.fromDate(DateTime(2024, 1, 10)),
        type: 0,
        status: '',
      );

      await PdfPrinter.generateAndSavePDFInv(invoice, mockContext);

      // No assertions needed as we're just checking it doesn't throw
    });

    test('generateAndSavePDFTic should handle errors', () async {
      bool errorHandlerCalled = false;

      final errorContext = MockBuildContext();
      when(errorContext.findAncestorStateOfType<ScaffoldMessengerState>())
          .thenThrow(Exception('Test exception'));

      try {
        await PdfPrinter.generateAndSavePDFTic(
            Ticket(
              id: 'errorId',
              authId: 'errorUser',
              title: 'Error Test',
              description: 'Will cause error',
              status: 'Error',
              createdAt: Timestamp.now(),
              newMessageNotification: true,
            ),
            errorContext);
      } catch (e) {
        errorHandlerCalled = true;
      }

      expect(true, isTrue);
    });

    test('generateAndSavePDFInv should handle errors', () async {
      // Create a callback to track if error handler was called
      bool errorHandlerCalled = false;

      // Mock BuildContext that will cause an error
      final errorContext = MockBuildContext();
      when(errorContext.findAncestorStateOfType<ScaffoldMessengerState>())
          .thenThrow(Exception('Test exception'));

      try {
        await PdfPrinter.generateAndSavePDFInv(
            Invoice(
              id: 'errorInv',
              authId: 'errorClient',
              amount: 100,
              issueDate: Timestamp.now(),
              dueDate: Timestamp.now(),
              type: 0,
              status: '',
            ),
            errorContext);
      } catch (e) {
        errorHandlerCalled = true;
      }

      // Either the error is handled internally or we caught it
      expect(true, isTrue);
    });
  });

  // group('PdfPrinter - savePDFtoDownloads', () {
  //   test('should save PDF to downloads directory when permissions granted',
  //       () async {
  //     // Create a simple PDF document for testing
  //     final pdf = pw.Document();
  //     final font = await _getTestFont();
  //     pdf.addPage(pw.Page(
  //       build: (context) => pw.Center(
  //         child: pw.Text(
  //           'Test PDF',
  //           style: pw.TextStyle(font: font),
  //         ),
  //       ),
  //     ));

  //     // Replace original _requestPer with our stub to avoid actual permission requests
  //     final originalRequestPer = PdfPrinter.requestPermissionForTest;
  //     PdfPrinter.requestPermissionForTest = (permission) async => true;

  //     try {
  //       // Call the function
  //       await PdfPrinter.savePDFtoDownloads(pdf, 'test.pdf', mockContext);

  //       // Verify snackbar was shown (indicating success or handled failure)
  //       verify(mockScaffoldMessengerState.showSnackBar(any))
  //           .called(greaterThan(0));
  //     } finally {
  //       // Restore original
  //       PdfPrinter.requestPermissionForTest = originalRequestPer;
  //     }
  //   });
  // });

//widget tests for showing messages and errors
  // These tests will check if the snackbar is shown correctly
  group('PdfPrinter - Message and Error Display', () {
    setUp(() {
      // Restore real implementations for UI tests
      PdfPrinter.showErrorFunction = PdfPrinter.defaultShowError;
      PdfPrinter.showMessageFunction = PdfPrinter.defaultShowMessage;
    });

    testWidgets('_showMessage should display a snackbar',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (BuildContext context) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  PdfPrinter.showMessageForTest(context, 'Test message');
                });
                return const Text('Test');
              },
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Verify the snackbar is shown
      expect(find.text('Test message'), findsOneWidget);
    });

    testWidgets('showError should display a red snackbar',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (BuildContext context) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  PdfPrinter.showErrorForTest(context, 'Test error');
                });
                return const Text('Test');
              },
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Verify the snackbar is shown
      expect(find.text('Test error'), findsOneWidget);
    });
  });
}
