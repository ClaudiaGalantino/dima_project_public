import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dima_project/sign_up/sign_up_form_base.dart';
import 'package:dima_project/upgrade/upgrade_choices/upgrade_choices_provider.dart';
import 'package:dima_project/util/screen_size_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:dima_project/Login/login.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'login_test.mocks.dart';

@GenerateNiceMocks([
  MockSpec<UserCredential>(),
  MockSpec<FirebaseAuth>(),
  MockSpec<FirebaseFirestore>(),
  MockSpec<ScreenSizeProvider>(),
  MockSpec<UpgradeChoicesProvider>(),
])
void main() {
  late MockFirebaseAuth mockAuth;
  late MockFirebaseFirestore mockFirestore;
  late MockUserCredential mockUserCredential;
  late MockScreenSizeProvider screenSizeProvider;
  late MockUpgradeChoicesProvider upgradeChoicesProvider;

  setUp(() {
    mockAuth = MockFirebaseAuth();
    mockFirestore = MockFirebaseFirestore();
    mockUserCredential = MockUserCredential();
    screenSizeProvider = MockScreenSizeProvider();
    upgradeChoicesProvider = MockUpgradeChoicesProvider();

    // when(screenSizeProvider.width).thenReturn(375.0);
    when(screenSizeProvider.height).thenReturn(812.0);
  });

  testWidgets('Sign in with valid credentials', (WidgetTester tester) async {
    // Arrange
    when(mockAuth.signInWithEmailAndPassword(
      email: 'martino@fiore.it',
      password: 'fiore123',
    )).thenAnswer((_) async => mockUserCredential);

    // Act
    await tester.pumpWidget(MaterialApp(
      home: Login(
        auth: mockAuth,
        firestore: mockFirestore,
      ),
    ));

    await tester.enterText(
        find.byType(TextFormField).at(0), 'martino@fiore.it');
    await tester.enterText(find.byType(TextFormField).at(1), 'fiore123');
    await tester.tap(find.byType(ElevatedButton));
    await tester.pump();

    // Assert: Verifica che il metodo sia stato chiamato
    verify(mockAuth.signInWithEmailAndPassword(
      email: 'martino@fiore.it',
      password: 'fiore123',
    )).called(1);

    // Verifica che il mockUserCredential sia stato restituito
    expect(mockUserCredential, isNotNull);
  });

  testWidgets('Error message is shown for invalid credentials',
      (WidgetTester tester) async {
    // Arrange
    when(mockAuth.signInWithEmailAndPassword(
      email: 'invalid@example.com',
      password: 'wrongpassword',
    )).thenThrow(FirebaseAuthException(code: 'user-not-found'));

    // Act
    await tester.pumpWidget(MaterialApp(
      home: Login(
        auth: mockAuth,
        firestore: mockFirestore,
      ),
    ));

    await tester.enterText(
        find.byType(TextFormField).at(0), 'invalid@example.com');
    await tester.enterText(find.byType(TextFormField).at(1), 'wrongpassword');
    await tester.tap(find.byType(ElevatedButton));
    await tester.pump();

    // Assert: Check if error message is displayed
    expect(find.text('No user found for that email.'), findsOneWidget);
  });

  testWidgets('Error message is shown for wrong password',
      (WidgetTester tester) async {
    // Arrange
    when(mockAuth.signInWithEmailAndPassword(
      email: 'valid@example.com',
      password: 'wrongpassword',
    )).thenThrow(FirebaseAuthException(code: 'wrong-password'));

    // Act
    await tester.pumpWidget(MaterialApp(
      home: Login(auth: mockAuth, firestore: mockFirestore),
    ));

    await tester.enterText(
        find.byType(TextFormField).at(0), 'valid@example.com');
    await tester.enterText(find.byType(TextFormField).at(1), 'wrongpassword');
    await tester.tap(find.byType(ElevatedButton));
    await tester.pump();

    // Assert: Check if error message is displayed
    expect(find.text('Wrong password provided for that user.'), findsOneWidget);
  });

  testWidgets('Generic error message is shown for other exceptions',
      (WidgetTester tester) async {
    // Arrange
    final errorMessage = 'Network error';
    when(mockAuth.signInWithEmailAndPassword(
      email: 'valid@example.com',
      password: 'password',
    )).thenThrow(
        FirebaseAuthException(code: 'network-error', message: errorMessage));

    // Act
    await tester.pumpWidget(MaterialApp(
      home: Login(auth: mockAuth, firestore: mockFirestore),
    ));

    await tester.enterText(
        find.byType(TextFormField).at(0), 'valid@example.com');
    await tester.enterText(find.byType(TextFormField).at(1), 'password');
    await tester.tap(find.byType(ElevatedButton));
    await tester.pump();

    // Assert: Check if generic error message is displayed
    expect(find.text('An error occurred: $errorMessage'), findsOneWidget);
  });

  testWidgets('Toggles password visibility when tapping the eye icon',
      (WidgetTester tester) async {
    // Arrange
    await tester.pumpWidget(
        MaterialApp(home: Login(auth: mockAuth, firestore: mockFirestore)));

    // Find the IconButton
    final visibilityToggle = find.byIcon(Icons.visibility_off);
    expect(visibilityToggle, findsOneWidget);

    // Tap to toggle visibility
    await tester.tap(visibilityToggle);
    await tester.pump();

    // After tapping, it should change to Icons.visibility
    expect(find.byIcon(Icons.visibility), findsOneWidget);
  });

  testWidgets('Navigates to SignUpFormBase when tapping sign up button',
      (WidgetTester tester) async {
    // Mock the navigation
    when(mockAuth.userChanges()).thenAnswer((_) => Stream.empty());

    // Arrange: wrap everything with the needed providers and override the navigator
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<ScreenSizeProvider>.value(
              value: screenSizeProvider),
          ChangeNotifierProvider<UpgradeChoicesProvider>.value(
              value: upgradeChoicesProvider),
        ],
        child: MaterialApp(
          // Override the routes to use your test version
          routes: {
            '/signup': (context) => SignUpFormBase(
                  auth: mockAuth,
                  firestore: mockFirestore,
                ),
          },
          home: Login(
            auth: mockAuth,
            firestore: mockFirestore,
          ),
        ),
      ),
    );

    // Act
    await tester.tap(find.text('New user? Sign up'));
    await tester.pumpAndSettle();

    // Assert
    expect(find.byType(SignUpFormBase), findsOneWidget);
  });

  Widget createSignUpFormBase() {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<ScreenSizeProvider>.value(
          value: screenSizeProvider,
        ),
        ChangeNotifierProvider<UpgradeChoicesProvider>.value(
          value: upgradeChoicesProvider,
        ),
      ],
      child: MaterialApp(
        home: SignUpFormBase(
          auth: mockAuth,
          firestore: mockFirestore,
        ),
      ),
    );
  }

  testWidgets('Mismatched passwords prevent moving to next section',
      (WidgetTester tester) async {
    // Ignore overflow errors for this test
    await tester.runAsync(() async {
      // Set a wider screen to minimize layout issues
      when(screenSizeProvider.width).thenReturn(1200.0);
      when(screenSizeProvider.height).thenReturn(500.0);

      // Arrange
      await tester.pumpWidget(
        createSignUpFormBase(),
      );

      await tester.pumpAndSettle();

      // Find form fields
      final nameField = find.byType(TextFormField).at(0);
      final surnameField = find.byType(TextFormField).at(1);
      final genderField = find.byType(DropdownButtonFormField<bool>).first;
      final emailField = find.byType(TextFormField).at(2);
      final passwordField = find.byType(TextFormField).at(3);
      final confirmPasswordField = find.byType(TextFormField).at(4);

      // Get the scrollable widget
      final scrollable = find.byType(SingleChildScrollView).first;

      // Fill out the form fields
      await tester.enterText(nameField, 'John');
      await tester.enterText(surnameField, 'Doe');

      // Scroll to and interact with the gender field
      await tester.dragUntilVisible(
        genderField,
        scrollable,
        const Offset(0, 100), // Increased offset for better scrolling
      );
      await tester.pumpAndSettle();
      await tester.tap(genderField);
      await tester.pumpAndSettle();

      // Select Male (using last to find the dropdown item after it's opened)
      await tester.tap(find.text('Male').last);
      await tester.pumpAndSettle();

      // Scroll to and fill email
      await tester.dragUntilVisible(
        emailField,
        scrollable,
        const Offset(0, 100),
      );
      await tester.pumpAndSettle();
      await tester.enterText(emailField, 'john.doe@example.com');

      // Scroll to and fill password
      await tester.dragUntilVisible(
        passwordField,
        scrollable,
        const Offset(0, 100),
      );
      await tester.pumpAndSettle();
      await tester.enterText(passwordField, 'password123');

      // Scroll to and fill confirm password with a different value
      await tester.dragUntilVisible(
        confirmPasswordField,
        scrollable,
        const Offset(0, 100),
      );
      await tester.pumpAndSettle();
      await tester.enterText(confirmPasswordField, 'differentpassword');

      // Find and tap the Next button
      final nextButton = find.text('Next');
      await tester.dragUntilVisible(
        nextButton,
        scrollable,
        const Offset(0, 100),
      );
      await tester.pumpAndSettle();
      await tester.tap(nextButton);
      await tester.pumpAndSettle();

      // Verify we're still on the first page due to password mismatch
      expect(find.text('Password'), findsOneWidget);
      expect(find.text('Confirm password'), findsOneWidget);
    });
  });
}
