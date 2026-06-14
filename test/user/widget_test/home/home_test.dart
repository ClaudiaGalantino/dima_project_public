import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dima_project/home/home_widget.dart';
import 'package:dima_project/home/home_provider.dart';
import 'package:dima_project/home/my_profile_dIalog_widget.dart';
import 'package:dima_project/models/phone_plan_model.dart';
import 'package:dima_project/models/user_model.dart';
import 'package:dima_project/operator/map_manager/map_provider.dart';
import 'package:dima_project/operator/user_provider.dart';
import 'package:dima_project/recharge/recharge_widget.dart';
import 'package:dima_project/upgrade/upgrade_choices/upgrade_choices_provider.dart';
import 'package:dima_project/upgrade/upgrade_choices/upgrade_choices_widget.dart';
import 'package:dima_project/util/screen_size_provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:provider/provider.dart';

@GenerateNiceMocks([
  MockSpec<HomeProvider>(),
  MockSpec<MapProvider>(),
  MockSpec<ScreenSizeProvider>(),
  MockSpec<UpgradeChoicesProvider>(),
  MockSpec<FirebaseFirestore>(),
  MockSpec<FirebaseAuth>(),
  MockSpec<UserProvider>(),
  MockSpec<User>(),
])
import 'home_test.mocks.dart';

