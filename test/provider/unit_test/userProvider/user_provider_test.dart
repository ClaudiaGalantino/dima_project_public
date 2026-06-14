import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dima_project/models/user_model.dart';
import 'package:dima_project/operator/user_provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

// Generate mocks
@GenerateNiceMocks([
  MockSpec<FirebaseFirestore>(),
  MockSpec<FirebaseAuth>(),
  MockSpec<User>(),
  MockSpec<CollectionReference>(),
  MockSpec<QuerySnapshot>(),
  MockSpec<Query<Map<String, dynamic>>>(),
  MockSpec<QueryDocumentSnapshot<Map<String, dynamic>>>(),
  MockSpec<DocumentReference<UserModel>>(),
  MockSpec<DocumentReference<Map<String, dynamic>>>(
      as: #MockDocumentReferenceMap),
  MockSpec<DocumentSnapshot<Map<String, dynamic>>>(),
])
import 'user_provider_test.mocks.dart';

void main() {
  late UserProvider userProvider;
  late MockFirebaseFirestore mockFirestore;
  late MockFirebaseAuth mockFirebaseAuth;
  late MockCollectionReference<Map<String, dynamic>> mockCollectionReference;
  late MockQuery mockQuery;
  late MockQuerySnapshot<Map<String, dynamic>> mockQuerySnapshot;
  late MockDocumentReferenceMap mockDocumentReference;
  late MockDocumentSnapshot mockDocumentSnapshot;

  setUp(() {
    mockFirestore = MockFirebaseFirestore();
    mockFirebaseAuth = MockFirebaseAuth();
    mockCollectionReference = MockCollectionReference<Map<String, dynamic>>();
    mockQuery = MockQuery();
    mockQuerySnapshot = MockQuerySnapshot<Map<String, dynamic>>();
    mockDocumentReference = MockDocumentReferenceMap();
    mockDocumentSnapshot = MockDocumentSnapshot();

    // Setup the class that contains the function
    userProvider =
        UserProvider(firestore: mockFirestore, auth: mockFirebaseAuth);

    // Mock the Firestore instance to return the mock collection reference
//fetchUserList()
    when(mockFirestore.collection('users')).thenReturn(mockCollectionReference);

    when(mockCollectionReference.where('isUser', isEqualTo: true))
        .thenReturn(mockQuery);

    when(mockQuery.get()).thenAnswer((_) async => mockQuerySnapshot);

//fetchOperator(String userId)

    when(mockCollectionReference.doc(any)).thenReturn(mockDocumentReference);

    when(mockDocumentReference.get())
        .thenAnswer((_) async => mockDocumentSnapshot);

    //retrieveuserData(String userId)
    //uses the same mockDocumentReference as fetchOperator and fetchUserList
  });

  test(
      'fetchUserList(), returns a List of 1 client from the provider when the call is successful',
      () async {
    // Mock the data returned from Firestore
    when(mockQuerySnapshot.docs).thenAnswer((_) => [
          MockQueryDocumentSnapshot(),
        ]);

    var userDoc = {
      'id': 'UlDDR9AyHBR8p8A9D9DpVM4ghUt1',
      'name': 'Test',
      'surname': 'User',
      'number': '1234567890',
      'email': 'test@example.com',
      'notificationsEnabled': true,
      'plan': 'test_plan_id',
      'planId': 'test_plan_id',
      'balance': 10,
      'isUser': true,
      'authId': '',
    };
// Mock the data returned from Firestore
    final mockDoc = MockQueryDocumentSnapshot();
    when(mockDoc.data()).thenReturn(userDoc);
    when(mockQuerySnapshot.docs).thenReturn([mockDoc]);

    await userProvider.fetchUserList();

    //verifico che la mia lista contenga una lista con solo user
    expect(userProvider.userList.length, 1);
  });

  test(
      'fetchOperator(userId), test that the operator exists and is correctly returned',
      () async {
    // Mock the data returned from Firestore
    var userId = 'UlDDR9AyHBR8p8A9D9DpVM4ghUt1';

    var userDoc = {
      'id': 'UlDDR9AyHBR8p8A9D9DpVM4ghUt1',
      'name': 'Operator',
      'surname': 'Test',
      'isUser': false,
      'authId': '',
    };

    when(mockDocumentSnapshot.exists).thenReturn(true);
    when(mockDocumentSnapshot.data()).thenReturn(userDoc);
    when(mockDocumentSnapshot.id).thenReturn(userId);

    var operator = await userProvider.fetchOperator(userId);

    expect(operator!.name, ('Operator'));
  });

  test(
      'fetchOperator(userId), test that the operator does not exists (if is false)',
      () async {
    // Mock the data returned from Firestore
    var userId = 'UlDDR9AyHBR8p8A9D9DpVM4ghUt1';

    var userDoc = {
      'id': 'UlDDR9AyHBR8p8A9D9DpVM4ghUt1',
      'name': 'Operator',
      'surname': 'Test',
      'isUser': true,
      'authId': '',
    };

    when(mockDocumentSnapshot.exists).thenReturn(true);
    when(mockDocumentSnapshot.data()).thenReturn(userDoc);
    when(mockDocumentSnapshot.id).thenReturn(userId);

    var operator = await userProvider.fetchOperator(userId);

    expect(operator, null);
  });

  test('retrieveUserData(userId) when if is true', () async {
    var userId = 'UlDDR9AyHBR8p8A9D9DpVM4ghUt1';

    var userDoc = {
      'id': 'UlDDR9AyHBR8p8A9D9DpVM4ghUt1',
      'name': 'User',
      'surname': 'Test',
      'isUser': true,
      'authId': '',
    };

    when(mockDocumentSnapshot.exists).thenReturn(true);
    when(mockDocumentSnapshot.data()).thenReturn(userDoc);
    when(mockDocumentSnapshot.id).thenReturn(userId);

    var user = await userProvider.retrieveUserData(userId);

    expect(user!.id, ('UlDDR9AyHBR8p8A9D9DpVM4ghUt1'));
  });

  test('retrieveUserData(userId) when if is false', () async {
    var userId = 'UlDDR9AyHBR8p8A9D9DpVM4ghUt1';

    var userDoc = {
      'id': 'UlDDR9AyHBR8p8A9D9DpVM4ghUt1',
      'name': 'User',
      'surname': 'Test',
      'isUser': true,
      'authId': '',
    };

    when(mockDocumentSnapshot.exists).thenReturn(false);
    when(mockDocumentSnapshot.data()).thenReturn(userDoc);
    when(mockDocumentSnapshot.id).thenReturn(userId);

    var user = await userProvider.retrieveUserData(userId);

    expect(user, null);
  });

  test('fetchUserList() enters catch block when an exception is thrown',
      () async {
    // Simulate an exception being thrown when calling Firestore
    when(mockQuery.get()).thenThrow(Exception('Firestore error'));

    await userProvider.fetchUserList();

    // Verify that the userList is empty after the exception
    expect(userProvider.userList.isEmpty, true);
    // Verify that isLoading is set to false after the operation
    expect(userProvider.isLoading, false);
  });

  test('fetchOperator(userId) enters catch block when an exception is thrown',
      () async {
    var userId = 'UlDDR9AyHBR8p8A9D9DpVM4ghUt1';

    // Simulate an exception being thrown when calling Firestore
    when(mockDocumentReference.get()).thenThrow(Exception('Firestore error'));

    var operator = await userProvider.fetchOperator(userId);

    // Verify that the operator is null after the exception
    expect(operator, null);
    // Verify that isLoading is set to false after the operation
    expect(userProvider.isLoading, false);
  });

  test(
      'retrieveUserData(userId) enters catch block when an exception is thrown',
      () async {
    var userId = 'UlDDR9AyHBR8p8A9D9DpVM4ghUt1';

    // Simulate an exception being thrown when calling Firestore
    when(mockDocumentReference.get()).thenThrow(Exception('Firestore error'));

    var user = await userProvider.retrieveUserData(userId);

    // Verify that the user is null after the exception
    expect(user, null);
    // Verify that isLoading is set to false after the operation
    expect(userProvider.isLoading, false);
  });

  test('toFirestore should convert UserModel to Map correctly', () {
    final user = UserModel(
      balance: 10,
      email: 'test@example.com',
      id: 'UlDDR9AyHBR8p8A9D9DpVM4ghUt1',
      authId: 'auth123',
      plan: 'Pro',
      planId: 'plan_xyz',
      number: '1234567890',
      name: 'John',
      surname: 'Doe',
      gender: false,
      isUser: true,
      notificationsEnabled: true,
    );

    final map = user.toFirestore();

    expect(map, {
      'balance': 10,
      'email': 'test@example.com',
      'authId': 'auth123',
      'plan': 'Pro',
      'planId': 'plan_xyz',
      'number': '1234567890',
      'name': 'John',
      'surname': 'Doe',
      'gender': false,
      'isUser': true,
      'notificationsEnabled': true,
    });
  });

  test('getFirebaseUser() should return the current Firebase user', () {
    // Create a mock User
    final mockUser = MockUser();

    when(mockFirebaseAuth.currentUser).thenReturn(mockUser);
    final result = userProvider.getFirebaseUser();

    expect(result, equals(mockUser));

    verify(mockFirebaseAuth.currentUser).called(1);
  });

  // Add these tests to your existing test file

  test('updateUserProfile should update user profile successfully', () async {
    var userId = 'UlDDR9AyHBR8p8A9D9DpVM4ghUt1';
    var name = 'Updated Name';
    var surname = 'Updated Surname';
    var number = '9876543210';

    // Set up the current user in the provider
    userProvider.user = UserModel(
      id: userId,
      name: 'Old Name',
      surname: 'Old Surname',
      email: 'test@example.com',
      number: '1234567890',
      isUser: true,
      balance: 10,
      authId: 'auth123',
      plan: 'Pro',
      planId: 'plan_xyz',
      notificationsEnabled: true,
    );

    // Mock the document update to succeed
    when(mockDocumentReference.update(any))
        .thenAnswer((_) async => Future<void>.value());

    userProvider.updateUserProfile(userId, name, surname, number);

    // Wait for the async operation to complete
    await Future.delayed(Duration(milliseconds: 100));

    // Verify that the update method was called with correct data
    verify(mockDocumentReference.update({
      'name': name,
      'surname': surname,
      'number': number,
    })).called(1);

    // Verify that the local user object was updated
    expect(userProvider.user!.name, name);
    expect(userProvider.user!.surname, surname);
    expect(userProvider.user!.number, number);
  });

  test('updateUserProfile should only update non-empty fields', () async {
    var userId = 'UlDDR9AyHBR8p8A9D9DpVM4ghUt1';
    var name = 'Updated Name';
    var surname = ''; // Empty surname should not be updated
    var number = 'Updated Number';

    // Mock the document update to succeed
    when(mockDocumentReference.update(any))
        .thenAnswer((_) async => Future<void>.value());

    userProvider.updateUserProfile(userId, name, surname, number);

    // Wait for the async operation to complete
    await Future.delayed(Duration(milliseconds: 100));

    // Verify that only non-empty fields were included in the update
    verify(mockDocumentReference.update({
      'name': name,
      'number': number,
      // Note: surname should not be included since it's empty
    })).called(1);
  });

  test('updateUserProfile should not update if all fields are empty', () async {
    var userId = 'UlDDR9AyHBR8p8A9D9DpVM4ghUt1';
    var name = '';
    var surname = '';
    var number = '';

    userProvider.updateUserProfile(userId, name, surname, number);

    // Wait for the async operation to complete
    await Future.delayed(Duration(milliseconds: 100));

    // Verify that update was never called since all fields are empty
    verifyNever(mockDocumentReference.update(any));
  });

  test('updateUserProfile should handle Firestore update error', () async {
    var userId = 'UlDDR9AyHBR8p8A9D9DpVM4ghUt1';
    var name = 'Updated Name';
    var surname = 'Updated Surname';
    var number = '9876543210';

    // Set up the complete mock chain
    when(mockFirestore.collection('users')).thenReturn(mockCollectionReference);
    when(mockCollectionReference.doc(userId)).thenReturn(mockDocumentReference);

    // Mock the document update to return a Future that completes with an error
    when(mockDocumentReference.update(any))
        .thenAnswer((_) => Future.error(Exception('Firestore update error')));

    // This should not throw an exception due to catchError handling
    userProvider.updateUserProfile(userId, name, surname, number);

    // Wait longer for the async operation and error handling to complete
    await Future.delayed(Duration(milliseconds: 500));

    // Verify that the update method was called
    verify(mockDocumentReference.update({
      'name': name,
      'surname': surname,
      'number': number,
    })).called(1);
  });

  test(
      'updateUserProfile should not update local user if userId does not match',
      () async {
    var userId = 'different_user_id';
    var currentUserId = 'UlDDR9AyHBR8p8A9D9DpVM4ghUt1';
    var name = 'Updated Name';
    var surname = 'Updated Surname';
    var number = '9876543210';

    // Set up the current user in the provider with different ID
    var originalUser = UserModel(
      id: currentUserId,
      name: 'Original Name',
      surname: 'Original Surname',
      email: 'test@example.com',
      number: '1234567890',
      isUser: true,
      balance: 10,
      authId: 'auth123',
      plan: 'Pro',
      planId: 'plan_xyz',
      notificationsEnabled: true,
    );
    userProvider.user = originalUser;

    // Mock the document update to succeed
    when(mockDocumentReference.update(any))
        .thenAnswer((_) async => Future<void>.value());

    userProvider.updateUserProfile(userId, name, surname, number);

    // Wait for the async operation to complete
    await Future.delayed(Duration(milliseconds: 100));

    // Verify that the local user object was NOT updated (should remain original)
    expect(userProvider.user!.name, 'Original Name');
    expect(userProvider.user!.surname, 'Original Surname');
    expect(userProvider.user!.number, '1234567890');
    expect(userProvider.user!.id, currentUserId);
  });
}
