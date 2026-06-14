import 'package:dima_project/home/home_provider.dart';
import 'package:dima_project/invoices_area/invoice_list/invoice_list_widget.dart';
import 'package:dima_project/invoices_area/invoice_list/invoice_provider.dart';
import 'package:dima_project/invoices_area/invoice_details/invoice_details_widget.dart'; // Add this import
import 'package:dima_project/models/invoice_model.dart';
import 'package:dima_project/models/phone_plan_model.dart';
import 'package:dima_project/models/user_model.dart';
import 'package:dima_project/util/screen_size_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:mockito/mockito.dart';

import '../../../provider/unit_test/invoiceProvider/invoice_provider_test.mocks.dart';

void main() {
  testWidgets("Show invoices list", (WidgetTester tester) async {
    final firestore = MockFirebaseFirestore();
    final auth = MockFirebaseAuth();
    final homeProvider = HomeProvider(firestore: firestore);

    homeProvider.setUserForTest(
      user: UserModel(
        id: 'UlDDR9AyHBR8p8A9D9DpVM4ghUt1',
        name: 'Test',
        surname: 'User',
        number: '1234567890',
        email: 'test@example.com',
        notificationsEnabled: true,
        plan: 'test_plan_id',
        planId: 'test_plan_id',
        balance: 10,
        authId: '',
        isUser: true,
      ),
      plan: PhonePlan(
        name: 'Test Plan',
        gb: 100,
        sms: 200,
        minutes: 300,
        planId: 'B2dSVwp2eFGAR17CUomO',
        price: 39,
      ),
    );

    final invoiceProvider =
        InvoiceListProvider(firestore: firestore, auth: auth);

    invoiceProvider.setInvoicesForTest([
      Invoice(
        id: '1',
        authId: 'user_123',
        amount: 100,
        issueDate: Timestamp.now(),
        dueDate: Timestamp.now(),
        payedDate: null,
        status: 'Pending',
        type: 0,
      ),
    ], []);

    final screenSizeProvider = ScreenSizeProvider();
    screenSizeProvider.setWidthForTest(1300);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<InvoiceListProvider>.value(
              value: invoiceProvider),
          ChangeNotifierProvider<ScreenSizeProvider>.value(
              value: screenSizeProvider),
          ChangeNotifierProvider<HomeProvider>.value(value: homeProvider),
        ],
        child: const MaterialApp(
          home: InvoiceListWidget(testMode: true),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text("No invoices yet"), findsNothing);
    expect(find.byType(ListView), findsOneWidget);
    expect(find.textContaining("Pending"), findsOneWidget);
  });

  testWidgets("Show invoices list in narrow screen",
      (WidgetTester tester) async {
    final firestore = MockFirebaseFirestore();
    final auth = MockFirebaseAuth();
    final homeProvider = HomeProvider(firestore: firestore);

    homeProvider.setUserForTest(
      user: UserModel(
        id: 'UlDDR9AyHBR8p8A9D9DpVM4ghUt1',
        name: 'Test',
        surname: 'User',
        number: '1234567890',
        email: 'test@example.com',
        notificationsEnabled: true,
        plan: 'test_plan_id',
        planId: 'test_plan_id',
        balance: 10,
        authId: '',
        isUser: true,
      ),
      plan: PhonePlan(
        name: 'Test Plan',
        gb: 100,
        sms: 200,
        minutes: 300,
        planId: 'B2dSVwp2eFGAR17CUomO',
        price: 39,
      ),
    );

    final invoiceProvider =
        InvoiceListProvider(firestore: firestore, auth: auth);

    invoiceProvider.setInvoicesForTest([
      Invoice(
        id: '1',
        authId: 'user_123',
        amount: 100,
        issueDate: Timestamp.now(),
        dueDate: Timestamp.now(),
        payedDate: null,
        status: 'Pending',
        type: 0,
      ),
    ], []);

    final screenSizeProvider = ScreenSizeProvider();
    screenSizeProvider.setWidthForTest(400);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<InvoiceListProvider>.value(
              value: invoiceProvider),
          ChangeNotifierProvider<ScreenSizeProvider>.value(
              value: screenSizeProvider),
          ChangeNotifierProvider<HomeProvider>.value(value: homeProvider),
        ],
        child: const MaterialApp(
          home: InvoiceListWidget(testMode: true),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text("No invoices yet"), findsNothing);
    expect(find.byType(ListView), findsOneWidget);
    expect(find.textContaining("Pending"), findsOneWidget);
  });
  testWidgets(
      'navigateToInvoiceDetails should navigate to InvoiceDetailsWidget with correct parameters',
      (WidgetTester tester) async {
    final firestore = MockFirebaseFirestore();
    final homeProvider = HomeProvider(firestore: firestore);
    final navigatorObserver = MockNavigatorObserver();

    final testInvoice = Invoice(
      id: '1',
      authId: 'user_123',
      amount: 100,
      issueDate: Timestamp.now(),
      dueDate: Timestamp.now(),
      payedDate: null,
      status: 'Pending',
      type: 0,
    );

    await tester.pumpWidget(
      MaterialApp(
        navigatorObservers: [navigatorObserver],
        home: Scaffold(
          body: Builder(
            builder: (BuildContext context) {
              return ElevatedButton(
                onPressed: () {
                  navigateToInvoiceDetails(
                    context,
                    testInvoice,
                    homeProvider,
                  );
                },
                child: const Text('Navigate to Invoice Details'),
              );
            },
          ),
        ),
      ),
    );

    // Verify that the button exists
    expect(find.text('Navigate to Invoice Details'), findsOneWidget);

    // Tap the button to trigger navigation
    await tester.tap(find.byType(ElevatedButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    verify(navigatorObserver.didPush(any, any)).called(2);

    expect(find.byType(FadeTransition), findsOneWidget);

    final FadeTransition fadeTransition =
        tester.widget(find.byType(FadeTransition));

    expect(fadeTransition.opacity.value, lessThan(1.0));

    await tester.pumpAndSettle();

    expect(find.byType(InvoiceDetailsWidget), findsOneWidget);

    final InvoiceDetailsWidget widget =
        tester.widget(find.byType(InvoiceDetailsWidget));
    expect(widget.invoice.id, equals(testInvoice.id));
    expect(widget.user, equals(homeProvider));
  });
}
