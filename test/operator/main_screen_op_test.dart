import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dima_project/home/home_provider.dart';
import 'package:dima_project/invoices_area/invoice_list/invoice_provider.dart';
import 'package:dima_project/operator/main_screen_op_widget.dart';
import 'package:dima_project/operator/map_manager/map_provider.dart';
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
import 'package:sidebarx/sidebarx.dart';

@GenerateNiceMocks([
  MockSpec<FirebaseAuth>(),
  MockSpec<FirebaseFirestore>(),
  MockSpec<ScreenSizeProvider>(),
  MockSpec<UserProvider>(),
  MockSpec<HomeProvider>(),
  MockSpec<MapProvider>(),
  MockSpec<User>(),
  MockSpec<InvoiceListProvider>(),
  MockSpec<TaskProvider>(),
  MockSpec<TicketProvider>(),
])
import 'main_screen_op_test.mocks.dart';

void main() {
  late MockFirebaseAuth mockAuth;
  late MockFirebaseFirestore mockFirestore;
  late MockUserProvider mockUserProvider;
  late MockHomeProvider mockHomeProvider;
  late MockMapProvider mockMapProvider;
  late MockUser mockUser;
  late MockScreenSizeProvider mockScreenSizeProvider;

  setUp(() {
    mockAuth = MockFirebaseAuth();
    mockFirestore = MockFirebaseFirestore();
    mockUserProvider = MockUserProvider();
    mockHomeProvider = MockHomeProvider();
    mockMapProvider = MockMapProvider();
    mockUser = MockUser();
    mockScreenSizeProvider = MockScreenSizeProvider();

    when(mockUserProvider.getFirebaseUser()).thenReturn(mockUser);
    when(mockHomeProvider.fetchUserData(any)).thenAnswer((_) => Future.value());
    when(mockMapProvider.fetchCoordinates()).thenAnswer((_) => Future.value());
  });

  testWidgets('Test Scaffold structure in desktop mode',
      (WidgetTester tester) async {
    // Set up desktop mode
    when(mockScreenSizeProvider.screenType).thenReturn(ScreenType.desktop);
    when(mockScreenSizeProvider.width).thenReturn(1200.0);

    // Build the MainScreenOpWidget
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<ScreenSizeProvider>.value(
              value: mockScreenSizeProvider),
          ChangeNotifierProvider<UserProvider>.value(value: mockUserProvider),
          ChangeNotifierProvider<HomeProvider>.value(value: mockHomeProvider),
          ChangeNotifierProvider<MapProvider>.value(value: mockMapProvider),
        ],
        child: MaterialApp(
          theme: ThemeData(
            colorScheme: ColorScheme.light(
              primary: Colors.blue,
              secondary: Colors.white,
            ),
          ),
          home: MainScreenOpWidget(
            auth: mockAuth,
            firestore: mockFirestore,
            inverseColor: false,
          ),
        ),
      ),
    );

    // Wait for widget to build completely
    await tester.pumpAndSettle();

    // Verify Scaffold is present
    expect(find.byType(Scaffold), findsOneWidget);

    // Verify Row is present within Scaffold
    expect(
        find.descendant(
          of: find.byType(Scaffold),
          matching: find.byType(Row),
        ),
        findsWidgets);

    // Verify SidebarX is present in desktop mode
    expect(find.byType(SidebarX), findsOneWidget);
  });

  testWidgets(
      'Test custom logout functionality using the existing tests approach',
      (WidgetTester tester) async {
    // Mock a logged-in user
    when(mockAuth.currentUser).thenReturn(mockUser);
    when(mockAuth.signOut()).thenAnswer((_) async => {});

    // Build the MainScreenOpWidget
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<ScreenSizeProvider>.value(
              value: mockScreenSizeProvider),
          ChangeNotifierProvider<UserProvider>.value(value: mockUserProvider),
          ChangeNotifierProvider<HomeProvider>.value(value: mockHomeProvider),
          ChangeNotifierProvider<MapProvider>.value(value: mockMapProvider),
        ],
        child: MaterialApp(
          home: MainScreenOpWidget(
            auth: mockAuth,
            firestore: mockFirestore,
            inverseColor: false,
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    final logoutIcon = find.byIcon(Icons.logout);

    expect(logoutIcon, findsAtLeastNWidgets(1));

    expect(find.byType(Scaffold), findsOneWidget);
  });

  testWidgets('Test Scaffold structure in mobile mode',
      (WidgetTester tester) async {
    when(mockScreenSizeProvider.screenType).thenReturn(ScreenType.mobile);
    when(mockScreenSizeProvider.width).thenReturn(400.0);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<ScreenSizeProvider>.value(
              value: mockScreenSizeProvider),
          ChangeNotifierProvider<UserProvider>.value(value: mockUserProvider),
          ChangeNotifierProvider<HomeProvider>.value(value: mockHomeProvider),
          ChangeNotifierProvider<MapProvider>.value(value: mockMapProvider),
        ],
        child: MaterialApp(
          theme: ThemeData(
            colorScheme: ColorScheme.light(
              primary: Colors.blue,
              secondary: Colors.white,
            ),
          ),
          home: MainScreenOpWidget(
            auth: mockAuth,
            firestore: mockFirestore,
            inverseColor: false,
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.byType(Scaffold), findsOneWidget);

    expect(find.byType(SidebarX), findsNothing);

    expect(find.byType(BottomNavigationBar), findsOneWidget);
    expect(find.byIcon(Icons.home), findsOneWidget);
    expect(find.byIcon(Icons.people_alt_outlined), findsOneWidget);
    expect(find.byIcon(Icons.map_sharp), findsOneWidget);
    expect(find.byIcon(Icons.edit_document), findsOneWidget);
    expect(find.byIcon(Icons.logout), findsOneWidget);
  });

  testWidgets('Test SidebarX theme and appearance',
      (WidgetTester tester) async {
    when(mockScreenSizeProvider.screenType).thenReturn(ScreenType.desktop);
    when(mockScreenSizeProvider.width).thenReturn(1200.0);

    final primary = Colors.blue;
    final secondary = Colors.white;

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<ScreenSizeProvider>.value(
              value: mockScreenSizeProvider),
          ChangeNotifierProvider<UserProvider>.value(value: mockUserProvider),
          ChangeNotifierProvider<HomeProvider>.value(value: mockHomeProvider),
          ChangeNotifierProvider<MapProvider>.value(value: mockMapProvider),
        ],
        child: MaterialApp(
          theme: ThemeData(
            colorScheme: ColorScheme.light(
              primary: primary,
              secondary: secondary,
            ),
          ),
          home: MainScreenOpWidget(
            auth: mockAuth,
            firestore: mockFirestore,
            inverseColor: false,
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.byType(SidebarX), findsOneWidget);

    final sidebarX = tester.widget<SidebarX>(find.byType(SidebarX));

    expect(sidebarX.theme, isNotNull);
    expect(sidebarX.theme.iconTheme?.color, equals(secondary));
    expect(sidebarX.theme.iconTheme?.size, equals(40));
    expect(sidebarX.extendedTheme, isNotNull);
    expect(sidebarX.extendedTheme?.width, equals(300));

    final headerFinder = find.ancestor(
      of: find.byType(Image),
      matching: find.byType(SizedBox),
    );
    expect(headerFinder, findsOneWidget);

    final headerContainer = tester.widget<SizedBox>(headerFinder);
    expect(headerContainer.height, equals(250));
  });

  testWidgets('Test logout flow in SidebarX - clicking Exit confirms logout',
      (WidgetTester tester) async {
    // Mock auth signOut
    when(mockAuth.signOut()).thenAnswer((_) async => {});
    when(mockAuth.currentUser).thenReturn(mockUser);

    // Build the MainScreenOpWidget
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<ScreenSizeProvider>.value(
              value: mockScreenSizeProvider),
          ChangeNotifierProvider<UserProvider>.value(value: mockUserProvider),
          ChangeNotifierProvider<HomeProvider>.value(value: mockHomeProvider),
          ChangeNotifierProvider<MapProvider>.value(value: mockMapProvider),
        ],
        child: MaterialApp(
          home: MainScreenOpWidget(
            auth: mockAuth,
            firestore: mockFirestore,
            inverseColor: false,
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Find and tap the logout item
    final logoutIcon = find.byIcon(Icons.logout);
    expect(logoutIcon, findsOneWidget);
    await tester.tap(logoutIcon);
    await tester.pumpAndSettle();

    // Find and tap the Exit button in the dialog
    final exitButton = find.text('Exit');
    await tester.tap(exitButton);
    await tester.pumpAndSettle();

    // Verify signOut was called
    verify(mockAuth.signOut()).called(1);
  });

  testWidgets('Test logout flow in SidebarX - clicking Cancel dismisses dialog',
      (WidgetTester tester) async {
    // Build the MainScreenOpWidget
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<ScreenSizeProvider>.value(
              value: mockScreenSizeProvider),
          ChangeNotifierProvider<UserProvider>.value(value: mockUserProvider),
          ChangeNotifierProvider<HomeProvider>.value(value: mockHomeProvider),
          ChangeNotifierProvider<MapProvider>.value(value: mockMapProvider),
        ],
        child: MaterialApp(
          home: MainScreenOpWidget(
            auth: mockAuth,
            firestore: mockFirestore,
            inverseColor: false,
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Find and tap the logout item
    final logoutIcon = find.byIcon(Icons.logout);
    expect(logoutIcon, findsOneWidget);
    await tester.tap(logoutIcon);
    await tester.pumpAndSettle();

    // Find and tap the Cancel button in the dialog
    final cancelButton = find.text('Cancel');
    await tester.tap(cancelButton);
    await tester.pumpAndSettle();

    // Verify dialog is dismissed
    expect(find.text('Logout Confirmation'), findsNothing);

    // Verify signOut was NOT called
    verifyNever(mockAuth.signOut());

    // We should still be on the MainScreenOpWidget
    expect(find.byType(MainScreenOpWidget), findsOneWidget);
  });
}
