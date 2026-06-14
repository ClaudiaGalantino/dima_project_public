import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dima_project/upgrade/confirm_upgrade/confirm_upgrade_provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'confirm_update_provider_test.mocks.dart';

@GenerateNiceMocks([
  MockSpec<FirebaseFirestore>(),
  MockSpec<FirebaseAuth>(),
  MockSpec<CollectionReference>(),
  MockSpec<QuerySnapshot>(),
  MockSpec<Query>(),
  MockSpec<QueryDocumentSnapshot>(),
  MockSpec<DocumentReference<Map<String, dynamic>>>(as: #MockDocRef),
  MockSpec<User>(),
])
void main() {
  late ConfirmUpgradeProvider confirmUpgradeProvider;
  late MockFirebaseFirestore mockFirestore;
  late MockFirebaseAuth mockAuth;
  late MockCollectionReference<Map<String, dynamic>> mockPlansCollection;
  late MockCollectionReference<Map<String, dynamic>> mockUsersCollection;
  late MockQuery<Map<String, dynamic>> mockPlansQuery;
  late MockQuery<Map<String, dynamic>> mockUsersQuery;
  late MockQuerySnapshot<Map<String, dynamic>> mockPlansQuerySnapshot;
  late MockQuerySnapshot<Map<String, dynamic>> mockUsersQuerySnapshot;
  late MockQueryDocumentSnapshot<Map<String, dynamic>> mockPlanDocSnapshot;
  late MockQueryDocumentSnapshot<Map<String, dynamic>> mockUserDocSnapshot;
  late MockDocRef mockDocRef;
  late MockUser mockUser;

  setUp(() {
    mockFirestore = MockFirebaseFirestore();
    mockAuth = MockFirebaseAuth();
    mockPlansCollection = MockCollectionReference<Map<String, dynamic>>();
    mockUsersCollection = MockCollectionReference<Map<String, dynamic>>();
    mockPlansQuery = MockQuery();
    mockUsersQuery = MockQuery();
    mockPlansQuerySnapshot = MockQuerySnapshot<Map<String, dynamic>>();
    mockUsersQuerySnapshot = MockQuerySnapshot<Map<String, dynamic>>();
    mockPlanDocSnapshot = MockQueryDocumentSnapshot();
    mockUserDocSnapshot = MockQueryDocumentSnapshot();
    mockDocRef = MockDocRef();
    mockUser = MockUser();

    confirmUpgradeProvider = ConfirmUpgradeProvider(
      firestore: mockFirestore,
      auth: mockAuth,
    );

    when(mockAuth.currentUser).thenReturn(mockUser);
    when(mockUser.uid).thenReturn('mockUserId');

    // Normal (success) setup
    when(mockFirestore.collection('plans')).thenReturn(mockPlansCollection);
    when(mockPlansCollection.where('name', isEqualTo: 'Basic Plan'))
        .thenReturn(mockPlansQuery);
    when(mockPlansQuery.get()).thenAnswer((_) async => mockPlansQuerySnapshot);

    when(mockPlansQuerySnapshot.docs).thenReturn([mockPlanDocSnapshot]);
    when(mockPlanDocSnapshot.id).thenReturn('planDocId');

    when(mockFirestore.collection('users')).thenReturn(mockUsersCollection);
    when(mockUsersCollection.where('authId', isEqualTo: 'mockUserId'))
        .thenReturn(mockUsersQuery);
    when(mockUsersQuery.get()).thenAnswer((_) async => mockUsersQuerySnapshot);

    when(mockUsersQuerySnapshot.docs).thenReturn([mockUserDocSnapshot]);
    when(mockUserDocSnapshot.id).thenReturn('userDocId');

    when(mockUsersCollection.doc('userDocId')).thenReturn(mockDocRef);
    when(mockDocRef.update(any)).thenAnswer((_) async => null);
  });

  test('sendPlanChangeRequest updates user with correct plan information',
      () async {
    await confirmUpgradeProvider.sendPlanChangeRequest('Basic Plan');

    expect(confirmUpgradeProvider.idPlans, 'planDocId');

    verify(mockDocRef.update({'planId': 'planDocId'})).called(1);
    verify(mockDocRef.update({'plan': 'Basic Plan'})).called(1);
  });

  test('sendPlanChangesRequest(plan) when no user is found', () async {
    when(mockAuth.currentUser).thenReturn(null);

    await confirmUpgradeProvider.sendPlanChangeRequest('Basic Plan');

    // Since no user is found, no update should be attempted
    verifyNever(mockDocRef.update(any));
  });

  test('sendPlanChangeRequest catches error when updating user fails',
      () async {
    // Normal fetching of plan
    when(mockPlansQuery.get()).thenAnswer((_) async => mockPlansQuerySnapshot);
    when(mockPlansQuerySnapshot.docs).thenReturn([mockPlanDocSnapshot]);
    when(mockPlanDocSnapshot.id).thenReturn('planDocId');

    // Simulate Firestore throwing an error when fetching user
    when(mockUsersQuery.get()).thenThrow(Exception('Failed to fetch user'));

    await confirmUpgradeProvider.sendPlanChangeRequest('Basic Plan');

    // Plan fetching succeeded, so idPlans should be set
    expect(confirmUpgradeProvider.idPlans, 'planDocId');

    // But no update should happen because fetching users failed
    verifyNever(mockDocRef.update(any));
  });
}
