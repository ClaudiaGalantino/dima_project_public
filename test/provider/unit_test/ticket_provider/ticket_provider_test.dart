import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dima_project/models/ticket_model.dart';
import 'package:dima_project/models/user_model.dart';
import 'package:dima_project/tickets/tickets_list/tickets_provider.dart';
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
  MockSpec<Query<Map<String, dynamic>>>(),
  MockSpec<QueryDocumentSnapshot<Map<String, dynamic>>>(),
  MockSpec<DocumentReference<UserModel>>(),
  MockSpec<User>(),
])
import 'ticket_provider_test.mocks.dart';

void main() {
  late TicketProvider ticketProvider;
  late MockFirebaseFirestore mockFirestore;
  late MockFirebaseAuth mockAuth;
  late MockCollectionReference<Map<String, dynamic>> mockCollectionReference;
  late MockQuery mockQuery;
  late MockQuerySnapshot<Map<String, dynamic>> mockQuerySnapshot;
  late MockUser user;

  setUp(() {
    mockFirestore = MockFirebaseFirestore();
    mockAuth = MockFirebaseAuth();
    mockCollectionReference = MockCollectionReference<Map<String, dynamic>>();
    mockQuery = MockQuery();
    mockQuerySnapshot = MockQuerySnapshot<Map<String, dynamic>>();
    user = MockUser();

    // Setup the class that contains the function
    ticketProvider = TicketProvider(firestore: mockFirestore, auth: mockAuth);

    when(mockFirestore.collection('tickets'))
        .thenReturn(mockCollectionReference);

    when(mockQuery.get()).thenAnswer((_) async => mockQuerySnapshot);
  });

  var ticketDoc = {
    'authId': 'UlDDR9AyHBR8p8A9D9DpVM4ghUt1',
    'createdAt': Timestamp.fromDate(DateTime(2025, 4, 7, 9, 45, 27)),
    'description': 'Buongiorno, sto riscontrando un problema',
    'newMessageNotification': true,
    'operNote':
        'Grazie per la segnalazione, stiamo effettuando le verifiche tecniche. Ti aggiorniamo quanto prima.',
    'operNoteDate': Timestamp.fromDate(DateTime(2025, 4, 7, 10, 22, 49)),
    'status': 'In Progress',
    'title': 'Connessione instabile',
  };

  test(
      'fetchTicket fetches tickets from Firestore and separate them into active and closed',
      () async {
    // Mock the Firestore instance to return the mock collection reference
    var uid = 'UlDDR9AyHBR8p8A9D9DpVM4ghUt1';

    when(mockAuth.currentUser).thenReturn(user);

    when(user.uid).thenReturn(uid);

    when(mockCollectionReference.where("authId", isEqualTo: uid))
        .thenReturn(mockQuery);

    final mockQueryDoc = MockQueryDocumentSnapshot();

    when(mockQuerySnapshot.docs).thenReturn([mockQueryDoc]);

    when(mockQueryDoc.data()).thenReturn(ticketDoc);

    await ticketProvider.fetchTicket();

    // Verify that the tickets were fetched and separated correctly
    expect(ticketProvider.tickets.length, 1);
    expect(ticketProvider.ticketsHistory.length, 0);
  });

  test('fetchTicket returns empty list when no user is found', () async {
    when(mockAuth.currentUser).thenReturn(null);

    await ticketProvider.fetchTicket();

    // Verify that the tickets were not fetched since user is not found
    expect(ticketProvider.tickets.length, 0);
    expect(ticketProvider.ticketsHistory.length, 0);
  });

  test('fetchAllUsersTickets(user) fetches all users tickets', () async {
    // Mock the Firestore instance to return the mock collection reference

    var mockUser = UserModel(
      balance: 0,
      email: 'test@example.com',
      id: 'user-id-123',
      authId: 'UlDDR9AyHBR8p8A9D9DpVM4ghUt1',
      plan: 'basic',
      planId: 'plan-123',
      number: '1234567890',
      name: 'John',
      surname: 'Doe',
      isUser: true,
      notificationsEnabled: true,
    );
    var userList = [mockUser];

    when(mockCollectionReference.where("status", isEqualTo: "Pending"))
        .thenReturn(mockQuery);

    final mockQueryDoc = MockQueryDocumentSnapshot();

    when(mockQuerySnapshot.docs).thenReturn([mockQueryDoc]);

    when(mockQueryDoc.data()).thenReturn(ticketDoc);

    final result = await ticketProvider.fetchAllUsersTickets(userList);

// Assert that the result map contains the expected count
    expect(result, containsPair(mockUser.authId, 1));
  });

  test('fetchTicket handles exception when Firestore throws an error',
      () async {
    var uid = 'UlDDR9AyHBR8p8A9D9DpVM4ghUt1';

    when(mockAuth.currentUser).thenReturn(user);
    when(user.uid).thenReturn(uid);
    when(mockCollectionReference.where("authId", isEqualTo: uid))
        .thenThrow(FirebaseException(
      plugin: 'firebase_firestore',
      message: 'An error occurred',
    ));

    await ticketProvider.fetchTicket();

    // Verify that no tickets are fetched when an exception occurs
    expect(ticketProvider.tickets.length, 0);
    expect(ticketProvider.ticketsHistory.length, 0);
  });

  test('fetchAllUsersTickets handles exception when Firestore throws an error',
      () async {
    var userList = <UserModel>[];

    when(mockCollectionReference.where("status", isEqualTo: "Pending"))
        .thenThrow(FirebaseException(
      plugin: 'firebase_firestore',
      message: 'An error occurred',
    ));

    final result = await ticketProvider.fetchAllUsersTickets(userList);

    // Expect that result is an empty map
    expect(result, isEmpty);
  });

  test('setTicketsForTest() should set the invoice for testing', () {
    var ticket = Ticket(
      id: 'testId',
      authId: 'testAuthId',
      createdAt: Timestamp.fromDate(DateTime(2025, 3, 21, 0, 0, 0)),
      description: 'Test description',
      newMessageNotification: true,
      operNote: 'Test oper note',
      operNoteDate: Timestamp.fromDate(DateTime(2025, 3, 21, 0, 0, 0)),
      status: 'Pending',
      title: 'Test title',
    );

    ticketProvider.setTicketsForTest(open: [ticket], history: [ticket]);

    expect(ticketProvider.tickets, [ticket]);
    expect(ticketProvider.ticketsHistory, [ticket]);
  });
}
