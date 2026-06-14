import 'package:dima_project/home/home_provider.dart';
import 'package:dima_project/invoices_area/invoice_details/invoice_details_body_widget.dart';
import 'package:dima_project/invoices_area/invoice_details/invoice_details_widget.dart';
import 'package:dima_project/invoices_area/invoice_list/invoice_provider.dart';

import 'package:dima_project/models/invoice_model.dart';
import 'package:dima_project/models/phone_plan_model.dart';
import 'package:dima_project/models/user_model.dart';
import 'package:dima_project/util/screen_size_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../provider/unit_test/invoiceProvider/invoice_provider_test.mocks.dart';

void main() {
  testWidgets("Show invoices in big screen", (WidgetTester tester) async {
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

    Invoice invoice = Invoice(
      id: '1',
      authId: 'user_123',
      amount: 100,
      issueDate: Timestamp.now(),
      dueDate: Timestamp.now(),
      payedDate: null,
      status: 'Pending',
      type: 0,
    );

    final screenSizeProvider = ScreenSizeProvider();
    screenSizeProvider.setWidthForTest(1500);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<InvoiceListProvider>.value(
              value: invoiceProvider),
          ChangeNotifierProvider<ScreenSizeProvider>.value(
              value: screenSizeProvider),
          ChangeNotifierProvider<HomeProvider>.value(value: homeProvider),
        ],
        child: MaterialApp(
          home: InvoiceDetailsWidget(invoice: invoice, user: homeProvider),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text("No invoices yet"), findsNothing);
    expect(find.textContaining("Invoice"), findsAny);
  });

  testWidgets("Show invoices body in big screen", (WidgetTester tester) async {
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

    Invoice invoice = Invoice(
      id: '1',
      authId: 'user_123',
      amount: 100,
      issueDate: Timestamp.now(),
      dueDate: Timestamp.now(),
      payedDate: null,
      status: 'Pending',
      type: 0,
    );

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
        child: MaterialApp(
          home: SingleChildScrollView(
            child: InvoiceDetailsBody(invoice: invoice, user: homeProvider),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text("No invoices yet"), findsNothing);
    expect(find.textContaining("Invoice ID"), findsOneWidget);
  });
}
