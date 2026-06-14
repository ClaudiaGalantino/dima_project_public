import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dima_project/util/screen_size_provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:provider/provider.dart';
import 'package:dima_project/models/ticket_model.dart';
import 'package:dima_project/models/user_model.dart';
import 'package:dima_project/operator/user_provider.dart';
import 'package:dima_project/operator/task_manager/task_manager_widget.dart';
import 'package:dima_project/operator/task_manager/task_provider.dart';
import 'package:dima_project/operator/task_manager/task_card_widget.dart';

// Generate mocks
@GenerateNiceMocks([
  MockSpec<TaskProvider>(),
  MockSpec<UserProvider>(),
  MockSpec<ScreenSizeProvider>(),
  MockSpec<FirebaseAuth>(),
  MockSpec<FirebaseFirestore>(),
])
import 'task_manager_widget_test.mocks.dart';

void main() {
  late MockTaskProvider mockTaskProvider;
  late MockUserProvider mockUserProvider;
  late MockScreenSizeProvider mockScreenSizeProvider;
  late MockFirebaseAuth mockAuth;
  late MockFirebaseFirestore mockFirestore;
  // Sample data
  var ticket1 = Ticket(
    id: 'testId1',
    authId: 'auth123',
    createdAt: Timestamp.fromDate(DateTime(2025, 3, 21, 0, 0, 0)),
    description: 'Test description 1',
    newMessageNotification: true,
    operNote: 'Test oper note',
    operNoteDate: Timestamp.fromDate(DateTime(2025, 3, 21, 0, 0, 0)),
    status: 'Pending',
    title: 'Test title 1',
  );

  var ticket2 = Ticket(
    id: 'testId2',
    authId: 'auth456',
    createdAt: Timestamp.fromDate(DateTime(2025, 3, 21, 0, 0, 0)),
    description: 'Test description 2',
    newMessageNotification: true,
    operNote: 'Test oper note',
    operNoteDate: Timestamp.fromDate(DateTime(2025, 3, 21, 0, 0, 0)),
    status: 'In Progress',
    title: 'Test title 2',
  );

  var ticket3 = Ticket(
    id: 'testId3',
    authId: 'auth123',
    createdAt: Timestamp.fromDate(DateTime(2025, 3, 21, 0, 0, 0)),
    description: 'Test description 3',
    newMessageNotification: true,
    operNote: 'Test oper note',
    operNoteDate: Timestamp.fromDate(DateTime(2025, 3, 21, 0, 0, 0)),
    status: 'Closed',
    title: 'Test title 3',
  );

  final testTickets = [ticket1, ticket2, ticket3];

  var user1 = UserModel(
    balance: 50,
    email: 'john.doe@example.com',
    id: 'user123',
    authId: 'auth123',
    plan: 'Base',
    planId: 'plan123',
    number: '1234567890',
    name: 'John',
    surname: 'Doe',
    isUser: true,
    notificationsEnabled: true,
  );

  var user2 = UserModel(
    balance: 50,
    email: 'jane.smith@example.com',
    id: 'user456',
    authId: 'auth456',
    plan: 'Base',
    planId: 'plan456',
    number: '0987654321',
    name: 'Jane',
    surname: 'Smith',
    isUser: true,
    notificationsEnabled: true,
  );

  setUp(() async {
    mockTaskProvider = MockTaskProvider();
    mockUserProvider = MockUserProvider();
    mockScreenSizeProvider = MockScreenSizeProvider();
    mockAuth = MockFirebaseAuth();
    mockFirestore = MockFirebaseFirestore();

    // Setup mocks
    when(mockTaskProvider.tickets).thenReturn(testTickets);
    when(mockTaskProvider.fetchTicket()).thenAnswer((_) async {});

    // Setup user retrieval mock
    when(mockUserProvider.retrieveUserData(any)).thenAnswer((invocation) async {
      final authId = invocation.positionalArguments[0] as String;
      return authId == 'auth123' ? user1 : user2;
    });
  });

  Widget createTestWidget({String? name, String? surname}) {
    return MaterialApp(
      home: MultiProvider(
        providers: [
          ChangeNotifierProvider<TaskProvider>.value(value: mockTaskProvider),
          ChangeNotifierProvider<UserProvider>.value(value: mockUserProvider),
          ChangeNotifierProvider<ScreenSizeProvider>.value(
              value: mockScreenSizeProvider),
        ],
        child: TaskManagerWidget(
          name: name,
          surname: surname,
          auth: mockAuth,
          firestore: mockFirestore,
        ),
      ),
    );
  }

  group('TaskManagerWidget ', () {
    testWidgets('should display loading indicator initially',
        (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());

      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      await tester.pumpAndSettle();

      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets(
        'should initialize with search query when name and surname are provided (desktop)',
        (WidgetTester tester) async {
      // Mock the return value for Jane Smith specifically
      when(mockUserProvider.retrieveUserData('auth456'))
          .thenAnswer((_) async => user2);
      final screenSizeProvider = ScreenSizeProvider();
      screenSizeProvider.setWidthForTest(1300);

      await tester.pumpWidget(createTestWidget(name: 'Jane', surname: 'Smith'));
      await tester.pumpAndSettle();

      // Verify search field has the correct initial value
      expect(find.widgetWithText(TextField, 'Jane Smith'), findsOneWidget);

      // Verify only Jane Smith's ticket is shown (1 ticket)
      expect(find.byType(TaskCardWidget), findsNWidgets(1));
    });

    testWidgets('should refresh tickets when pull-to-refresh is triggered',
        (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Reset the mock to clear previous calls
      reset(mockTaskProvider);
      when(mockTaskProvider.tickets).thenReturn(testTickets);
      when(mockTaskProvider.fetchTicket()).thenAnswer((_) async {});

      // Need to restore the user provider mock as well after reset
      when(mockUserProvider.retrieveUserData(any))
          .thenAnswer((invocation) async {
        final authId = invocation.positionalArguments[0] as String;
        return authId == 'auth123' ? user1 : user2;
      });

      // Trigger refresh
      await tester.drag(find.byType(ListView), const Offset(0, 300));
      await tester.pumpAndSettle();

      // Verify fetchTicket was called again
      verify(mockTaskProvider.fetchTicket()).called(1);
    });

    testWidgets(
        'should show "No tickets found" when no tickets match the filter',
        (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Find the search field and enter a query that won't match any tickets
      await tester.enterText(find.byType(TextField), 'No Match User');
      await tester.pumpAndSettle();

      // Verify "No tickets found" message is shown
      expect(find.text('No tickets found'), findsOneWidget);
      expect(find.byType(TaskCardWidget), findsNothing);
    });
  });
}
