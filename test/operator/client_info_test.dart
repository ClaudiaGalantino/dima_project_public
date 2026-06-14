import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dima_project/home/home_provider.dart';
import 'package:dima_project/invoices_area/invoice_list/invoice_provider.dart';
import 'package:dima_project/models/user_model.dart';
import 'package:dima_project/operator/clients_manager/client_info_widget.dart';
import 'package:dima_project/operator/task_manager/task_manager_widget.dart';
import 'package:dima_project/operator/task_manager/task_provider.dart';
import 'package:dima_project/operator/user_provider.dart';
import 'package:dima_project/tickets/tickets_list/tickets_provider.dart';
import 'package:dima_project/util/screen_size_provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:provider/provider.dart';

@GenerateNiceMocks([
  MockSpec<UserProvider>(),
  MockSpec<ScreenSizeProvider>(),
  MockSpec<HomeProvider>(),
  MockSpec<InvoiceListProvider>(),
  MockSpec<TicketProvider>(),
  MockSpec<FirebaseAuth>(),
  MockSpec<FirebaseFirestore>(),
  MockSpec<TaskProvider>(),
])
import 'client_info_test.mocks.dart';

void main() {
  late MockFirebaseAuth mockAuth;
  late MockFirebaseFirestore mockFirestore;
  setUp(() {
    mockAuth = MockFirebaseAuth();
    mockFirestore = MockFirebaseFirestore();
  });
  testWidgets('ClientInfoWidget loads and displays user data desktop',
      (WidgetTester tester) async {
    final mockUserProvider = MockUserProvider();
    final mockInvoiceProvider = MockInvoiceListProvider();
    final mockTicketProvider = MockTicketProvider();

    // Create a test user
    var mockUser = UserModel(
      balance: 0,
      email: 'test@example.com',
      id: 'user-id-123',
      authId: '0UmjqamoFsM6UTBFXToTE14X5ku1',
      plan: 'basic',
      planId: 'plan-123',
      number: '1234567890',
      name: 'John',
      surname: 'Doe',
      isUser: true,
      notificationsEnabled: true,
    );
    var userList = [mockUser];

    when(mockUserProvider.fetchUserList()).thenAnswer((_) async => {});
    when(mockUserProvider.userList).thenReturn(userList);
    when(mockInvoiceProvider.fetchAllUsersInvoices(userList)).thenAnswer(
        (_) async => {'0UmjqamoFsM6UTBFXToTE14X5ku1': 2}); // Use authId
    when(mockTicketProvider.fetchAllUsersTickets(userList)).thenAnswer(
        (_) async => {'0UmjqamoFsM6UTBFXToTE14X5ku1': 1}); // Use authId

    // ScreenSizeProvider: screen width > 1200 to test WideScreenClientCard
    final screenSizeProvider = ScreenSizeProvider();
    screenSizeProvider.setWidthForTest(1300);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<UserProvider>.value(value: mockUserProvider),
          ChangeNotifierProvider<InvoiceListProvider>.value(
              value: mockInvoiceProvider),
          ChangeNotifierProvider<TicketProvider>.value(
              value: mockTicketProvider),
          ChangeNotifierProvider<ScreenSizeProvider>.value(
              value: screenSizeProvider),
        ],
        child: MaterialApp(
          home: ClientInfoWidget(auth: mockAuth, firestore: mockFirestore),
        ),
      ),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pumpAndSettle();

    // Verify UI content
    expect(find.text('John Doe'), findsWidgets);
    expect(find.text('test@example.com'), findsOneWidget);
    expect(find.text('1234567890'), findsOneWidget);
    expect(find.text('basic'), findsOneWidget);
    expect(find.text('2'), findsOneWidget); // Overdue count
    expect(find.text('Pending: 1'), findsOneWidget); // Pending count
  });

  testWidgets('ClientInfoWidget loads and displays user data mobile',
      (WidgetTester tester) async {
    final mockUserProvider = MockUserProvider();
    final mockInvoiceProvider = MockInvoiceListProvider();
    final mockTicketProvider = MockTicketProvider();

    // Create a test user
    var mockUser = UserModel(
      balance: 0,
      email: 'test@example.com',
      id: 'user-id-123',
      authId: '0UmjqamoFsM6UTBFXToTE14X5ku1',
      plan: 'basic',
      planId: 'plan-123',
      number: '1234567890',
      name: 'John',
      surname: 'Doe',
      isUser: true,
      notificationsEnabled: true,
    );
    var userList = [mockUser];

    when(mockUserProvider.fetchUserList()).thenAnswer((_) async => {});
    when(mockUserProvider.userList).thenReturn(userList);

    when(mockTicketProvider.fetchAllUsersTickets(userList))
        .thenAnswer((_) async => {'0UmjqamoFsM6UTBFXToTE14X5ku1': 1});

    // ScreenSizeProvider: screen width > 1200 to test WideScreenClientCard
    final screenSizeProvider = ScreenSizeProvider();
    screenSizeProvider.setWidthForTest(500);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<UserProvider>.value(value: mockUserProvider),
          ChangeNotifierProvider<InvoiceListProvider>.value(
              value: mockInvoiceProvider),
          ChangeNotifierProvider<TicketProvider>.value(
              value: mockTicketProvider),
          ChangeNotifierProvider<ScreenSizeProvider>.value(
              value: screenSizeProvider),
        ],
        child: MaterialApp(
          home: ClientInfoWidget(auth: mockAuth, firestore: mockFirestore),
        ),
      ),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pumpAndSettle();

    // Verify UI content
    expect(find.text('John Doe'), findsWidgets);
    expect(find.text('test@example.com'), findsOneWidget);
    expect(find.text('1234567890'), findsOneWidget);
    expect(find.text('basic'), findsOneWidget);
    expect(find.text('Pending: 1'), findsOneWidget); // Pending count
  });

  testWidgets('ClientInfo Pending button is pressed',
      (WidgetTester tester) async {
    final mockUserProvider = MockUserProvider();
    final mockInvoiceProvider = MockInvoiceListProvider();
    final mockTicketProvider = MockTicketProvider();
    final mockTaskProvider = MockTaskProvider();
    final mockHomeProvider = MockHomeProvider();

    // Create a test user
    var mockUser = UserModel(
      balance: 0,
      email: 'test@example.com',
      id: 'user-id-123',
      authId: '0UmjqamoFsM6UTBFXToTE14X5ku1',
      plan: 'basic',
      planId: 'plan-123',
      number: '1234567890',
      name: 'John',
      surname: 'Doe',
      isUser: true,
      notificationsEnabled: true,
    );
    var userList = [mockUser];

    when(mockUserProvider.fetchUserList()).thenAnswer((_) async => {});
    when(mockUserProvider.userList).thenReturn(userList);
    when(mockTicketProvider.fetchAllUsersTickets(userList))
        .thenAnswer((_) async => {'0UmjqamoFsM6UTBFXToTE14X5ku1': 1});

    // ScreenSizeProvider setup
    final screenSizeProvider = ScreenSizeProvider();
    screenSizeProvider.setWidthForTest(1300);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<UserProvider>.value(value: mockUserProvider),
          ChangeNotifierProvider<InvoiceListProvider>.value(
              value: mockInvoiceProvider),
          ChangeNotifierProvider<TicketProvider>.value(
              value: mockTicketProvider),
          ChangeNotifierProvider<HomeProvider>.value(value: mockHomeProvider),
          ChangeNotifierProvider<ScreenSizeProvider>.value(
              value: screenSizeProvider),
          ChangeNotifierProvider<TaskProvider>.value(value: mockTaskProvider),
        ],
        child: MaterialApp(
          home: ClientInfoWidget(auth: mockAuth, firestore: mockFirestore),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Find the Pending button
    final pendingButton = find.text('Pending: 1');
    expect(pendingButton, findsOneWidget);

    // Tap on the pending button
    await tester.tap(pendingButton);
    await tester.pumpAndSettle();

    // Verify navigation to TaskManagerWidget
    expect(find.byType(TaskManagerWidget), findsOneWidget);

    // Verify correct parameters were passed
    final TaskManagerWidget taskWidget =
        tester.widget(find.byType(TaskManagerWidget));
    expect(taskWidget.name, 'John');
    expect(taskWidget.surname, 'Doe');
  });
}
