import 'package:dima_project/util/screen_size_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:provider/provider.dart';
import 'package:dima_project/operator/task_manager/task_action/task_action_widget.dart';
import 'package:dima_project/models/ticket_model.dart';
import 'package:dima_project/models/user_model.dart';
import 'package:dima_project/operator/task_manager/task_provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

@GenerateNiceMocks([
  MockSpec<TaskProvider>(),
  MockSpec<ScreenSizeProvider>(),
  MockSpec<FirebaseAuth>(),
  MockSpec<FirebaseFirestore>(),
  MockSpec<DocumentReference>(),
  MockSpec<DocumentSnapshot>(),
  MockSpec<CollectionReference<Map<String, dynamic>>>(),
])
import 'task_action_test.mocks.dart';

class MockTaskActionServices extends Mock {
  void addNote(BuildContext context, Ticket task, String noteText,
      Function(Ticket) onUpdated, VoidCallback onUpdateStatus) {}
}

void main() {
  group('TaskActionWidget', () {
    late MockTaskProvider mockTaskProvider;
    late MockFirebaseFirestore mockFirestore;
    late MockCollectionReference mockUsersCollection;
    late MockDocumentReference<Map<String, dynamic>> mockTicketDocRef;
    late MockDocumentReference<Map<String, dynamic>> mockUserDocRef;
    late MockDocumentSnapshot<Map<String, dynamic>> mockUserDocSnap;
    late MockFirebaseAuth mockAuth;
    late MockDocumentSnapshot<Map<String, dynamic>> mockTicketDocSnap;

    final mockTicket = Ticket(
      title: 'Login Problem',
      status: 'Pending',
      description: 'User cannot login to the app',
      createdAt: Timestamp.fromDate(DateTime(2024, 1, 1)),
      id: 'ticket123',
      authId: 'user123',
      newMessageNotification: false,
      operNote: 'Operator note here',
      operNoteDate: Timestamp.fromDate(DateTime(2024, 1, 2)),
    );

    final mockTicket2 = Ticket(
      title: 'Connection Issue',
      status: 'In Progress',
      description: 'User cannot connect',
      createdAt: Timestamp.fromDate(DateTime(2024, 1, 1)),
      id: 'ticket456',
      authId: 'user123',
      newMessageNotification: false,
      operNote: 'Not available',
      operNoteDate: Timestamp.fromDate(DateTime(2024, 1, 2)),
    );

    final mockTicket3 = Ticket(
      title: 'Connection Issue ',
      status: 'Closed',
      description: 'User cannot connect',
      createdAt: Timestamp.fromDate(DateTime(2024, 1, 1)),
      id: 'ticket789',
      authId: 'user123',
      newMessageNotification: false,
      operNote: 'Not available',
      operNoteDate: Timestamp.fromDate(DateTime(2024, 1, 2)),
    );

    final mockUser = UserModel(
      balance: 0,
      email: 'test@example.com',
      id: 'user123',
      authId: '0UmjqamoFsM6UTBFXToTE14X5ku1',
      plan: 'basic',
      planId: 'plan-123',
      number: '1234567890',
      name: 'John',
      surname: 'Doe',
      isUser: true,
      notificationsEnabled: true,
    );

    setUp(() {
      mockTaskProvider = MockTaskProvider();
      mockFirestore = MockFirebaseFirestore();
      mockUsersCollection = MockCollectionReference();
      mockTicketDocRef = MockDocumentReference();
      mockUserDocRef = MockDocumentReference();
      mockUserDocSnap = MockDocumentSnapshot();
      mockAuth = MockFirebaseAuth();
      mockTicketDocSnap = MockDocumentSnapshot();

      when(mockFirestore.collection('users')).thenReturn(mockUsersCollection);
      when(mockUsersCollection.doc(mockUser.id)).thenReturn(mockUserDocRef);
      when(mockUserDocRef.get()).thenAnswer((_) async => mockUserDocSnap);
      when(mockUserDocSnap.exists).thenReturn(true);
      when(mockUserDocSnap.data()).thenReturn({
        'name': mockUser.name,
        'surname': mockUser.surname,
        'email': mockUser.email,
      });
      when(mockUserDocSnap.id).thenReturn(mockUser.id);

      // Add mock for tickets collection
      final mockTicketsCollection = MockCollectionReference();
      when(mockFirestore.collection('tickets'))
          .thenReturn(mockTicketsCollection);
      when(mockTicketsCollection.doc(any)).thenReturn(mockTicketDocRef);
      when(mockTicketDocRef.update(any)).thenAnswer((_) async {});
    });

    testWidgets('displays task details and user info',
        (WidgetTester tester) async {
      when(mockTaskProvider.getTicketById(mockTicket.id))
          .thenReturn(mockTicket);

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<TaskProvider>.value(value: mockTaskProvider),
          ],
          child: MaterialApp(
            home: TaskActionWidget(
              taskId: mockTicket.id,
              auth: mockAuth,
              firestore: mockFirestore,
            ),
          ),
        ),
      );

      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(find.text('Notes of the operator:'), findsOneWidget);
      expect(find.text('Edit note'), findsOneWidget);
    });

    testWidgets('displays task details and user info when no note is present',
        (WidgetTester tester) async {
      when(mockTaskProvider.getTicketById(mockTicket2.id))
          .thenReturn(mockTicket2);

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<TaskProvider>.value(value: mockTaskProvider),
          ],
          child: MaterialApp(
            home: TaskActionWidget(
              taskId: mockTicket2.id,
              auth: mockAuth,
              firestore: mockFirestore,
            ),
          ),
        ),
      );

      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(find.text('Add a note'), findsOneWidget);
    });

    testWidgets('Full flow: update status just by pressing Update button', //OK
        (tester) async {
      // Configure the ticket document snapshot
      when(mockTicketDocSnap.exists).thenReturn(true);

      when(mockTicketDocSnap.data()).thenReturn({
        'title': 'Login Problem',
        'status': 'Pending',
        'description': 'User cannot login to the app',
        'authId': 'user123',
        'operNote': 'Operator note here',
        'operNoteDate': Timestamp.fromDate(DateTime(2024, 1, 2)),
        'createdAt': Timestamp.fromDate(DateTime(2024, 1, 1)),
        'newMessageNotification': false,
      });

      // Mock the get() method to return the snapshot
      when(mockTicketDocRef.get()).thenAnswer((_) async => mockTicketDocSnap);

      when(mockTaskProvider.getTicketById(mockTicket.id))
          .thenReturn(mockTicket);

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<TaskProvider>.value(value: mockTaskProvider),
          ],
          child: MaterialApp(
            home: TaskActionWidget(
              taskId: mockTicket.id,
              auth: mockAuth,
              firestore: mockFirestore,
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Tap "Edit note" button
      final editNoteButton = find.text("Update Status");
      expect(editNoteButton, findsOneWidget);
      await tester.tap(editNoteButton);
      await tester.pumpAndSettle();

      // Fill in the note
      final title = find.text("Status Updating!");
      expect(title, findsOneWidget);
      // Press Save
      final saveButton = find.text("Confirm");
      expect(saveButton, findsOneWidget);
      await tester.tap(saveButton);
      await tester.pumpAndSettle();

      // Confirm: the dialog closes and state updates
      expect(find.text("Add a Note"), findsNothing);
    });

    testWidgets('Full flow: opens note dialog and saves note', (tester) async {
      when(mockTaskProvider.getTicketById(mockTicket.id))
          .thenReturn(mockTicket);

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<TaskProvider>.value(value: mockTaskProvider),
          ],
          child: MaterialApp(
            home: TaskActionWidget(
              taskId: mockTicket.id,
              auth: mockAuth,
              firestore: mockFirestore,
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Tap "Edit note" button
      final editNoteButton = find.text("Edit note");
      expect(editNoteButton, findsOneWidget);
      await tester.tap(editNoteButton);
      await tester.pumpAndSettle();

      // Fill in the note
      final inputField = find.byType(TextField);
      expect(inputField, findsOneWidget);
      await tester.enterText(inputField, "This is a test note");

      // Press Save
      final saveButton = find.text("Save");
      expect(saveButton, findsOneWidget);
      await tester.tap(saveButton);
      await tester.pumpAndSettle();

      // Confirm: the dialog closes and state updates
      expect(find.text("Add a Note"), findsNothing);
    });

    testWidgets('Full flow: opens note dialog and cancel note', (tester) async {
      when(mockTaskProvider.getTicketById(mockTicket.id))
          .thenReturn(mockTicket);

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<TaskProvider>.value(value: mockTaskProvider),
          ],
          child: MaterialApp(
            home: TaskActionWidget(
              taskId: mockTicket.id,
              auth: mockAuth,
              firestore: mockFirestore,
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Tap "Edit note" button
      final editNoteButton = find.text("Edit note");
      expect(editNoteButton, findsOneWidget);
      await tester.tap(editNoteButton);
      await tester.pumpAndSettle();

      // Fill in the note
      final inputField = find.byType(TextField);
      expect(inputField, findsOneWidget);
      await tester.enterText(inputField, "This is a test note");

      // Press Save
      final saveButton = find.text("Cancel");
      expect(saveButton, findsOneWidget);
      await tester.tap(saveButton);
      await tester.pumpAndSettle();

      // Confirm: the dialog closes and state updates
      expect(find.text("Add a Note"), findsNothing);
    });

    testWidgets('Full flow: not allow update', //OK
        (tester) async {
      // Configure the ticket document snapshot
      when(mockTicketDocSnap.exists).thenReturn(true);

      when(mockTicketDocSnap.data()).thenReturn({
        'title': 'Login Problem',
        'status': 'Pending',
        'description': 'User cannot login to the app',
        'authId': 'user123',
        'operNote': 'Operator note here',
        'operNoteDate': Timestamp.fromDate(DateTime(2024, 1, 2)),
        'createdAt': Timestamp.fromDate(DateTime(2024, 1, 1)),
        'newMessageNotification': false,
      });

      // Mock the get() method to return the snapshot
      when(mockTicketDocRef.get()).thenAnswer((_) async => mockTicketDocSnap);

      when(mockTaskProvider.getTicketById(mockTicket.id))
          .thenReturn(mockTicket);

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<TaskProvider>.value(value: mockTaskProvider),
          ],
          child: MaterialApp(
            home: TaskActionWidget(
              taskId: mockTicket.id,
              auth: mockAuth,
              firestore: mockFirestore,
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Tap "Edit note" button
      final editNoteButton = find.text("Update Status");
      expect(editNoteButton, findsOneWidget);
      await tester.tap(editNoteButton);
      await tester.pumpAndSettle();

      // Fill in the note
      final title = find.text("Status Updating!");
      expect(title, findsOneWidget);
      // Press Save
      final cancelButton = find.text("Cancel");
      expect(cancelButton, findsOneWidget);
      await tester.tap(cancelButton);
      await tester.pumpAndSettle();

      // Confirm: the dialog closes and state updates
      expect(find.text("Add a Note"), findsNothing);
    });

    testWidgets('Full flow: update status', (tester) async {
      // Configure the ticket document snapshot
      when(mockTicketDocSnap.id).thenReturn(mockTicket2.id);
      when(mockTicketDocSnap.exists).thenReturn(true);
      when(mockTicketDocSnap.data()).thenReturn({
        'title': 'Connection Issue',
        'status': 'In Progress',
        'description': 'User cannot connect',
        'authId': 'user123',
        'operNote': 'Not available',
        'operNoteDate': Timestamp.fromDate(DateTime(2024, 1, 2)),
        'createdAt': Timestamp.fromDate(DateTime(2024, 1, 1)),
        'newMessageNotification': false,
      });

      // Mock the get() method to return the snapshot
      when(mockTicketDocRef.get()).thenAnswer((_) async => mockTicketDocSnap);
      when(mockTaskProvider.getTicketById(mockTicket2.id))
          .thenReturn(mockTicket2);

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<TaskProvider>.value(value: mockTaskProvider),
          ],
          child: MaterialApp(
            home: TaskActionWidget(
              taskId: mockTicket2.id,
              auth: mockAuth,
              firestore: mockFirestore,
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Tap button
      final editNoteButton = find.text("Add a note");
      expect(editNoteButton, findsOneWidget);
      await tester.tap(editNoteButton);
      await tester.pumpAndSettle();

      // Fill in the note
      final inputField = find.byType(TextField);
      expect(inputField, findsOneWidget);
      await tester.enterText(inputField, "This is a test note");

      // Press Save
      final saveButton = find.text("Save");
      expect(saveButton, findsOneWidget);
      await tester.tap(saveButton);
      await tester.pumpAndSettle();

      final successButton = find.text("Success");
      expect(successButton, findsOneWidget);
      await tester.tap(successButton);
      await tester.pumpAndSettle();

      final updateStatusButton = find.text("Update ticket status");
      expect(updateStatusButton, findsOneWidget);
      await tester.tap(updateStatusButton);
      await tester.pumpAndSettle();

      // Fill in the note
      final title = find.text("Status Updating!");
      expect(title, findsOneWidget);
      // Press Save
      final confirmButton = find.text("Confirm");
      expect(confirmButton, findsOneWidget);
      await tester.tap(confirmButton);
      await tester.pumpAndSettle();

      // Confirm: the dialog closes and state updates
      expect(find.text("Update Status"), findsNothing);
    });

    testWidgets('Full flow: update status not allowed after insterting a note',
        (tester) async {
      // Configure the ticket document snapshot
      when(mockTicketDocSnap.id).thenReturn(mockTicket2.id);
      when(mockTicketDocSnap.exists).thenReturn(true);
      when(mockTicketDocSnap.data()).thenReturn({
        'title': 'Connection Issue',
        'status': 'In Progress',
        'description': 'User cannot connect',
        'authId': 'user123',
        'operNote': 'Not available',
        'operNoteDate': Timestamp.fromDate(DateTime(2024, 1, 2)),
        'createdAt': Timestamp.fromDate(DateTime(2024, 1, 1)),
        'newMessageNotification': false,
      });

      // Mock the get() method to return the snapshot
      when(mockTicketDocRef.get()).thenAnswer((_) async => mockTicketDocSnap);
      when(mockTaskProvider.getTicketById(mockTicket2.id))
          .thenReturn(mockTicket2);

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<TaskProvider>.value(value: mockTaskProvider),
          ],
          child: MaterialApp(
            home: TaskActionWidget(
              taskId: mockTicket2.id,
              auth: mockAuth,
              firestore: mockFirestore,
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Tap button
      final editNoteButton = find.text("Add a note");
      expect(editNoteButton, findsOneWidget);
      await tester.tap(editNoteButton);
      await tester.pumpAndSettle();

      // Fill in the note
      final inputField = find.byType(TextField);
      expect(inputField, findsOneWidget);
      await tester.enterText(inputField, "This is a test note");

      // Press Save
      final saveButton = find.text("Save");
      expect(saveButton, findsOneWidget);
      await tester.tap(saveButton);
      await tester.pumpAndSettle();

      final successButton = find.text("Success");
      expect(successButton, findsOneWidget);
      await tester.tap(successButton);
      await tester.pumpAndSettle();

      final updateStatusButton = find.text("Update ticket status");
      expect(updateStatusButton, findsOneWidget);
      await tester.tap(updateStatusButton);
      await tester.pumpAndSettle();

      // Fill in the note
      final title = find.text("Status Updating!");
      expect(title, findsOneWidget);
      // Press Save
      final cancelButton = find.text("Cancel");
      expect(cancelButton, findsOneWidget);
      await tester.tap(cancelButton);
      await tester.pumpAndSettle();

      // Confirm: the dialog closes and state updates
      expect(find.text("Update Status"), findsOneWidget);
    });

    testWidgets(
        'Full flow: update status not allowed after insterting a note v2',
        (tester) async {
      // Configure the ticket document snapshot
      when(mockTicketDocSnap.id).thenReturn(mockTicket2.id);
      when(mockTicketDocSnap.exists).thenReturn(true);
      when(mockTicketDocSnap.data()).thenReturn({
        'title': 'Connection Issue',
        'status': 'In Progress',
        'description': 'User cannot connect',
        'authId': 'user123',
        'operNote': 'Not available',
        'operNoteDate': Timestamp.fromDate(DateTime(2024, 1, 2)),
        'createdAt': Timestamp.fromDate(DateTime(2024, 1, 1)),
        'newMessageNotification': false,
      });

      // Mock the get() method to return the snapshot
      when(mockTicketDocRef.get()).thenAnswer((_) async => mockTicketDocSnap);
      when(mockTaskProvider.getTicketById(mockTicket2.id))
          .thenReturn(mockTicket2);

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<TaskProvider>.value(value: mockTaskProvider),
          ],
          child: MaterialApp(
            home: TaskActionWidget(
              taskId: mockTicket2.id,
              auth: mockAuth,
              firestore: mockFirestore,
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Tap button
      final editNoteButton = find.text("Add a note");
      expect(editNoteButton, findsOneWidget);
      await tester.tap(editNoteButton);
      await tester.pumpAndSettle();

      // Fill in the note
      final inputField = find.byType(TextField);
      expect(inputField, findsOneWidget);
      await tester.enterText(inputField, "This is a test note");

      // Press Save
      final saveButton = find.text("Save");
      expect(saveButton, findsOneWidget);
      await tester.tap(saveButton);
      await tester.pumpAndSettle();

      final successButton = find.text("Success");
      expect(successButton, findsOneWidget);
      await tester.tap(successButton);
      await tester.pumpAndSettle();

      final updateStatusButton = find.text("No");
      expect(updateStatusButton, findsOneWidget);
      await tester.tap(updateStatusButton);
      await tester.pumpAndSettle();

      // Confirm: the dialog closes and state updates
      expect(find.text("Update Status"), findsOneWidget);
    });

    testWidgets('Full flow: update status version 2', (tester) async {
      // Configure the ticket document snapshot
      when(mockTicketDocSnap.id).thenReturn(mockTicket2.id);
      when(mockTicketDocSnap.exists).thenReturn(true);
      when(mockTicketDocSnap.data()).thenReturn({
        'title': 'Connection Issue',
        'status': 'In Progress',
        'description': 'User cannot connect',
        'authId': 'user123',
        'operNote': 'Not available',
        'operNoteDate': Timestamp.fromDate(DateTime(2024, 1, 2)),
        'createdAt': Timestamp.fromDate(DateTime(2024, 1, 1)),
        'newMessageNotification': false,
      });

      when(mockTicketDocRef.get()).thenAnswer((_) async => mockTicketDocSnap);
      when(mockTaskProvider.getTicketById(mockTicket2.id))
          .thenReturn(mockTicket2);

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<TaskProvider>.value(value: mockTaskProvider),
          ],
          child: MaterialApp(
            home: TaskActionWidget(
              taskId: mockTicket2.id,
              auth: mockAuth,
              firestore: mockFirestore,
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Tap button
      final editNoteButton = find.text("Add a note");
      expect(editNoteButton, findsOneWidget);
      await tester.tap(editNoteButton);
      await tester.pumpAndSettle();

      // Fill in the note
      final inputField = find.byType(TextField);
      expect(inputField, findsOneWidget);
      await tester.enterText(inputField, "This is a test note");

      // Press Save
      final saveButton = find.text("Save");
      expect(saveButton, findsOneWidget);
      await tester.tap(saveButton);
      await tester.pumpAndSettle();

      final successButton = find.text("Success");
      expect(successButton, findsOneWidget);
      await tester.tap(successButton);
      await tester.pumpAndSettle();

      final updateStatusButton = find.text("Update ticket status");
      expect(updateStatusButton, findsOneWidget);
      await tester.tap(updateStatusButton);
      await tester.pumpAndSettle();

      // Fill in the note
      final title = find.text("Status Updating!");
      expect(title, findsOneWidget);
      // Press Save
      final confirmButton = find.text("Confirm");
      expect(confirmButton, findsOneWidget);
      await tester.tap(confirmButton);
      await tester.pumpAndSettle();

      // Confirm: the dialog closes and state updates
      expect(find.text("Update Status"), findsNothing);
    });

    testWidgets('Full flow: update status version 3', (tester) async {
      // Configure the ticket document snapshot
      when(mockTicketDocSnap.id).thenReturn(mockTicket.id);
      when(mockTicketDocSnap.exists).thenReturn(true);
      when(mockTicketDocSnap.data()).thenReturn({
        'title': 'Login Problem',
        'status': 'Pending',
        'description': 'User cannot login to the app',
        'authId': 'user123',
        'operNote': 'Operator note here',
        'operNoteDate': Timestamp.fromDate(DateTime(2024, 1, 2)),
        'createdAt': Timestamp.fromDate(DateTime(2024, 1, 1)),
        'newMessageNotification': false,
      });
      // Mock the get() method to return the snapshot
      when(mockTicketDocRef.get()).thenAnswer((_) async => mockTicketDocSnap);
      when(mockTaskProvider.getTicketById(mockTicket.id))
          .thenReturn(mockTicket);

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<TaskProvider>.value(value: mockTaskProvider),
          ],
          child: MaterialApp(
            home: TaskActionWidget(
              taskId: mockTicket.id,
              auth: mockAuth,
              firestore: mockFirestore,
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Tap "Edit note" button
      final editNoteButton = find.text("Edit note");
      expect(editNoteButton, findsOneWidget);
      await tester.tap(editNoteButton);
      await tester.pumpAndSettle();

      // Fill in the note
      final inputField = find.byType(TextField);
      expect(inputField, findsOneWidget);
      await tester.enterText(inputField, "This is a test note");

      // Press Save
      final saveButton = find.text("Save");
      expect(saveButton, findsOneWidget);
      await tester.tap(saveButton);
      await tester.pumpAndSettle();

      final successButton = find.text("Success");
      expect(successButton, findsOneWidget);
      await tester.tap(successButton);
      await tester.pumpAndSettle();

      final updateStatusButton = find.text("Update ticket status");
      expect(updateStatusButton, findsOneWidget);
      await tester.tap(updateStatusButton);
      await tester.pumpAndSettle();

      // Fill in the note
      final title = find.text("Status Updating!");
      expect(title, findsOneWidget);
      // Press Save
      final confirmButton = find.text("Confirm");
      expect(confirmButton, findsOneWidget);
      await tester.tap(confirmButton);
      await tester.pumpAndSettle();

      // Confirm: the dialog closes and state updates
      expect(find.text("Update Status"), findsOneWidget);
    });

    testWidgets('displays nothing in case of closed ticket', //OK
        (WidgetTester tester) async {
      when(mockTaskProvider.getTicketById(mockTicket3.id))
          .thenReturn(mockTicket3);

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<TaskProvider>.value(value: mockTaskProvider),
          ],
          child: MaterialApp(
            home: TaskActionWidget(
              taskId: mockTicket3.id,
              auth: mockAuth,
              firestore: mockFirestore,
            ),
          ),
        ),
      );

      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(find.byType(Center), findsOneWidget);
    });
  });
}
