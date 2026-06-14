import 'package:dima_project/tickets/tickets_list/NewTicket/new_ticket_provider.dart';
import 'package:dima_project/tickets/tickets_list/NewTicket/new_ticket_widget.dart';
import 'package:dima_project/tickets/tickets_list/tickets_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:provider/provider.dart';

@GenerateNiceMocks([
  MockSpec<NewTicketProvider>(),
  MockSpec<TicketProvider>(),
])
import 'new_ticket_test.mocks.dart';

void main() {
  late MockNewTicketProvider mockNewTicketProvider;
  late MockTicketProvider mockTicketProvider;

  setUp(() {
    mockNewTicketProvider = MockNewTicketProvider();
    mockTicketProvider = MockTicketProvider();
  });

  testWidgets('submits ticket through form', (WidgetTester tester) async {
    when(mockNewTicketProvider.isLoading).thenReturn(false);
    when(mockNewTicketProvider.sendTicket(any, any))
        .thenAnswer((_) async => true);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<NewTicketProvider>.value(
              value: mockNewTicketProvider),
          ChangeNotifierProvider<TicketProvider>.value(
              value: mockTicketProvider),
        ],
        child: MaterialApp(
          home: NewTicketWidget(),
        ),
      ),
    );

    // Select "Internet" as the issue type
    await tester.tap(find.text('Internet'));
    await tester.pumpAndSettle();

    // Enter a description
    await tester.enterText(find.byType(TextFormField), 'Connection is slow');
    await tester.tap(find.text('Send'));
    await tester.pumpAndSettle();

    // Verify sendTicket is called
    verify(mockNewTicketProvider.sendTicket('Internet', 'Connection is slow'))
        .called(1);
  });

  testWidgets('shows success alert and triggers when ticket is sent',
      (WidgetTester tester) async {
    when(mockNewTicketProvider.isLoading).thenReturn(false);
    when(mockNewTicketProvider.sendTicket(any, any))
        .thenAnswer((_) async => true);
    when(mockTicketProvider.fetchTicket()).thenAnswer((_) async {});

    final navKey = GlobalKey<NavigatorState>();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<NewTicketProvider>.value(
              value: mockNewTicketProvider),
          ChangeNotifierProvider<TicketProvider>.value(
              value: mockTicketProvider),
        ],
        child: MaterialApp(
          navigatorKey: navKey,
          home: NewTicketWidget(),
        ),
      ),
    );

    // Select "Internet"
    await tester.tap(find.text('Internet'));
    await tester.pumpAndSettle();

    // Enter description
    await tester.enterText(find.byType(TextFormField), 'Connection is slow');
    await tester.tap(find.text('Send'));
    await tester.pumpAndSettle(); // Let the AlertDialog appear

    // Tap the OK button on the dialog
    expect(find.text('Success!'), findsOneWidget);
    expect(
        find.text('Your ticket was successfully delivered.'), findsOneWidget);

    await tester
        .tap(find.text('OK')); // this assumes default dialog button is 'OK'
    await tester.pumpAndSettle(); // Let Navigator.pop and fetchTicket run

    // Verify all expected behaviors
    verify(mockNewTicketProvider.sendTicket('Internet', 'Connection is slow'))
        .called(1);
    verify(mockTicketProvider.fetchTicket()).called(1);
  });

  testWidgets('tapping "Contract" reveals the form and sets selected option',
      (WidgetTester tester) async {
    final mockNewTicketProvider = MockNewTicketProvider();
    final mockTicketProvider = MockTicketProvider();

    when(mockNewTicketProvider.isLoading).thenReturn(false);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<NewTicketProvider>.value(
              value: mockNewTicketProvider),
          ChangeNotifierProvider<TicketProvider>.value(
              value: mockTicketProvider),
        ],
        child: const MaterialApp(
          home: NewTicketWidget(),
        ),
      ),
    );

    // Tap the "Contract" button
    await tester.tap(find.text('Contract'));
    await tester.pumpAndSettle(); // Let animations finish

    // Verify that the form is now visible
    expect(find.textContaining('Problem: Contract'), findsOneWidget);
    expect(find.byType(TextFormField), findsOneWidget); // Description field
  });

  testWidgets('tapping "Invoices" reveals the form and sets selected option',
      (WidgetTester tester) async {
    final mockNewTicketProvider = MockNewTicketProvider();
    final mockTicketProvider = MockTicketProvider();

    when(mockNewTicketProvider.isLoading).thenReturn(false);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<NewTicketProvider>.value(
              value: mockNewTicketProvider),
          ChangeNotifierProvider<TicketProvider>.value(
              value: mockTicketProvider),
        ],
        child: const MaterialApp(
          home: NewTicketWidget(),
        ),
      ),
    );

    // Tap the "Contract" button
    await tester.tap(find.text('Invoices'));
    await tester.pumpAndSettle(); // Let animations finish

    // Verify that the form is now visible
    expect(find.textContaining('Problem: Invoices'), findsOneWidget);
    expect(find.byType(TextFormField), findsOneWidget); // Description field
  });

  testWidgets('tapping "Other" reveals the form and sets selected option',
      (WidgetTester tester) async {
    final mockNewTicketProvider = MockNewTicketProvider();
    final mockTicketProvider = MockTicketProvider();

    when(mockNewTicketProvider.isLoading).thenReturn(false);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<NewTicketProvider>.value(
              value: mockNewTicketProvider),
          ChangeNotifierProvider<TicketProvider>.value(
              value: mockTicketProvider),
        ],
        child: const MaterialApp(
          home: NewTicketWidget(),
        ),
      ),
    );

    // Tap the "Contract" button
    await tester.tap(find.text('Other'));
    await tester.pumpAndSettle(); // Let animations finish

    // Verify that the form is now visible
    expect(find.textContaining('Problem: Other'), findsOneWidget);
    expect(find.byType(TextFormField), findsOneWidget); // Description field
  });
}
