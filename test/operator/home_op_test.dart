import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dima_project/fault_map/fault_map_widget.dart';
import 'package:dima_project/models/ticket_model.dart';
import 'package:dima_project/models/user_model.dart';
import 'package:dima_project/operator/map_manager/map_provider.dart';
import 'package:dima_project/operator/ope_home/home_op_widget.dart';
import 'package:dima_project/operator/ope_home/to_do_widget.dart';
import 'package:dima_project/operator/task_manager/task_card_widget.dart';
import 'package:dima_project/operator/task_manager/task_provider.dart';
import 'package:dima_project/operator/user_provider.dart';
import 'package:dima_project/util/screen_size_provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:provider/provider.dart';

@GenerateNiceMocks([
  MockSpec<UserProvider>(),
  MockSpec<MapProvider>(),
  MockSpec<ScreenSizeProvider>(),
  MockSpec<User>(),
  MockSpec<TaskProvider>(),
  MockSpec<FirebaseAuth>(),
  MockSpec<FirebaseFirestore>(),
])
import 'home_op_test.mocks.dart';

void main() {
  late MockUserProvider mockUserProvider;
  late MockMapProvider mockMapProvider;
  late MockScreenSizeProvider mockScreenSizeProvider;
  late MockTaskProvider mockTaskProvider;
  late MockUser mockUser;
  late MockFirebaseAuth mockAuth;
  late MockFirebaseFirestore mockFirestore;

  // Set up mocks and default behaviors
  setUp(() {
    mockUserProvider = MockUserProvider();
    mockMapProvider = MockMapProvider();
    mockScreenSizeProvider = MockScreenSizeProvider();
    mockTaskProvider = MockTaskProvider();
    mockUser = MockUser();
    mockAuth = MockFirebaseAuth();
    mockFirestore = MockFirebaseFirestore();

    when(mockUserProvider.getFirebaseUser()).thenReturn(mockUser);
    when(mockUser.uid).thenReturn('test-uid');
    when(mockUserProvider.isLoading).thenReturn(false);
    when(mockMapProvider.coordinates).thenReturn([]);
    when(mockScreenSizeProvider.width).thenReturn(1300);
    when(mockScreenSizeProvider.height).thenReturn(500);
    // when(mockUserProvider.retrieveUserData(any)).thenAnswer((_) async {
    //   return TestData.mockOperator;
    // });
  });

  Widget buildTestWidget({
    bool isLoading = false,
    bool isUser = false,
    double screenWidth = 1500,
  }) {
    // Update mocks based on test parameters
    when(mockUserProvider.isLoading).thenReturn(isLoading);
    when(mockUserProvider.operator).thenReturn(TestData.mockOperator);
    when(mockScreenSizeProvider.width).thenReturn(screenWidth);

    return MaterialApp(
      home: MultiProvider(
        providers: [
          ChangeNotifierProvider<UserProvider>.value(value: mockUserProvider),
          ChangeNotifierProvider<MapProvider>.value(value: mockMapProvider),
          ChangeNotifierProvider<ScreenSizeProvider>.value(
              value: mockScreenSizeProvider),
          ChangeNotifierProvider<TaskProvider>.value(value: mockTaskProvider),
        ],
        child: HomeOpWidget(auth: mockAuth, firestore: mockFirestore),
      ),
    );
  }

  testWidgets('Shows loading indicator when isLoading is true',
      (WidgetTester tester) async {
    await tester.pumpWidget(buildTestWidget(isLoading: true));

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Welcome, Test Operator'), findsNothing);
  });

  testWidgets('Shows desktop layout when screen width > 1200',
      (WidgetTester tester) async {
    await tester.pumpWidget(buildTestWidget(screenWidth: 1300));

    await tester.pumpAndSettle();

    // Verify AppBar content
    expect(find.text('Welcome, Test Operator'), findsOneWidget);

    expect(find.text('To do List'), findsOneWidget);
    expect(find.text('Fault Map'), findsOneWidget);
    expect(find.byType(ToDoWidget), findsOneWidget);
    expect(find.byType(FaultMap), findsOneWidget);

    expect(find.byType(Row), findsWidgets);

    await tester.pumpAndSettle(const Duration(seconds: 5));
  });

  testWidgets('Shows mobile layout when screen width <= 1200',
      (WidgetTester tester) async {
    await tester.pumpWidget(buildTestWidget(screenWidth: 800));

    // Verify AppBar content
    expect(find.text('Welcome, Test Operator'), findsOneWidget);

    // Verify mobile layout elements
    expect(find.text('To do List'), findsOneWidget);
    expect(find.text('Fault Map'), findsNothing);
    expect(find.byType(ToDoWidget), findsOneWidget);
    expect(find.byType(FaultMap), findsNothing);

    // Check the layout is vertical (Column)
    expect(find.byType(Column), findsWidgets);
  });

  testWidgets('Calls fetchOperator and fetchCoordinates on initialization',
      (WidgetTester tester) async {
    await tester.pumpWidget(buildTestWidget());

    await tester.pumpAndSettle();

    verify(mockUserProvider.fetchOperator('test-uid')).called(1);
    verify(mockMapProvider.fetchCoordinates()).called(1);
  });

  /////////////////////////////
  testWidgets(
      'Displays ListView with TaskCardWidgets when there are pending tickets',
      (WidgetTester tester) async {
    // Mock data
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

    // Set up TaskProvider to return the ticket
    when(mockTaskProvider.tickets).thenReturn([mockTicket]);

    // Also mock UserProvider's userMap entry
    when(mockUserProvider.retrieveUserData('user123')).thenAnswer(
      (_) async => TestData.mockOperator,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: MultiProvider(
          providers: [
            ChangeNotifierProvider<UserProvider>.value(value: mockUserProvider),
            ChangeNotifierProvider<MapProvider>.value(value: mockMapProvider),
            ChangeNotifierProvider<ScreenSizeProvider>.value(
                value: mockScreenSizeProvider),
            ChangeNotifierProvider<TaskProvider>.value(value: mockTaskProvider),
          ],
          child: ToDoWidget(
              screenSize: mockScreenSizeProvider,
              auth: mockAuth,
              firestore: mockFirestore),
        ),
      ),
    );

    // Let all async code execute
    await tester.pumpAndSettle();

    // Check that ListView is shown
    expect(find.byType(ListView), findsOneWidget);

    // Check that TaskCardWidget is rendered
    expect(find.byType(TaskCardWidget), findsOneWidget);
  });

  /////////////////////////////
}

// Helper class to provide test data
class TestData {
  static final mockOperator = UserModel(
    id: 'test-uid',
    name: 'Test Operator',
    surname: 'Tester',
    email: 'test@example.com',
    isUser: false,
    notificationsEnabled: false,
    plan: '',
    planId: '',
    number: '',
    balance: 0,
    authId: '',
  );
}

// Simple implementation of OperatorUser for testing
class OperatorUser {
  final String id;
  final String name;
  final String surname;
  final String email;

  OperatorUser({
    required this.id,
    required this.name,
    required this.surname,
    required this.email,
  });
}
