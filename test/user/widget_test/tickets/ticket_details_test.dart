import 'package:dima_project/tickets/ticket_details/tickets_details_body.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:mockito/annotations.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:mockito/mockito.dart';
import 'package:dima_project/models/ticket_model.dart';
import 'package:dima_project/tickets/ticket_details/build_narrow_ticket_details.dart';
import 'package:dima_project/tickets/ticket_details/build_wide_ticket_details.dart';
import 'package:dima_project/tickets/ticket_details/ticket_details_widget.dart';
import 'package:dima_project/tickets/tickets_list/tickets_provider.dart';
import 'package:dima_project/util/screen_size_provider.dart';

@GenerateNiceMocks([
  MockSpec<FirebaseFirestore>(),
  MockSpec<FirebaseAuth>(),
  MockSpec<TicketProvider>(),
  MockSpec<ScreenSizeProvider>(),
  MockSpec<CollectionReference<Map<String, dynamic>>>(),
  MockSpec<DocumentReference<Map<String, dynamic>>>(),
  MockSpec<QuerySnapshot>(),
  MockSpec<DocumentSnapshot>(),
])
import 'ticket_details_test.mocks.dart';

void main() {
  late MockScreenSizeProvider mockScreenSizeProvider;
  late MockTicketProvider mockTicketProvider;
  late MockFirebaseFirestore mockFirestore;
  late MockFirebaseAuth mockAuth;
  late MockCollectionReference mockCollectionReference;
  late MockDocumentReference mockDocumentReference;

  setUp(() {
    mockScreenSizeProvider = MockScreenSizeProvider();
    mockTicketProvider = MockTicketProvider();
    mockFirestore = MockFirebaseFirestore();
    mockAuth = MockFirebaseAuth();
    mockCollectionReference = MockCollectionReference();
    mockDocumentReference = MockDocumentReference();
  });

  Ticket createTicket({
    required String status,
    bool hasNote = false,
    bool newMsg = false,
  }) {
    return Ticket(
      title: "Network Issue",
      id: "ticket_1",
      status: status,
      description: "Internet is not working",
      createdAt: Timestamp.now(),
      authId: "user_123",
      newMessageNotification: newMsg,
      operNote: hasNote ? "Issue resolved" : null,
      operNoteDate: hasNote ? Timestamp.now() : null,
    );
  }

  group('BuildNarrowTicketDetails', () {
    testWidgets('displays ticket without operator note', (tester) async {
      final ticket = createTicket(status: "Pending");

      mockScreenSizeProvider.setWidthForTest(400);

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: mockTicketProvider),
            ChangeNotifierProvider.value(value: mockScreenSizeProvider),
          ],
          child: MaterialApp(
            home: Scaffold(
              body: BuildNarrowTicketDetails(
                ticket: ticket,
                firestore: mockFirestore,
                auth: mockAuth,
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text("Problem type: Network Issue"), findsOneWidget);
      expect(find.text("Internet is not working"), findsOneWidget);
      expect(find.text("Notes of the operator:"), findsNothing);
    });

    testWidgets('displays operator notes when present', (tester) async {
      final ticket = createTicket(status: "Closed", hasNote: true);

      mockScreenSizeProvider.setWidthForTest(400);

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: mockTicketProvider),
            ChangeNotifierProvider.value(value: mockScreenSizeProvider),
          ],
          child: MaterialApp(
            home: Scaffold(
              body: BuildNarrowTicketDetails(
                ticket: ticket,
                firestore: mockFirestore,
                auth: mockAuth,
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text("Notes of the operator:"), findsOneWidget);
      expect(find.text("Issue resolved"), findsOneWidget);
    });
  });

  group('BuildWideTicketDetails', () {
    testWidgets('displays ticket info and operator notes', (tester) async {
      final ticket = createTicket(status: "Closed", hasNote: true);

      mockScreenSizeProvider.setWidthForTest(1300);

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<TicketProvider>.value(
                value: mockTicketProvider),
            ChangeNotifierProvider<ScreenSizeProvider>.value(
                value: mockScreenSizeProvider),
          ],
          child: MaterialApp(
            home: Scaffold(
              body: BuildWideTicketDetails(
                ticket: ticket,
                firestore: mockFirestore,
                auth: mockAuth,
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text("Issue resolved"), findsOneWidget);
      expect(find.text("Added on:"), findsOneWidget);
    });
  });

  group('TicketDetailsWidget', () {
    testWidgets('shows correct UI and updates Firestore', (tester) async {
      final ticket = createTicket(status: "Pending", newMsg: true);

      when(mockFirestore.collection('tickets'))
          .thenReturn(mockCollectionReference);
      when(mockCollectionReference.doc(ticket.id))
          .thenReturn(mockDocumentReference);
      when(mockDocumentReference.update({'newMessageNotification': false}))
          .thenAnswer((_) async => {});

      mockScreenSizeProvider.setWidthForTest(1300);

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<TicketProvider>.value(
                value: mockTicketProvider),
            ChangeNotifierProvider<ScreenSizeProvider>.value(
                value: mockScreenSizeProvider),
          ],
          child: MaterialApp(
            home: TicketDetailsWidget(
              ticket: ticket,
              firestore: mockFirestore,
              auth: mockAuth,
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text("Tickets Details"), findsOneWidget);
      expect(find.byIcon(Icons.picture_as_pdf), findsOneWidget);

      verify(mockFirestore.collection('tickets')).called(1);
      verify(mockDocumentReference.update({'newMessageNotification': false}))
          .called(1);
    });

    testWidgets('calls fetchTicket on provider update', (tester) async {
      final ticket =
          createTicket(status: "In Progress", newMsg: true, hasNote: true);

      when(mockFirestore.collection('tickets'))
          .thenReturn(mockCollectionReference);
      when(mockCollectionReference.doc(ticket.id))
          .thenReturn(mockDocumentReference);
      when(mockDocumentReference.update({'newMessageNotification': false}))
          .thenAnswer((_) async => {});

      mockScreenSizeProvider.setWidthForTest(1300);

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<TicketProvider>.value(
                value: mockTicketProvider),
            ChangeNotifierProvider<ScreenSizeProvider>.value(
                value: mockScreenSizeProvider),
          ],
          child: MaterialApp(
            home: TicketDetailsWidget(
              ticket: ticket,
              firestore: mockFirestore,
              auth: mockAuth,
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      verify(mockTicketProvider.fetchTicket()).called(1);
    });
  });

  testWidgets(
      ' TicketsDetailsBodyrenders BuildWideTicketDetails on wide screen',
      (tester) async {
    final ticket = createTicket(status: "Pending");

    // Set up wide screen size
    when(mockScreenSizeProvider.width).thenReturn(1300);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<ScreenSizeProvider>.value(
              value: mockScreenSizeProvider),
        ],
        child: MaterialApp(
          home: Scaffold(
            body: TicketsDetailsBody(
              ticket: ticket,
              firestore: mockFirestore,
              auth: mockAuth,
            ),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Verify BuildWideTicketDetails is in the tree
    expect(find.byType(BuildWideTicketDetails), findsOneWidget);
    expect(find.byType(BuildNarrowTicketDetails), findsNothing);
  });
}