void main() {
  testWidgets("Test showMyProfileDialog - Complete functionality",
      (WidgetTester tester) async {
    // Mock providers
    final homeProvider = MockHomeProvider();

    // Create test user
    final user = UserModel(
      id: 'test-id',
      name: 'Test',
      surname: 'User',
      number: '1234567890',
      email: 'test@example.com',
      notificationsEnabled: true,
      plan: 'test_plan_id',
      planId: 'test_plan_id',
      balance: 10,
      isUser: true,
      gender: false,
      authId: '',
    );

    // Mock the HomeProvider behavior
    when(homeProvider.user).thenReturn(user);

    // Setup the widget test environment
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<HomeProvider>.value(value: homeProvider),
        ],
        child: MaterialApp(
          home: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => showMyProfileDialog(context),
              child: Text('Show Profile Dialog'),
            ),
          ),
        ),
      ),
    );

    // Tap button to show dialog
    await tester.tap(find.text('Show Profile Dialog'));
    await tester.pumpAndSettle();

    // Test that the dialog is shown
    expect(find.byType(AlertDialog), findsOneWidget);

    // Test user details are displayed correctly
    expect(find.text('Test User'), findsOneWidget);
    expect(find.text('test@example.com'), findsOneWidget);
    expect(find.text('1234567890'), findsOneWidget);

    // Test payment method section exists
    expect(find.text('Payment method'), findsOneWidget);
    expect(find.text('Visa: **** **** **** 1234'), findsOneWidget);

    // Test Edit Info option exists
    expect(find.text('Edit Info'), findsOneWidget);

    // Test avatar is displayed
    expect(find.byType(CircleAvatar), findsOneWidget);

    // Test that the Close button exists and works
    final closeButtonFinder = find.widgetWithText(TextButton, 'Close');
    expect(closeButtonFinder, findsOneWidget);

    // Tap the close button
    await tester.tap(closeButtonFinder);
    await tester.pumpAndSettle();

    // Verify the dialog is dismissed
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets("Test My Profile button in HomeWidget",
      (WidgetTester tester) async {
    final firestore = MockFirebaseFirestore();
    final auth = MockFirebaseAuth();
    final mockUser = MockUser();

    when(auth.currentUser).thenReturn(mockUser);
    when(mockUser.uid).thenReturn('test-user-id');

    final homeProvider = HomeProvider(firestore: firestore);
    homeProvider.setUserForTest(
      user: UserModel(
        id: 'UlDDR9AyHBR8p8A9D9DpVM4ghUt1',
        name: 'Test',
        surname: 'User',
        number: '1234567890',
        email: 'test@example.com',
        notificationsEnabled: true,
        plan: 'test_plan_id',
        planId: 'test-plan-123',
        balance: 10,
        authId: '',
        isUser: true,
      ),
      plan: PhonePlan(
        name: 'Test Plan',
        gb: 100,
        sms: 200,
        minutes: 300,
        planId: 'test-plan-123',
        price: 39,
      ),
    );

    final mapProvider = MapProvider(firestore: firestore);
    final userProvider = UserProvider(firestore: firestore, auth: auth);
    final screenSizeProvider = ScreenSizeProvider();
    final upgradeChoicesProvider = UpgradeChoicesProvider(
      firestore: firestore,
    );

    // Set width for desktop layout to ensure the profile button is visible
    screenSizeProvider.setWidthForTest(1300);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<HomeProvider>.value(value: homeProvider),
          ChangeNotifierProvider<UserProvider>.value(value: userProvider),
          ChangeNotifierProvider<MapProvider>.value(value: mapProvider),
          ChangeNotifierProvider<ScreenSizeProvider>.value(
              value: screenSizeProvider),
          ChangeNotifierProvider<UpgradeChoicesProvider>.value(
              value: upgradeChoicesProvider),
        ],
        child: const MaterialApp(
          home: HomeWidget(),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Find the My Profile button
    final myProfileButton = find.text("My Profile");
    expect(myProfileButton, findsOneWidget);

    // Tap the button
    await tester.tap(myProfileButton);
    await tester.pumpAndSettle();

    // Verify that a dialog appears
    expect(find.byType(AlertDialog), findsOneWidget);

    // Verify specific elements of the profile dialog
    expect(find.text("Test User"), findsOneWidget);
    expect(find.text("test@example.com"), findsOneWidget);
    expect(find.text("1234567890"), findsOneWidget);

    // Verify payment method section
    expect(find.text('Payment method'), findsOneWidget);

    // Test closing the dialog
    final closeButtonFinder = find.widgetWithText(TextButton, 'Close');
    expect(closeButtonFinder, findsOneWidget);

    await tester.tap(closeButtonFinder);
    await tester.pumpAndSettle();

    // Verify the dialog is dismissed
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets("Try to recharge", (WidgetTester tester) async {
    final firestore = MockFirebaseFirestore();
    final auth = MockFirebaseAuth();
    final mockUser = MockUser();

    // Configure the mock auth BEFORE creating UserProvider
    when(auth.currentUser).thenReturn(mockUser);
    when(mockUser.uid).thenReturn('test-user-id');

    final homeProvider = HomeProvider(firestore: firestore);
    homeProvider.setUserForTest(
      user: UserModel(
        id: 'UlDDR9AyHBR8p8A9D9DpVM4ghUt1',
        name: 'Test',
        surname: 'User',
        number: '1234567890',
        email: 'test@example.com',
        notificationsEnabled: true,
        plan: 'test_plan_id',
        planId: 'test_plan_id',
        balance: 10,
        authId: '',
        isUser: true,
      ),
      plan: PhonePlan(
        name: 'Test Plan',
        gb: 100,
        sms: 200,
        minutes: 300,
        planId: 'B2dSVwp2eFGAR17CUomO',
        price: 39,
      ),
    );

    final mapProvider = MapProvider(firestore: firestore);
    final userProvider = UserProvider(firestore: firestore, auth: auth);
    final screenSizeProvider = ScreenSizeProvider();
    screenSizeProvider.setWidthForTest(1300);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<HomeProvider>.value(value: homeProvider),
          ChangeNotifierProvider<UserProvider>.value(value: userProvider),
          ChangeNotifierProvider<MapProvider>.value(value: mapProvider),
          ChangeNotifierProvider<ScreenSizeProvider>.value(
              value: screenSizeProvider),
        ],
        child: const MaterialApp(
          home: HomeWidget(),
        ),
      ),
    );

    await tester.pumpAndSettle();

    final rechargeTileFinder = find.byWidgetPredicate(
      (widget) => widget is ListTile && (widget.title as Text).data == "€5",
    );

    final rechargeTileFinder1 = find.byWidgetPredicate(
      (widget) => widget is ListTile && (widget.title as Text).data == "€10",
    );

    final rechargeTileFinder2 = find.byWidgetPredicate(
      (widget) => widget is ListTile && (widget.title as Text).data == "€20",
    );

    final rechargeTileFinder3 = find.byWidgetPredicate(
      (widget) => widget is ListTile && (widget.title as Text).data == "€50",
    );

    expect(rechargeTileFinder, findsOneWidget);
    await tester.tap(rechargeTileFinder);
    await tester.tap(rechargeTileFinder1);
    await tester.tap(rechargeTileFinder2);
    await tester.tap(rechargeTileFinder3);
    await tester.pumpAndSettle();

    expect(find.byType(RechargeWidget), findsOneWidget);
  });
  testWidgets("Test Upgrade button navigation", (WidgetTester tester) async {
    final firestore = MockFirebaseFirestore();
    final auth = MockFirebaseAuth();
    final mockUser = MockUser();

    when(auth.currentUser).thenReturn(mockUser);
    when(mockUser.uid).thenReturn('test-user-id');

    final homeProvider = HomeProvider(firestore: firestore);
    homeProvider.setUserForTest(
      user: UserModel(
        id: 'UlDDR9AyHBR8p8A9D9DpVM4ghUt1',
        name: 'Test',
        surname: 'User',
        number: '1234567890',
        email: 'test@example.com',
        notificationsEnabled: true,
        plan: 'test_plan_id',
        planId: 'test-plan-123',
        balance: 10,
        authId: '',
        isUser: true,
      ),
      plan: PhonePlan(
        name: 'Test Plan',
        gb: 100,
        sms: 200,
        minutes: 300,
        planId: 'test-plan-123',
        price: 39,
      ),
    );

    final mapProvider = MapProvider(firestore: firestore);
    final userProvider = UserProvider(firestore: firestore, auth: auth);
    final screenSizeProvider = ScreenSizeProvider();
    final upgradeChoicesProvider = UpgradeChoicesProvider(
      firestore: firestore,
    );

    // Set width for desktop layout
    screenSizeProvider.setWidthForTest(1300);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<HomeProvider>.value(value: homeProvider),
          ChangeNotifierProvider<UserProvider>.value(value: userProvider),
          ChangeNotifierProvider<MapProvider>.value(value: mapProvider),
          ChangeNotifierProvider<ScreenSizeProvider>.value(
              value: screenSizeProvider),
          ChangeNotifierProvider<UpgradeChoicesProvider>.value(
              value: upgradeChoicesProvider),
        ],
        child: const MaterialApp(
          home: HomeWidget(),
        ),
      ),
    );

    await tester.pumpAndSettle();

    final upgradeButton = find.text('Upgrade');
    expect(upgradeButton, findsOneWidget);

    await tester.tap(upgradeButton);
    await tester.pumpAndSettle();

    expect(find.byType(UpgradeChoicesWidget), findsOneWidget);

    final upgradeWidget =
        tester.widget<UpgradeChoicesWidget>(find.byType(UpgradeChoicesWidget));
    expect(upgradeWidget.userPlanId, equals('test-plan-123'));
  });

  testWidgets("Test Upgrade button navigation in mobile layout",
      (WidgetTester tester) async {
    final firestore = MockFirebaseFirestore();
    final auth = MockFirebaseAuth();
    final mockUser = MockUser();

    // Configure mock auth
    when(auth.currentUser).thenReturn(mockUser);
    when(mockUser.uid).thenReturn('test-user-id');

    // Setup providers with test data
    final homeProvider = HomeProvider(firestore: firestore);
    homeProvider.setUserForTest(
      user: UserModel(
        id: 'UlDDR9AyHBR8p8A9D9DpVM4ghUt1',
        name: 'Test',
        surname: 'User',
        number: '1234567890',
        email: 'test@example.com',
        notificationsEnabled: true,
        plan: 'test_plan_id',
        planId: 'test-plan-123',
        balance: 10,
        authId: '',
        isUser: true,
      ),
      plan: PhonePlan(
        name: 'Test Plan',
        gb: 100,
        sms: 200,
        minutes: 300,
        planId: 'test-plan-123',
        price: 39,
      ),
    );

    final mapProvider = MapProvider(firestore: firestore);
    final userProvider = UserProvider(firestore: firestore, auth: auth);
    final screenSizeProvider = ScreenSizeProvider();
    final upgradeChoicesProvider = UpgradeChoicesProvider(
      firestore: firestore,
    );

    // Set width for mobile layout - this is the key difference
    screenSizeProvider.setWidthForTest(400);

    // Build the widget tree
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<HomeProvider>.value(value: homeProvider),
          ChangeNotifierProvider<UserProvider>.value(value: userProvider),
          ChangeNotifierProvider<MapProvider>.value(value: mapProvider),
          ChangeNotifierProvider<ScreenSizeProvider>.value(
              value: screenSizeProvider),
          ChangeNotifierProvider<UpgradeChoicesProvider>.value(
              value: upgradeChoicesProvider),
        ],
        child: const MaterialApp(
          home: HomeWidget(),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Find the upgrade button - in mobile layout it might be styled differently
    // but should still have the "Upgrade" text
    final upgradeButton = find.text('Upgrade');
    expect(upgradeButton, findsOneWidget);

    // Tap the upgrade button
    await tester.tap(upgradeButton);
    await tester.pumpAndSettle();

    // Verify navigation to UpgradeChoicesWidget
    expect(find.byType(UpgradeChoicesWidget), findsOneWidget);

    // Verify correct planId was passed
    final upgradeWidget =
        tester.widget<UpgradeChoicesWidget>(find.byType(UpgradeChoicesWidget));
    expect(upgradeWidget.userPlanId, equals('test-plan-123'));
  });

  // Add these test cases to your existing test file

  testWidgets("Test Edit Info button functionality",
      (WidgetTester tester) async {
    // Mock providers
    final homeProvider = MockHomeProvider();

    // Create test user
    final user = UserModel(
      id: 'test-id',
      name: 'Test',
      surname: 'User',
      number: '1234567890',
      email: 'test@example.com',
      notificationsEnabled: true,
      plan: 'test_plan_id',
      planId: 'test_plan_id',
      balance: 10,
      isUser: true,
      gender: false,
      authId: '',
    );

    // Mock the HomeProvider behavior
    when(homeProvider.user).thenReturn(user);

    // Setup the widget test environment
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<HomeProvider>.value(value: homeProvider),
        ],
        child: MaterialApp(
          home: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => showMyProfileDialog(context),
              child: Text('Show Profile Dialog'),
            ),
          ),
        ),
      ),
    );

    // Tap button to show dialog
    await tester.tap(find.text('Show Profile Dialog'));
    await tester.pumpAndSettle();

    // Verify the profile dialog is shown
    expect(find.byType(AlertDialog), findsOneWidget);

    // Find and tap the Edit Info button
    final editInfoButton = find.text('Edit Info');
    expect(editInfoButton, findsOneWidget);

    await tester.tap(editInfoButton);
    await tester.pumpAndSettle();

    // Verify that the original dialog is closed and edit dialog is opened
    expect(find.text("Edit Profile"), findsOneWidget);
    expect(find.text("My Profile"),
        findsNothing); // Original dialog should be closed

    // Test closing the edit dialog
    final closeButtonFinder = find.widgetWithText(TextButton, 'Cancel').last;
    await tester.tap(closeButtonFinder);
    await tester.pumpAndSettle();

    // Verify both dialogs are dismissed
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets("Test dialog with female avatar", (WidgetTester tester) async {
    // Mock providers
    final homeProvider = MockHomeProvider();

    // Create test user with female gender
    final user = UserModel(
      id: 'test-id',
      name: 'Jane',
      surname: 'Doe',
      number: '0987654321',
      email: 'jane@example.com',
      notificationsEnabled: true,
      plan: 'test_plan_id',
      planId: 'test_plan_id',
      balance: 25,
      isUser: true,
      gender: true, // Female
      authId: '',
    );

    // Mock the HomeProvider behavior
    when(homeProvider.user).thenReturn(user);

    // Setup the widget test environment
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<HomeProvider>.value(value: homeProvider),
        ],
        child: MaterialApp(
          home: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => showMyProfileDialog(context),
              child: Text('Show Profile Dialog'),
            ),
          ),
        ),
      ),
    );

    // Tap button to show dialog
    await tester.tap(find.text('Show Profile Dialog'));
    await tester.pumpAndSettle();

    // Test that the dialog is shown
    expect(find.byType(AlertDialog), findsOneWidget);

    // Test female user details are displayed correctly
    expect(find.text('Jane Doe'), findsOneWidget);
    expect(find.text('jane@example.com'), findsOneWidget);
    expect(find.text('0987654321'), findsOneWidget);

    // Test avatar is displayed (should be female avatar for gender: true)
    expect(find.byType(CircleAvatar), findsOneWidget);
  });

  testWidgets("Test dialog with null gender (default male avatar)",
      (WidgetTester tester) async {
    // Mock providers
    final homeProvider = MockHomeProvider();

    // Create test user with null gender
    final user = UserModel(
      id: 'test-id',
      name: 'Alex',
      surname: 'Smith',
      number: '5555555555',
      email: 'alex@example.com',
      notificationsEnabled: true,
      plan: 'test_plan_id',
      planId: 'test_plan_id',
      balance: 15,
      isUser: true,
      gender: null, // Null gender should use male avatar
      authId: '',
    );

    // Mock the HomeProvider behavior
    when(homeProvider.user).thenReturn(user);

    // Setup the widget test environment
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<HomeProvider>.value(value: homeProvider),
        ],
        child: MaterialApp(
          home: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => showMyProfileDialog(context),
              child: Text('Show Profile Dialog'),
            ),
          ),
        ),
      ),
    );

    // Tap button to show dialog
    await tester.tap(find.text('Show Profile Dialog'));
    await tester.pumpAndSettle();

    // Test that the dialog is shown with correct user info
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.text('Alex Smith'), findsOneWidget);
    expect(find.text('alex@example.com'), findsOneWidget);
    expect(find.text('5555555555'), findsOneWidget);

    // Test avatar is displayed (should use default male avatar for null gender)
    expect(find.byType(CircleAvatar), findsOneWidget);
  });

  testWidgets("Test dialog dismissible by tapping outside",
      (WidgetTester tester) async {
    // Mock providers
    final homeProvider = MockHomeProvider();

    // Create test user
    final user = UserModel(
      id: 'test-id',
      name: 'Test',
      surname: 'User',
      number: '1234567890',
      email: 'test@example.com',
      notificationsEnabled: true,
      plan: 'test_plan_id',
      planId: 'test_plan_id',
      balance: 10,
      isUser: true,
      gender: false,
      authId: '',
    );

    // Mock the HomeProvider behavior
    when(homeProvider.user).thenReturn(user);

    // Setup the widget test environment
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<HomeProvider>.value(value: homeProvider),
        ],
        child: MaterialApp(
          home: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => showMyProfileDialog(context),
              child: Text('Show Profile Dialog'),
            ),
          ),
        ),
      ),
    );

    // Tap button to show dialog
    await tester.tap(find.text('Show Profile Dialog'));
    await tester.pumpAndSettle();

    // Verify dialog is shown
    expect(find.byType(AlertDialog), findsOneWidget);

    // Tap outside the dialog to dismiss it (barrierDismissible: true)
    await tester
        .tapAt(const Offset(50, 50)); // Tap in top-left corner, outside dialog
    await tester.pumpAndSettle();

    // Verify the dialog is dismissed
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets("Test ListTile icons and layout", (WidgetTester tester) async {
    // Mock providers
    final homeProvider = MockHomeProvider();

    // Create test user
    final user = UserModel(
      id: 'test-id',
      name: 'Test',
      surname: 'User',
      number: '1234567890',
      email: 'test@example.com',
      notificationsEnabled: true,
      plan: 'test_plan_id',
      planId: 'test_plan_id',
      balance: 10,
      isUser: true,
      gender: false,
      authId: '',
    );

    // Mock the HomeProvider behavior
    when(homeProvider.user).thenReturn(user);

    // Setup the widget test environment
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<HomeProvider>.value(value: homeProvider),
        ],
        child: MaterialApp(
          home: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => showMyProfileDialog(context),
              child: Text('Show Profile Dialog'),
            ),
          ),
        ),
      ),
    );

    // Tap button to show dialog
    await tester.tap(find.text('Show Profile Dialog'));
    await tester.pumpAndSettle();

    // Test that specific UI elements exist
    expect(find.byType(CircleAvatar), findsOneWidget);
    expect(find.byType(Divider), findsOneWidget);
    expect(find.byType(ListTile),
        findsNWidgets(2)); // Payment method and Edit Info

    // Test Edit Info ListTile has correct icons
    final editInfoListTile = find.widgetWithText(ListTile, 'Edit Info');
    expect(editInfoListTile, findsOneWidget);

    // Find icons within the ListTiles
    expect(find.byIcon(Icons.person), findsOneWidget);
    expect(find.byIcon(Icons.arrow_forward_ios), findsOneWidget);
  });

  testWidgets("Test dialog title and shape", (WidgetTester tester) async {
    // Mock providers
    final homeProvider = MockHomeProvider();

    // Create test user
    final user = UserModel(
      id: 'test-id',
      name: 'Test',
      surname: 'User',
      number: '1234567890',
      email: 'test@example.com',
      notificationsEnabled: true,
      plan: 'test_plan_id',
      planId: 'test_plan_id',
      balance: 10,
      isUser: true,
      gender: false,
      authId: '',
    );

    // Mock the HomeProvider behavior
    when(homeProvider.user).thenReturn(user);

    // Setup the widget test environment
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<HomeProvider>.value(value: homeProvider),
        ],
        child: MaterialApp(
          home: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => showMyProfileDialog(context),
              child: Text('Show Profile Dialog'),
            ),
          ),
        ),
      ),
    );

    // Tap button to show dialog
    await tester.tap(find.text('Show Profile Dialog'));
    await tester.pumpAndSettle();

    // Test dialog title
    expect(find.text("My Profile"), findsOneWidget);

    // Test that the dialog has the expected shape properties
    final alertDialog = tester.widget<AlertDialog>(find.byType(AlertDialog));
    expect(alertDialog.shape, isA<RoundedRectangleBorder>());

    final shape = alertDialog.shape as RoundedRectangleBorder;
    expect(shape.borderRadius, equals(BorderRadius.circular(15)));
  });

  testWidgets("Test StatefulBuilder usage in dialog",
      (WidgetTester tester) async {
    // Mock providers
    final homeProvider = MockHomeProvider();

    // Create test user
    final user = UserModel(
      id: 'test-id',
      name: 'Test',
      surname: 'User',
      number: '1234567890',
      email: 'test@example.com',
      notificationsEnabled: true,
      plan: 'test_plan_id',
      planId: 'test_plan_id',
      balance: 10,
      isUser: true,
      gender: false,
      authId: '',
    );

    // Mock the HomeProvider behavior
    when(homeProvider.user).thenReturn(user);

    // Setup the widget test environment
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<HomeProvider>.value(value: homeProvider),
        ],
        child: MaterialApp(
          home: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => showMyProfileDialog(context),
              child: Text('Show Profile Dialog'),
            ),
          ),
        ),
      ),
    );

    // Tap button to show dialog
    await tester.tap(find.text('Show Profile Dialog'));
    await tester.pumpAndSettle();

    // Verify StatefulBuilder is used in the dialog structure
    expect(find.byType(StatefulBuilder), findsOneWidget);
    expect(find.byType(AlertDialog), findsOneWidget);
  });
}
