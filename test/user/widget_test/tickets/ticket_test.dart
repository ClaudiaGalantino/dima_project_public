import 'package:dima_project/models/ticket_model.dart';
import 'package:dima_project/tickets/ticket_details/ticket_details_widget.dart';
import 'package:dima_project/tickets/tickets_list/help_tickets_widget.dart';
import 'package:dima_project/tickets/tickets_list/tickets_provider.dart';
import 'package:dima_project/util/screen_size_provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

@GenerateNiceMocks([
  MockSpec<FirebaseFirestore>(),
  MockSpec<FirebaseAuth>(),
  MockSpec<TicketProvider>(),
  MockSpec<ScreenSizeProvider>(),
  MockSpec<CollectionReference<Map<String, dynamic>>>(),
  MockSpec<DocumentReference<Map<String, dynamic>>>(),
])
import 'ticket_test.mocks.dart';

void main() {
  late MockTicketProvider mockTicketProvider;
  late MockScreenSizeProvider mockScreenSizeProvider;
  late MockFirebaseFirestore mockFirebase;
  late MockFirebaseAuth mockAuth;
  late MockCollectionReference mockCollectionReference;
  late MockDocumentReference mockDocumentReference;

  setUp(() {
    mockTicketProvider = MockTicketProvider();
    mockScreenSizeProvider = MockScreenSizeProvider();
    mockFirebase = MockFirebaseFirestore();
    mockAuth = MockFirebaseAuth();
    mockCollectionReference = MockCollectionReference();
    mockDocumentReference = MockDocumentReference();
  });

  testWidgets("Show open ticket list on wide screen",
      (WidgetTester tester) async {
    final testTicket = Ticket(
      title: "Network Issue",
      id: "ticket_1",
      status: "Pending",
      description: "Internet is not working",
      createdAt: Timestamp.now(),
      authId: "user_123",
      newMessageNotification: true,
      operNote: null,
      operNoteDate: null,
    );

    when(mockTicketProvider.tickets).thenReturn([testTicket]);
    when(mockTicketProvider.ticketsHistory).thenReturn([]);
    when(mockTicketProvider.isLoading).thenReturn(false);

    // Still call the original helper since it might set up other necessary state
    mockTicketProvider.setTicketsForTest(
      open: [testTicket],
      history: [],
    );

    mockScreenSizeProvider.setWidthForTest(1300);
    when(mockScreenSizeProvider.width).thenReturn(1300);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<TicketProvider>.value(
              value: mockTicketProvider),
          ChangeNotifierProvider<ScreenSizeProvider>.value(
              value: mockScreenSizeProvider),
        ],
        child: MaterialApp(
          home: HelpTicketWidget(firestore: mockFirebase, auth: mockAuth),
        ),
      ),
    );

    // Initial build
    await tester.pump();

    // Execute any post-frame callbacks that might trigger fetchTicket()
    await tester.pump();

    // Wait for any animations to complete
    await tester.pumpAndSettle();

    // Now check for the ListView
    expect(find.byType(ListView), findsOneWidget);
    expect(find.textContaining("Pending"), findsOneWidget);
    expect(find.textContaining("New message!"), findsOneWidget);
  });

  testWidgets("Show open ticket list on narrow screen",
      (WidgetTester tester) async {
    final testTicket = Ticket(
      title: "Network Issue",
      id: "ticket_1",
      status: "Pending",
      description: "Internet is not working",
      createdAt: Timestamp.now(),
      authId: "user_123",
      newMessageNotification: true,
      operNote: null,
      operNoteDate: null,
    );

    when(mockTicketProvider.tickets).thenReturn([testTicket]);
    when(mockTicketProvider.ticketsHistory).thenReturn([]);
    when(mockTicketProvider.isLoading).thenReturn(false);

    mockTicketProvider.setTicketsForTest(
      open: [testTicket],
      history: [],
    );

    mockScreenSizeProvider.setWidthForTest(400);
    when(mockScreenSizeProvider.width).thenReturn(400);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<TicketProvider>.value(
              value: mockTicketProvider),
          ChangeNotifierProvider<ScreenSizeProvider>.value(
              value: mockScreenSizeProvider),
        ],
        child: MaterialApp(
          home: HelpTicketWidget(firestore: mockFirebase, auth: mockAuth),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.byType(ListView), findsOneWidget);
    expect(find.textContaining("Pending"), findsOneWidget);
    expect(find.textContaining("New message!"), findsOneWidget);
  });

  testWidgets('navigateToTicketDetails pushes TicketDetailsWidget',
      (WidgetTester tester) async {
    final testTicket = Ticket(
      title: "Network Issue",
      id: "ticket_1",
      status: "Pending",
      description: "Internet is not working",
      createdAt: Timestamp.now(),
      authId: "user_123",
      newMessageNotification: true,
      operNote: null,
      operNoteDate: null,
    );

    // Create mock objects for Firestore chain
    final mockCollectionReference = MockCollectionReference();
    final mockDocumentReference = MockDocumentReference();

    // Set up the complete mock chain
    when(mockFirebase.collection('tickets'))
        .thenReturn(mockCollectionReference);
    when(mockCollectionReference.doc(testTicket.id))
        .thenReturn(mockDocumentReference);
    when(mockDocumentReference.update({'newMessageNotification': false}))
        .thenAnswer((_) async => {});

    mockScreenSizeProvider.setWidthForTest(400);
    when(mockScreenSizeProvider.width).thenReturn(400);
    when(mockTicketProvider.tickets).thenReturn([testTicket]);
    when(mockTicketProvider.ticketsHistory).thenReturn([]);
    when(mockTicketProvider.isLoading).thenReturn(false);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<TicketProvider>.value(
              value: mockTicketProvider),
          ChangeNotifierProvider<ScreenSizeProvider>.value(
              value: mockScreenSizeProvider),
        ],
        child: MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: ElevatedButton(
                onPressed: () => navigateToTicketDetails(
                    context, testTicket, mockAuth, mockFirebase),
                child: Text('Go to Ticket Details'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Go to Ticket Details'));
    await tester.pumpAndSettle();

    expect(find.byType(TicketDetailsWidget), findsOneWidget);
  });
}
