import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dima_project/generic/main_screen_widget.dart';
import 'package:dima_project/home/home_provider.dart';
import 'package:dima_project/login/auth_gate.dart';
import 'package:dima_project/login/login.dart';
import 'package:dima_project/operator/main_screen_op_widget.dart';
import 'package:dima_project/operator/map_manager/map_provider.dart';
import 'package:dima_project/operator/task_manager/task_provider.dart';
import 'package:dima_project/operator/user_provider.dart';
import 'package:dima_project/util/screen_size_provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:http/http.dart' show Client;

import 'package:firebase_core_platform_interface/firebase_core_platform_interface.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

// Generate mocks
@GenerateNiceMocks([
  MockSpec<FirebaseAuth>(),
  MockSpec<FirebaseFirestore>(),
  MockSpec<FirebaseApp>(),
  MockSpec<Client>(as: #MockHttpClient),
  MockSpec<CollectionReference>(),
  MockSpec<DocumentReference>(),
  MockSpec<DocumentSnapshot<Map<String, dynamic>>>(),
  MockSpec<QueryDocumentSnapshot<Map<String, dynamic>>>(),
  MockSpec<StreamSubscription<User?>>(),
  MockSpec<Stream<User?>>(),
  MockSpec<User>(),
  MockSpec<QuerySnapshot>(),
  MockSpec<Query<Map<String, dynamic>>>(),
  MockSpec<HomeProvider>(),
  MockSpec<TaskProvider>(),
  MockSpec<UserProvider>(),
  MockSpec<MapProvider>(),
  MockSpec<ScreenSizeProvider>(),
])
import 'auth_gate_test.mocks.dart';

// Mocks the platform interface for Firebase so tests don't crash
void setupFirebaseMocks() {
  FirebasePlatform.instance = FakeFirebasePlatform();
}

class FakeFirebasePlatform extends FirebasePlatform {
  @override
  Future<FirebaseAppPlatform> initializeApp({
    String? name,
    FirebaseOptions? options,
  }) async {
    return FakeFirebaseApp(
        name ?? 'default',
        options ??
            FirebaseOptions(
                apiKey: '', appId: '', messagingSenderId: '', projectId: ''));
  }

  @override
  FirebaseAppPlatform app([String name = defaultFirebaseAppName]) {
    return FakeFirebaseApp(
        name,
        FirebaseOptions(
            apiKey: '', appId: '', messagingSenderId: '', projectId: ''));
  }
}

class FakeFirebaseApp extends FirebaseAppPlatform {
  FakeFirebaseApp(String name, FirebaseOptions options) : super(name, options);
}

void main() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  setupFirebaseMocks();
  await Firebase.initializeApp();

  late MockFirebaseAuth mockAuth;
  late MockFirebaseFirestore mockFirestore;
  late MockUser mockUser;
  late MockCollectionReference<Map<String, dynamic>> mockCollectionReference;
  late MockDocumentReference<Map<String, dynamic>> mockDocRef;
  late MockDocumentSnapshot mockDocSnapshot;

  setUp(() {
    mockAuth = MockFirebaseAuth();
    mockFirestore = MockFirebaseFirestore();
    mockUser = MockUser();
    mockCollectionReference = MockCollectionReference<Map<String, dynamic>>();
    mockDocRef = MockDocumentReference<Map<String, dynamic>>();
    mockDocSnapshot = MockDocumentSnapshot();

    // Mock Firestore collection and document behavior
    when(mockFirestore.collection('users')).thenReturn(mockCollectionReference);
    when(mockCollectionReference.doc(any)).thenReturn(mockDocRef);
  });

  Widget createTestWidget({required List<SingleChildWidget> providers}) {
    return MultiProvider(
      providers: providers,
      child: MaterialApp(
        home: AuthGate(
          auth: mockAuth,
          firestore: mockFirestore,
        ),
      ),
    );
  }

  List<SingleChildWidget> createMockProviders() {
    final mockScreenSizeProvider = MockScreenSizeProvider();
    final mockHomeProvider = MockHomeProvider();
    final mockTaskProvider = MockTaskProvider();
    final mockUserProvider = MockUserProvider();
    final mockMapProvider = MockMapProvider();

    // Configure screen size provider
    when(mockScreenSizeProvider.screenType).thenReturn(ScreenType.desktop);
    when(mockScreenSizeProvider.width).thenReturn(1200.0);
    when(mockScreenSizeProvider.height).thenReturn(800.0);

    return [
      ChangeNotifierProvider<ScreenSizeProvider>.value(
          value: mockScreenSizeProvider),
      ChangeNotifierProvider<HomeProvider>.value(value: mockHomeProvider),
      ChangeNotifierProvider<TaskProvider>.value(value: mockTaskProvider),
      ChangeNotifierProvider<UserProvider>.value(value: mockUserProvider),
      ChangeNotifierProvider<MapProvider>.value(value: mockMapProvider),
    ];
  }

  testWidgets(
      'AuthGate shows CircularProgressIndicator while waiting for auth state',
      (WidgetTester tester) async {
    final controller = StreamController<User?>();
    when(mockAuth.authStateChanges()).thenAnswer((_) => controller.stream);

    await tester.pumpWidget(createTestWidget(providers: createMockProviders()));

    // Should show loading indicator initially
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.byType(Scaffold), findsOneWidget);

    await controller.close();
  });

  testWidgets('AuthGate shows Login when user is not signed in',
      (WidgetTester tester) async {
    final controller = StreamController<User?>();
    when(mockAuth.authStateChanges()).thenAnswer((_) => controller.stream);

    await tester.pumpWidget(createTestWidget(providers: createMockProviders()));

    // Simulate no user signed in
    controller.add(null);
    await tester.pump();

    // Should show Login widget
    expect(find.byType(Login), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);

    await controller.close();
  });

  testWidgets('AuthGate shows loading while fetching user data',
      (WidgetTester tester) async {
    final controller = StreamController<User?>();
    final userDataCompleter =
        Completer<DocumentSnapshot<Map<String, dynamic>>>();

    when(mockAuth.authStateChanges()).thenAnswer((_) => controller.stream);
    when(mockUser.uid).thenReturn('user_uid');
    when(mockDocRef.get()).thenAnswer((_) => userDataCompleter.future);

    await tester.pumpWidget(createTestWidget(providers: createMockProviders()));

    // Add user to trigger user data fetch
    controller.add(mockUser);
    await tester.pump();

    // Should show loading indicator while fetching user data
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    // Complete the user data fetch
    userDataCompleter.complete(mockDocSnapshot);
    await controller.close();
  });

  testWidgets('AuthGate shows MainScreenWidget for regular user',
      (WidgetTester tester) async {
    final controller = StreamController<User?>();

    when(mockAuth.authStateChanges()).thenAnswer((_) => controller.stream);
    when(mockUser.uid).thenReturn('user_uid');
    when(mockDocRef.get()).thenAnswer((_) async => mockDocSnapshot);

    // Mock user document data - isUser: true for regular user
    when(mockDocSnapshot.data()).thenReturn({'isUser': true});
    when(mockDocSnapshot.exists).thenReturn(true);

    await tester.pumpWidget(createTestWidget(providers: createMockProviders()));

    // Add user to trigger navigation
    controller.add(mockUser);
    await tester.pump(); // Process the stream event
    await tester.pump(); // Process the FutureBuilder

    // Should show MainScreenWidget for regular user
    expect(find.byType(MainScreenWidget), findsOneWidget);
    expect(find.byType(MainScreenOpWidget), findsNothing);
    expect(find.byType(Login), findsNothing);

    await controller.close();
  });

  testWidgets('AuthGate shows MainScreenOpWidget for operator user',
      (WidgetTester tester) async {
    final controller = StreamController<User?>();

    when(mockAuth.authStateChanges()).thenAnswer((_) => controller.stream);
    when(mockUser.uid).thenReturn('operator_uid');
    when(mockDocRef.get()).thenAnswer((_) async => mockDocSnapshot);

    // Mock user document data - isUser: false for operator
    when(mockDocSnapshot.data()).thenReturn({'isUser': false});
    when(mockDocSnapshot.exists).thenReturn(true);

    await tester.pumpWidget(createTestWidget(providers: createMockProviders()));

    // Add user to trigger navigation
    controller.add(mockUser);
    await tester.pump(); // Process the stream event
    await tester.pump(); // Process the FutureBuilder

    // Should show MainScreenOpWidget for operator
    expect(find.byType(MainScreenOpWidget), findsOneWidget);
    expect(find.byType(MainScreenWidget), findsNothing);
    expect(find.byType(Login), findsNothing);

    await controller.close();
  });

  testWidgets('AuthGate shows error message when user data fetch fails',
      (WidgetTester tester) async {
    final controller = StreamController<User?>();
    addTearDown(() => controller.close());

    when(mockAuth.authStateChanges()).thenAnswer((_) => controller.stream);
    when(mockUser.uid).thenReturn('user_uid');

    // CHANGE THIS LINE: Return a failing Future instead of throwing synchronously
    when(mockDocRef.get()).thenAnswer((_) =>
        Future<DocumentSnapshot<Map<String, dynamic>>>.error(
            Exception('Firestore error')));

    await tester.pumpWidget(createTestWidget(providers: createMockProviders()));

    // Add user to trigger navigation
    controller.add(mockUser);

    // Use pumpAndSettle to wait for all async operations
    await tester.pumpAndSettle();

    // Should show error message
    expect(find.text('Error fetching user data'), findsOneWidget);
    expect(find.byType(MainScreenWidget), findsNothing);
    expect(find.byType(MainScreenOpWidget), findsNothing);
    expect(find.byType(Login), findsNothing);
  });

  testWidgets('AuthGate shows error message when user document has no data',
      (WidgetTester tester) async {
    final controller = StreamController<User?>();

    when(mockAuth.authStateChanges()).thenAnswer((_) => controller.stream);
    when(mockUser.uid).thenReturn('user_uid');
    when(mockDocRef.get()).thenAnswer((_) async => mockDocSnapshot);
    when(mockDocSnapshot.data()).thenReturn(null); // No data

    await tester.pumpWidget(createTestWidget(providers: createMockProviders()));

    // Add user to trigger navigation
    controller.add(mockUser);
    await tester.pump(); // Process the stream event
    await tester.pump(); // Process the FutureBuilder

    // Should show error message
    expect(find.text('Error fetching user data'), findsOneWidget);
    expect(find.byType(MainScreenWidget), findsNothing);
    expect(find.byType(MainScreenOpWidget), findsNothing);
    expect(find.byType(Login), findsNothing);

    await controller.close();
  });

  testWidgets(
      'AuthGate defaults to MainScreenWidget when isUser field is missing',
      (WidgetTester tester) async {
    final controller = StreamController<User?>();

    when(mockAuth.authStateChanges()).thenAnswer((_) => controller.stream);
    when(mockUser.uid).thenReturn('user_uid');
    when(mockDocRef.get()).thenAnswer((_) async => mockDocSnapshot);

    // Mock user document data without isUser field (should default to true)
    when(mockDocSnapshot.data())
        .thenReturn({'name': 'Test User'}); // No isUser field
    when(mockDocSnapshot.exists).thenReturn(true);

    await tester.pumpWidget(createTestWidget(providers: createMockProviders()));

    // Add user to trigger navigation
    controller.add(mockUser);
    await tester.pump(); // Process the stream event
    await tester.pump(); // Process the FutureBuilder

    // Should show MainScreenWidget (default behavior when isUser is missing)
    expect(find.byType(MainScreenWidget), findsOneWidget);
    expect(find.byType(MainScreenOpWidget), findsNothing);
    expect(find.byType(Login), findsNothing);

    await controller.close();
  });

  testWidgets('AuthGate handles multiple auth state changes correctly',
      (WidgetTester tester) async {
    final controller = StreamController<User?>();

    when(mockAuth.authStateChanges()).thenAnswer((_) => controller.stream);
    when(mockUser.uid).thenReturn('user_uid');
    when(mockDocRef.get()).thenAnswer((_) async => mockDocSnapshot);
    when(mockDocSnapshot.data()).thenReturn({'isUser': true});
    when(mockDocSnapshot.exists).thenReturn(true);

    await tester.pumpWidget(createTestWidget(providers: createMockProviders()));

    // Initially no user
    controller.add(null);
    await tester.pump();
    expect(find.byType(Login), findsOneWidget);

    // User signs in
    controller.add(mockUser);
    await tester.pump();
    await tester.pump();
    expect(find.byType(MainScreenWidget), findsOneWidget);

    // User signs out
    controller.add(null);
    await tester.pump();
    expect(find.byType(Login), findsOneWidget);

    await controller.close();
  });
}
