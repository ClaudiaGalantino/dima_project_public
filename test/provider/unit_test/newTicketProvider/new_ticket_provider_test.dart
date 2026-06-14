import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dima_project/tickets/tickets_list/NewTicket/new_ticket_provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

//Generate mocks
@GenerateNiceMocks([
  MockSpec<FirebaseFirestore>(),
  MockSpec<FirebaseAuth>(),
  MockSpec<CollectionReference>(),
  MockSpec<QuerySnapshot>(),
  MockSpec<QueryDocumentSnapshot<Map<String, dynamic>>>(),
  MockSpec<DocumentReference<Map<String, dynamic>>>(
      as: #MockDocumentReferenceMap),
  MockSpec<User>(),
])
import 'new_ticket_provider_test.mocks.dart';

void main() {
  late NewTicketProvider newTicketProvider;
  late MockFirebaseFirestore mockFirestore;
  late MockFirebaseAuth mockFirebaseAuth;
  late MockCollectionReference<Map<String, dynamic>> mockCollectionReference;
  late MockDocumentReferenceMap mockDocumentReference;
  late MockUser mockUser;

  setUp(() {
    mockFirestore = MockFirebaseFirestore();
    mockFirebaseAuth = MockFirebaseAuth();
    mockCollectionReference = MockCollectionReference<Map<String, dynamic>>();
    mockDocumentReference = MockDocumentReferenceMap();
    mockUser = MockUser();

    // Setup the class that contains the function
    newTicketProvider =
        NewTicketProvider(firestore: mockFirestore, auth: mockFirebaseAuth);

    when(mockFirestore.collection('tickets'))
        .thenReturn(mockCollectionReference);

    when(mockCollectionReference.add(any))
        .thenAnswer((_) async => mockDocumentReference);

    when(mockFirebaseAuth.currentUser).thenReturn(mockUser);
  });

  test('sendTicket("option", "description") with valid data', () async {
    when(mockUser.uid).thenReturn('testUserId');

    var result = await newTicketProvider.sendTicket("option", "description");

    expect(result, true);
  });

  test(
      'sendTicket("option", "description") returns false when no user is found',
      () async {
    when(mockFirebaseAuth.currentUser).thenReturn(null);

    var result = await newTicketProvider.sendTicket("option", "description");
    expect(result, false);
  });

  test('sendTicket("option", "description") with exception', () async {
    when(mockUser.uid).thenReturn('testUserId');
    when(mockCollectionReference.add(any)).thenThrow(Exception("Error"));

    var result = await newTicketProvider.sendTicket("option", "description");

    expect(result, false);
  });
}
