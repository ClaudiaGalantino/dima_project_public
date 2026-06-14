import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dima_project/generic/main_screen_widget.dart';
import 'package:dima_project/home/home_provider.dart';
import 'package:dima_project/operator/map_manager/map_provider.dart';
import 'package:dima_project/operator/user_provider.dart';
import 'package:dima_project/util/screen_size_provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:mockito/annotations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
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
])
import 'main_screen_test.mocks.dart';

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

    when(mockScreenSizeProvider.screenType).thenReturn(ScreenType.desktop);
    when(mockScreenSizeProvider.width).thenReturn(1200.0);
  });

  testWidgets('Logout dialog appears when logout button is tapped in SidebarX',
      (WidgetTester tester) async {
    // Build the MainScreenWidget
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<ScreenSizeProvider>.value(
              value: mockScreenSizeProvider),
          ChangeNotifierProvider<UserProvider>.value(value: mockUserProvider),
          ChangeNotifierProvider<HomeProvider>.value(
              value: mockHomeProvider as HomeProvider),
          ChangeNotifierProvider<MapProvider>.value(value: mockMapProvider),
        ],
        child: MaterialApp(
          home: MainScreenWidget(
            auth: mockAuth,
            firestore: mockFirestore,
            inverseColor: false,
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Since we're in desktop mode, the SidebarX should be visible
    expect(find.byType(SidebarX), findsOneWidget);

    // Find the logout item in SidebarX - replace the existing finder
    final logoutIcon = find.byIcon(Icons.logout);
    expect(logoutIcon, findsOneWidget);

    // Then tap directly on the icon
    await tester.tap(logoutIcon);
    await tester.pumpAndSettle();

    // Verify dialog shows up
    expect(find.text('Logout Confirmation'), findsOneWidget);
    expect(find.text('Are you sure you want to logout?'), findsOneWidget);
    expect(find.text('Cancel'), findsOneWidget);
    expect(find.text('Exit'), findsOneWidget);
  });

  testWidgets('Test logout flow in SidebarX - clicking Exit confirms logout',
      (WidgetTester tester) async {
    // Mock auth signOut
    when(mockAuth.signOut()).thenAnswer((_) async => {});
    when(mockAuth.currentUser).thenReturn(mockUser);

    // Build the MainScreenWidget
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
          home: MainScreenWidget(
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
    // Build the MainScreenWidget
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
          home: MainScreenWidget(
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

    // We should still be on the MainScreenWidget
    expect(find.byType(MainScreenWidget), findsOneWidget);
  });

  testWidgets('Test responsive layout - mobile view shows BottomNavigationBar',
      (WidgetTester tester) async {
    when(mockScreenSizeProvider.screenType).thenReturn(ScreenType.mobile);
    when(mockScreenSizeProvider.width).thenReturn(400.0);

    // Build the MainScreenWidget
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
          home: MainScreenWidget(
            auth: mockAuth,
            firestore: mockFirestore,
            inverseColor: false,
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // SidebarX should not be visible in mobile mode
    expect(find.byType(SidebarX), findsNothing);

    // BottomNavigationBar should be visible instead
    expect(find.byType(BottomNavigationBar), findsOneWidget);

    // Find the logout button in the BottomNavigationBar
    final logoutIcon = find.byIcon(Icons.logout);
    expect(logoutIcon, findsOneWidget);

    // Tap on the logout icon
    await tester.tap(logoutIcon);
    await tester.pumpAndSettle();

    // Verify logout dialog appears
    expect(find.text('Logout Confirmation'), findsOneWidget);
  });
}
