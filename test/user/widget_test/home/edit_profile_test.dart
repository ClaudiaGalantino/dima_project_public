// Add these imports to your test file
import 'package:dima_project/home/edit_profile.dart';
import 'package:dima_project/home/home_provider.dart';
import 'package:dima_project/models/user_model.dart';
import 'package:dima_project/operator/user_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:provider/provider.dart';

import '../../../operator/client_info_test.mocks.dart';

// Add these to your @GenerateNiceMocks annotation
@GenerateNiceMocks([
  MockSpec<HomeProvider>(),
  MockSpec<UserProvider>(),
])
void main() {
  group('EditProfilePage _saveProfile tests', () {
    testWidgets('Test _saveProfile with valid data',
        (WidgetTester tester) async {
      // Create mocks
      final mockHomeProvider = MockHomeProvider();
      final mockUserProvider = MockUserProvider();

      // Create test user
      final testUser = UserModel(
        id: 'test-user-id',
        name: 'John',
        surname: 'Doe',
        number: '+39 1234567890',
        email: 'john@example.com',
        notificationsEnabled: true,
        plan: 'test_plan_id',
        planId: 'test_plan_id',
        balance: 10,
        isUser: true,
        gender: false,
        authId: 'auth-id',
      );

      // Mock provider behaviors
      when(mockHomeProvider.user).thenReturn(testUser);
      when(mockUserProvider.updateUserProfile(any, any, any, any))
          .thenAnswer((_) async => {});
      when(mockHomeProvider.fetchUserData(any)).thenAnswer((_) async => {});

      bool onCloseCalled = false;

      // Build widget
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<HomeProvider>.value(value: mockHomeProvider),
            ChangeNotifierProvider<UserProvider>.value(value: mockUserProvider),
          ],
          child: MaterialApp(
            home: Scaffold(
              body: EditProfilePage(
                onClose: () => onCloseCalled = true,
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Verify initial values are loaded
      expect(find.text('John'), findsOneWidget);
      expect(find.text('Doe'), findsOneWidget);
      expect(find.text('+39 1234567890'), findsOneWidget);

      // Modify the form fields
      await tester.enterText(find.byType(TextFormField).at(0), 'Jane');
      await tester.enterText(find.byType(TextFormField).at(1), 'Smith');
      await tester.enterText(
          find.byType(TextFormField).at(2), '+39 9876543210');

      // Tap Save Changes button
      await tester.tap(find.text('Save Changes'));
      await tester.pumpAndSettle();

      // Verify updateUserProfile was called with correct parameters
      verify(mockUserProvider.updateUserProfile(
        'test-user-id',
        'Jane',
        'Smith',
        '+39 9876543210',
      )).called(1);

      // Verify fetchUserData was called
      verify(mockHomeProvider.fetchUserData('test-user-id')).called(1);

      // Verify onClose callback was called
      expect(onCloseCalled, isTrue);

      // Verify success snackbar is shown
      expect(find.text('Profile updated successfully!'), findsOneWidget);
    });

    testWidgets('Test _saveProfile with invalid phone number',
        (WidgetTester tester) async {
      // Create mocks
      final mockHomeProvider = MockHomeProvider();
      final mockUserProvider = MockUserProvider();

      // Create test user
      final testUser = UserModel(
        id: 'test-user-id',
        name: 'John',
        surname: 'Doe',
        number: '+1 1234567890',
        email: 'john@example.com',
        notificationsEnabled: true,
        plan: 'test_plan_id',
        planId: 'test_plan_id',
        balance: 10,
        isUser: true,
        gender: false,
        authId: 'auth-id',
      );

      // Mock provider behaviors
      when(mockHomeProvider.user).thenReturn(testUser);

      bool onCloseCalled = false;

      // Build widget
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<HomeProvider>.value(value: mockHomeProvider),
            ChangeNotifierProvider<UserProvider>.value(value: mockUserProvider),
          ],
          child: MaterialApp(
            home: Scaffold(
              body: EditProfilePage(
                onClose: () => onCloseCalled = true,
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Enter invalid phone number
      await tester.enterText(find.byType(TextFormField).at(2), 'invalid-phone');

      // Tap Save Changes button
      await tester.tap(find.text('Save Changes'));
      await tester.pumpAndSettle();

      // Verify validation error is shown
      expect(find.text('Enter a valid phone number'), findsOneWidget);

      // Verify updateUserProfile was NOT called
      verifyNever(mockUserProvider.updateUserProfile(any, any, any, any));

      // Verify onClose callback was NOT called
      expect(onCloseCalled, isFalse);

      // Verify no success snackbar
      expect(find.text('Profile updated successfully!'), findsNothing);
    });

    testWidgets('Test Cancel button functionality',
        (WidgetTester tester) async {
      // Create mocks
      final mockHomeProvider = MockHomeProvider();
      final mockUserProvider = MockUserProvider();

      // Create test user
      final testUser = UserModel(
        id: 'test-user-id',
        name: 'John',
        surname: 'Doe',
        number: '+1 1234567890',
        email: 'john@example.com',
        notificationsEnabled: true,
        plan: 'test_plan_id',
        planId: 'test_plan_id',
        balance: 10,
        isUser: true,
        gender: false,
        authId: 'auth-id',
      );

      // Mock provider behaviors
      when(mockHomeProvider.user).thenReturn(testUser);

      bool onCloseCalled = false;

      // Build widget
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<HomeProvider>.value(value: mockHomeProvider),
            ChangeNotifierProvider<UserProvider>.value(value: mockUserProvider),
          ],
          child: MaterialApp(
            home: Scaffold(
              body: EditProfilePage(
                onClose: () => onCloseCalled = true,
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Tap Cancel button
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      // Verify onClose callback was called
      expect(onCloseCalled, isTrue);

      // Verify updateUserProfile was NOT called
      verifyNever(mockUserProvider.updateUserProfile(any, any, any, any));
    });

    testWidgets('Test form field controllers are properly initialized',
        (WidgetTester tester) async {
      // Create mocks
      final mockHomeProvider = MockHomeProvider();
      final mockUserProvider = MockUserProvider();

      // Create test user with specific data
      final testUser = UserModel(
        id: 'test-user-id',
        name: 'Alice',
        surname: 'Johnson',
        number: '+44 7123456789',
        email: 'alice@example.com',
        notificationsEnabled: true,
        plan: 'test_plan_id',
        planId: 'test_plan_id',
        balance: 25,
        isUser: true,
        gender: true,
        authId: 'auth-id',
      );

      // Mock provider behaviors
      when(mockHomeProvider.user).thenReturn(testUser);

      // Build widget
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<HomeProvider>.value(value: mockHomeProvider),
            ChangeNotifierProvider<UserProvider>.value(value: mockUserProvider),
          ],
          child: MaterialApp(
            home: Scaffold(
              body: EditProfilePage(onClose: () {}),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Verify form fields are initialized with user data
      final nameField =
          tester.widget<TextFormField>(find.byType(TextFormField).at(0));
      final surnameField =
          tester.widget<TextFormField>(find.byType(TextFormField).at(1));
      final phoneField =
          tester.widget<TextFormField>(find.byType(TextFormField).at(2));

      expect(nameField.controller?.text, equals('Alice'));
      expect(surnameField.controller?.text, equals('Johnson'));
      expect(phoneField.controller?.text, equals('+44 7123456789'));
    });

    testWidgets('Test phone number validation with various formats',
        (WidgetTester tester) async {
      final mockHomeProvider = MockHomeProvider();
      final mockUserProvider = MockUserProvider();

      final testUser = UserModel(
        id: 'test-user-id',
        name: 'John',
        surname: 'Doe',
        number: '+1 1234567890',
        email: 'john@example.com',
        notificationsEnabled: true,
        plan: 'test_plan_id',
        planId: 'test_plan_id',
        balance: 10,
        isUser: true,
        gender: false,
        authId: 'auth-id',
      );

      when(mockHomeProvider.user).thenReturn(testUser);

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<HomeProvider>.value(value: mockHomeProvider),
            ChangeNotifierProvider<UserProvider>.value(value: mockUserProvider),
          ],
          child: MaterialApp(
            home: Scaffold(
              body: EditProfilePage(onClose: () {}),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Test valid phone numbers
      final validNumbers = [
        '+39 1234567890',
        '+39 7123456789',
        '+39 3123456789'
      ];

      for (String validNumber in validNumbers) {
        await tester.enterText(find.byType(TextFormField).at(2), validNumber);
        await tester.tap(find.text('Save Changes'));
        await tester.pumpAndSettle();

        // Should not show validation error
        expect(find.text('Enter a valid phone number'), findsNothing);

        // Clear any snackbar for next iteration
        ScaffoldMessenger.of(tester.element(find.byType(Scaffold)))
            .clearSnackBars();
        await tester.pumpAndSettle();
      }

      // Test invalid phone numbers
      final invalidNumbers = ['123456789', '+1 12345', 'abc123', ''];

      for (String invalidNumber in invalidNumbers) {
        await tester.enterText(find.byType(TextFormField).at(2), invalidNumber);
        await tester.tap(find.text('Save Changes'));
        await tester.pumpAndSettle();

        if (invalidNumber.isNotEmpty) {
          // Should show validation error for non-empty invalid numbers
          expect(find.text('Enter a valid phone number'), findsOneWidget);
        }
      }
    });
  });
}
