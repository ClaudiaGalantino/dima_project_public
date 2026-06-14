import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dima_project/operator/task_manager/task_action/task_action_widget.dart';
import 'package:dima_project/operator/task_manager/task_provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:mockito/annotations.dart';
import 'package:dima_project/operator/user_provider.dart';
import 'package:dima_project/util/screen_size_provider.dart';
import 'package:dima_project/models/ticket_model.dart';
import 'package:dima_project/models/user_model.dart';
import 'package:dima_project/operator/task_manager/task_card_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:provider/provider.dart';

@GenerateNiceMocks([
  MockSpec<UserProvider>(),
  MockSpec<ScreenSizeProvider>(),
  MockSpec<TaskProvider>(),
  MockSpec<FirebaseAuth>(),
  MockSpec<FirebaseFirestore>(),
])
import 'task_card_widget_test.mocks.dart';

void main() {
  group('TaskCardWidget', () {
    late MockUserProvider mockUserProvider;
    late MockScreenSizeProvider mockScreenSizeProvider;
    late MockTaskProvider mockTaskProvider;
    late MockFirebaseAuth mockAuth;
    late MockFirebaseFirestore mockFirestore;

    final mockTicket = Ticket(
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

    final mockUser = UserModel(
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

    setUp(() {
      mockUserProvider = MockUserProvider();
      mockScreenSizeProvider = MockScreenSizeProvider();
      mockTaskProvider = MockTaskProvider();
      mockAuth = MockFirebaseAuth();
      mockFirestore = MockFirebaseFirestore();

      when(mockTaskProvider.getTicketById('ticket123')).thenReturn(mockTicket);
    });

    testWidgets('displays task data and loads user if not provided',
        (WidgetTester tester) async {
      when(mockUserProvider.retrieveUserData(any))
          .thenAnswer((_) async => mockUser);
      when(mockScreenSizeProvider.width).thenReturn(1300); // wide screen

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<UserProvider>.value(value: mockUserProvider),
            ChangeNotifierProvider<ScreenSizeProvider>.value(
                value: mockScreenSizeProvider),
            ChangeNotifierProvider<TaskProvider>.value(value: mockTaskProvider),
          ],
          child: MaterialApp(
            home: Scaffold(
              body: TaskCardWidget(
                  task: mockTicket, auth: mockAuth, firestore: mockFirestore),
            ),
          ),
        ),
      );

      // Initial loading spinner
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      await tester.pumpAndSettle();

      // Now user name should be shown
      expect(find.text('Login Problem'), findsOneWidget);
      expect(find.text('John Doe'), findsOneWidget);
      expect(find.textContaining('Description'), findsOneWidget);
    });

    testWidgets('uses passed user directly without loading',
        (WidgetTester tester) async {
      when(mockScreenSizeProvider.width).thenReturn(1300);

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<ScreenSizeProvider>.value(
                value: mockScreenSizeProvider),
          ],
          child: MaterialApp(
            home: Scaffold(
              body: TaskCardWidget(
                task: mockTicket,
                user: mockUser,
                auth: mockAuth,
                firestore: mockFirestore,
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.text('John Doe'), findsOneWidget);
    });

    testWidgets('opens TaskActionWidget on tap (desktop)',
        (WidgetTester tester) async {
      // Setup mock return values
      when(mockUserProvider.retrieveUserData(any))
          .thenAnswer((_) async => mockUser);
      when(mockScreenSizeProvider.width).thenReturn(1300);

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<UserProvider>.value(value: mockUserProvider),
            ChangeNotifierProvider<ScreenSizeProvider>.value(
                value: mockScreenSizeProvider),
            ChangeNotifierProvider<TaskProvider>.value(value: mockTaskProvider),
          ],
          child: MaterialApp(
            home: TaskCardWidget(
              task: mockTicket,
              user: mockUser,
              auth: mockAuth,
              firestore: mockFirestore,
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Tap the task card (ListTile is the tappable area)
      await tester.tap(find.byType(ListTile));

      await tester.pumpAndSettle(); // Wait for navigation

      // Assert that TaskActionWidget is now visible
      expect(find.byType(TaskActionWidget), findsOneWidget);
    });

    testWidgets('opens TaskActionWidget on tap (mobile)',
        (WidgetTester tester) async {
      // Setup mock return values
      when(mockUserProvider.retrieveUserData(any))
          .thenAnswer((_) async => mockUser);
      when(mockScreenSizeProvider.width).thenReturn(500);

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<UserProvider>.value(value: mockUserProvider),
            ChangeNotifierProvider<ScreenSizeProvider>.value(
                value: mockScreenSizeProvider),
            ChangeNotifierProvider<TaskProvider>.value(value: mockTaskProvider),
          ],
          child: MaterialApp(
            home: TaskCardWidget(
              task: mockTicket,
              user: mockUser,
              auth: mockAuth,
              firestore: mockFirestore,
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Tap the task card (ListTile is the tappable area)
      await tester.tap(find.byType(ListTile));

      await tester.pumpAndSettle(); // Wait for navigation

      // TaskActionWidget is now visible
      expect(find.byType(TaskActionWidget), findsOneWidget);
    });
  });
}
