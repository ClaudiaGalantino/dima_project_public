import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dima_project/home/home_provider.dart';
import 'package:dima_project/models/phone_plan_model.dart';
import 'package:dima_project/models/user_model.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

//Generate mocks
@GenerateNiceMocks([
  MockSpec<FirebaseFirestore>(),
  MockSpec<CollectionReference>(), // .collection
  MockSpec<QuerySnapshot>(), // .get
  MockSpec<Query<Map<String, dynamic>>>(), //.where
  MockSpec<QueryDocumentSnapshot<Map<String, dynamic>>>(), // .docs
  MockSpec<DocumentReference>(), // .doc
  MockSpec<User>(),
])
import 'home_provider_test.mocks.dart';

void main() {
  late HomeProvider homeProvider;
  late MockFirebaseFirestore mockFirestore;
  late MockCollectionReference<Map<String, dynamic>> mockCollectionReference;
  late MockQuery mockQuery;
  late MockQuerySnapshot<Map<String, dynamic>> mockQuerySnapshot;
  late MockDocumentReference<Map<String, dynamic>> mockDocumentReference;

  setUp(() {
    mockFirestore = MockFirebaseFirestore();
    mockCollectionReference = MockCollectionReference<Map<String, dynamic>>();
    mockQuery = MockQuery();
    mockQuerySnapshot = MockQuerySnapshot<Map<String, dynamic>>();
    mockDocumentReference = MockDocumentReference<Map<String, dynamic>>();

    homeProvider = HomeProvider(firestore: mockFirestore);

    var uid = 'UlDDR9AyHBR8p8A9D9DpVM4ghUt1';

    // Separate mocks for 'users' and 'plans'
    final mockUsersCollection = MockCollectionReference<Map<String, dynamic>>();
    final mockPlansCollection = MockCollectionReference<Map<String, dynamic>>();

    // Mock 'users' collection with a where() query
    when(mockFirestore.collection('users')).thenReturn(mockUsersCollection);
    when(mockUsersCollection.where('authId', isEqualTo: uid))
        .thenReturn(mockQuery);
    when(mockQuery.get()).thenAnswer((_) async => mockQuerySnapshot);

    // Mock 'plans' collection (the .doc().get() path is mocked in the test itself)
    when(mockFirestore.collection('plans')).thenReturn(mockPlansCollection);
  });

  var userDoc = {
    'authId': 'UlDDR9AyHBR8p8A9D9DpVM4ghUt1',
    'createdAt': Timestamp.fromDate(DateTime(2025, 4, 7, 9, 45, 27)),
    'email': 'user@example.com',
    'plan': 'Base',
    'planId': 'planId',
    'balance': 100,
    'number': '1234567890',
    'name': 'Test',
    'surname': 'User',
    'isUser': true,
    'notificationsEnabled': true,
  };

  var planDoc = {
    'planId': 'planId',
    'name': 'Base',
    'minutes': 100,
    'sms': 100,
    'gb': 10000,
    'price': 40,
  };

  test('fetchUserData(userId)', () async {
    // Mock the user document snapshot
    final mockQueryDoc = MockQueryDocumentSnapshot();
    when(mockQueryDoc.data()).thenReturn(userDoc);
    when(mockQueryDoc.id).thenReturn('UlDDR9AyHBR8p8A9D9DpVM4ghUt1');
    when(mockQueryDoc.exists).thenReturn(true);

    // Mock the query snapshot to return the user document
    when(mockQuerySnapshot.docs).thenReturn([mockQueryDoc]);

    // Mock the 'plans' collection and document fetch
    final mockPlansCollection = MockCollectionReference<Map<String, dynamic>>();
    final mockPlanDocRef = MockDocumentReference<Map<String, dynamic>>();
    final mockPlanSnapshot = MockQueryDocumentSnapshot();

    when(mockPlanSnapshot.data()).thenReturn(planDoc);
    when(mockPlanSnapshot.id).thenReturn('planId');
    when(mockPlanSnapshot.exists).thenReturn(true);

    when(mockFirestore.collection('plans')).thenReturn(mockPlansCollection);
    when(mockPlansCollection.doc('planId')).thenReturn(mockPlanDocRef);
    when(mockPlanDocRef.get()).thenAnswer((_) async => mockPlanSnapshot);

    // Now run the function
    await homeProvider.fetchUserData('UlDDR9AyHBR8p8A9D9DpVM4ghUt1');

    // Validate
    expect(homeProvider.user?.authId, 'UlDDR9AyHBR8p8A9D9DpVM4ghUt1');
    expect(homeProvider.plan?.name, 'Base');
  });

  test('fetchUserData(userId) with no user found', () async {
    // Mock the query snapshot to return an empty list
    when(mockQuerySnapshot.docs).thenReturn([]);

    // Now run the function
    await homeProvider.fetchUserData('UlDDR9AyHBR8p8A9D9DpVM4ghUt1');

    // Validate
    expect(homeProvider.user, null);
    expect(homeProvider.plan, null);
  });

  test('fetchUserData(userId) hadles error', () async {
    when(mockQuery.get()).thenThrow(Exception('Firestore error'));

    await homeProvider.fetchUserData('UlDDR9AyHBR8p8A9D9DpVM4ghUt1');

    expect(homeProvider.user, null);
    expect(homeProvider.plan, null);
  });

  test('setUserForTest() sets user and plan for testing', () {
    var user = UserModel(
      balance: 50,
      email: 'test@example.com',
      id: 'user123',
      authId: 'auth123',
      plan: 'Base',
      planId: 'plan123',
      number: '1234567890',
      name: 'John',
      surname: 'Doe',
      isUser: true,
      notificationsEnabled: true,
    );

    var phonePlan = PhonePlan(
      planId: 'planId',
      name: 'Base',
      minutes: 100,
      sms: 100,
      gb: 10000,
      price: 40,
    );

    homeProvider.setUserForTest(
      user: user,
      plan: phonePlan,
    );

    expect(homeProvider.user?.balance, 50);
  });

  test('updateUserNotificationEnabled() updates user notification setting',
      () async {
    when(mockFirestore.collection('users')).thenReturn(mockCollectionReference);
    when(mockCollectionReference.doc('user123'))
        .thenReturn(mockDocumentReference);
    when(mockDocumentReference.update({'notificationsEnabled': true}))
        .thenAnswer((_) async => Future.value());

    // Create a test user with notifications disabled
    var userFalse = UserModel(
      balance: 50,
      email: 'test@example.com',
      id: 'user123',
      authId: 'auth123',
      plan: 'Base',
      planId: 'plan123',
      number: '1234567890',
      name: 'John',
      surname: 'Doe',
      isUser: true,
      notificationsEnabled: false,
    );

    homeProvider.user = userFalse;

    await homeProvider.updateUserNotificationEnabled(true);

    expect(homeProvider.user?.notificationsEnabled, true);

    verify(mockDocumentReference.update({
      'notificationsEnabled': true,
    })).called(1);
  });

  test('updateUserNotificationEnabled() handles error', () async {
    // Mock Firestore behavior to throw an error
    when(mockFirestore.collection('users')).thenReturn(mockCollectionReference);
    when(mockCollectionReference.doc('user123'))
        .thenReturn(mockDocumentReference);
    when(mockDocumentReference.update({'notificationsEnabled': true}))
        .thenThrow(Exception('Firestore error'));

    // Create a test user with notifications disabled
    var userFalse = UserModel(
      balance: 50,
      email: 'test@example.com',
      id: 'user123',
      authId: 'auth123',
      plan: 'Base',
      planId: 'plan123',
      number: '1234567890',
      name: 'John',
      surname: 'Doe',
      isUser: true,
      notificationsEnabled: false,
    );

    // Set the user in the provider
    homeProvider.user = userFalse;

    // Run the method (should catch the error internally)
    await homeProvider.updateUserNotificationEnabled(true);

    // Ensure the user's notificationsEnabled value didn't change
    expect(homeProvider.user?.notificationsEnabled, false);
  });
}
