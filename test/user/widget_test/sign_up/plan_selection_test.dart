import 'package:dima_project/sign_up/plan_selection_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import 'package:dima_project/upgrade/upgrade_choices/upgrade_choices_provider.dart';
import 'package:dima_project/util/screen_size_provider.dart';
import 'package:dima_project/models/phone_plan_model.dart';

// Generate mocks
@GenerateNiceMocks([
  MockSpec<FirebaseAuth>(),
  MockSpec<FirebaseFirestore>(),
  MockSpec<UserCredential>(),
  MockSpec<User>(as: #MockFirebaseUser),
  MockSpec<DocumentReference<Map<String, dynamic>>>(
      as: #MockDocumentReferenceMap),
  MockSpec<CollectionReference>(),
  MockSpec<CollectionReference<Map<String, dynamic>>>(
    as: #MockCollectionReferenceMap,
  ),
  MockSpec<NavigatorObserver>(),
  MockSpec<UpgradeChoicesProvider>()
])
import 'plan_selection_test.mocks.dart';

void main() {
  late MockFirebaseAuth mockFirebaseAuth;
  late MockFirebaseFirestore mockFirebaseFirestore;
  late MockUserCredential mockUserCredential;
  late MockFirebaseUser mockUser;
  late MockDocumentReferenceMap mockDocumentReference;
  late MockCollectionReferenceMap mockCollectionReference;
  late MockNavigatorObserver mockNavigatorObserver;
  late MockUpgradeChoicesProvider mockUpgradeChoicesProvider;

  late GlobalKey<FormState> formKey;
  late TextEditingController nameController;
  late TextEditingController surnameController;
  late TextEditingController numberController;
  late TextEditingController emailController;
  late TextEditingController genderController;
  late TextEditingController passwordController;
  late ScreenSizeProvider screenSizeProvider;

  setUp(() {
    mockFirebaseAuth = MockFirebaseAuth();
    mockFirebaseFirestore = MockFirebaseFirestore();
    mockUserCredential = MockUserCredential();
    mockUser = MockFirebaseUser();
    mockDocumentReference = MockDocumentReferenceMap();
    mockCollectionReference = MockCollectionReferenceMap();
    mockNavigatorObserver = MockNavigatorObserver();
    mockUpgradeChoicesProvider = MockUpgradeChoicesProvider();

    formKey = GlobalKey<FormState>();
    nameController = TextEditingController(text: 'Test');
    surnameController = TextEditingController(text: 'User');
    numberController = TextEditingController(text: '1234567890');
    emailController = TextEditingController(text: 'test@example.com');
    genderController = TextEditingController(text: 'false'); // For male
    passwordController = TextEditingController();
    screenSizeProvider = ScreenSizeProvider();

    // Configure mock expectations
    when(mockFirebaseAuth.createUserWithEmailAndPassword(
      email: anyNamed('email'),
      password: anyNamed('password'),
    )).thenAnswer((_) async => mockUserCredential);

    when(mockFirebaseAuth.currentUser).thenReturn(mockUser);
    when(mockUser.uid).thenReturn('test-user-id');

    when(mockFirebaseFirestore.collection('users'))
        .thenReturn(mockCollectionReference);
    when(mockCollectionReference.doc(any)).thenReturn(mockDocumentReference);
    when(mockDocumentReference.set(any)).thenAnswer((_) => Future.value());

    when(mockUpgradeChoicesProvider.plans).thenReturn([
      PhonePlan(
        planId: '1',
        name: 'Basic',
        price: 10,
        gb: 5,
        minutes: 100,
        sms: 100,
      ),
    ]);
    when(mockUpgradeChoicesProvider.isLoading).thenReturn(false);
  });

  Future<void> pumpPlanSelectionSection(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        navigatorObservers: [mockNavigatorObserver],
        home: MultiProvider(
          providers: [
            ChangeNotifierProvider<UpgradeChoicesProvider>.value(
              value: mockUpgradeChoicesProvider,
            ),
            ChangeNotifierProvider<ScreenSizeProvider>.value(
              value: screenSizeProvider,
            ),
          ],
          child: Scaffold(
            body: PlanSelectionSection(
              formKey: formKey,
              nameController: nameController,
              surnameController: surnameController,
              numberController: numberController,
              emailController: emailController,
              genderController: genderController,
              passwordController: passwordController,
              screenSizeProvider: screenSizeProvider,
              auth: mockFirebaseAuth,
              firestore: mockFirebaseFirestore,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  group('PlanSelectionSection password validation tests', () {
    testWidgets('Shows error dialog when password is less than 6 characters',
        (WidgetTester tester) async {
      await pumpPlanSelectionSection(tester);

      // Select a plan
      await tester.tap(find.byType(PlanCard).first);
      await tester.pumpAndSettle();

      // Set an invalid password (less than 6 characters)
      passwordController.text = '12345';

      // Tap the Sign Up button
      await tester.tap(find.text('Sign Up'));
      await tester.pumpAndSettle();

      // Verify that the error dialog is shown
      expect(find.text('Password Error'), findsOneWidget);
      expect(find.text('Password must be at least 6 characters long.'),
          findsOneWidget);

      // Verify that Firebase Auth was not called
      verifyNever(mockFirebaseAuth.createUserWithEmailAndPassword(
        email: anyNamed('email'),
        password: anyNamed('password'),
      ));
    });

    testWidgets('Proceeds with sign up when password is at least 6 characters',
        (WidgetTester tester) async {
      await pumpPlanSelectionSection(tester);

      // Select a plan
      await tester.tap(find.byType(PlanCard).first);
      await tester.pumpAndSettle();

      // Set a valid password (at least 6 characters)
      passwordController.text = '123456';

      // Tap the Sign Up button
      await tester.tap(find.text('Sign Up'));
      await tester.pumpAndSettle();

      // Verify that Firebase Auth was called
      verify(mockFirebaseAuth.createUserWithEmailAndPassword(
        email: 'test@example.com',
        password: '123456',
      )).called(1);

      // Verify that Firestore was called to create the user document
      verify(mockDocumentReference.set(any)).called(1);
    });

    testWidgets('Handles Firebase Auth exceptions properly',
        (WidgetTester tester) async {
      // Set up the mock to throw an exception
      when(mockFirebaseAuth.createUserWithEmailAndPassword(
        email: anyNamed('email'),
        password: anyNamed('password'),
      )).thenThrow(FirebaseAuthException(code: 'email-already-in-use'));

      await pumpPlanSelectionSection(tester);

      // Select a plan
      await tester.tap(find.byType(PlanCard).first);
      await tester.pumpAndSettle();

      // Set a valid password
      passwordController.text = '123456';

      // Tap the Sign Up button
      await tester.tap(find.text('Sign Up'));
      await tester.pumpAndSettle();

      // Verify that Firebase Auth was called
      verify(mockFirebaseAuth.createUserWithEmailAndPassword(
        email: 'test@example.com',
        password: '123456',
      )).called(1);

      // Verify that Firestore was not called
      verifyNever(mockDocumentReference.set(any));
    });
  });
}
