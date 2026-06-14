import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dima_project/models/ticket_model.dart';
import 'package:dima_project/operator/task_manager/task_provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

//Generate mocks
@GenerateNiceMocks([
  MockSpec<FirebaseFirestore>(),
  MockSpec<CollectionReference>(),
  MockSpec<QuerySnapshot>(),
  MockSpec<QueryDocumentSnapshot<Map<String, dynamic>>>(),
  MockSpec<User>(),
])
import 'task_provider_test.mocks.dart';

void main() {
  late TaskProvider taskProvider;
  late MockFirebaseFirestore mockFirestore;
  late MockCollectionReference<Map<String, dynamic>> mockCollectionReference;
  late MockQuerySnapshot<Map<String, dynamic>> mockQuerySnapshot;

  setUp(() {
    mockFirestore = MockFirebaseFirestore();
    mockCollectionReference = MockCollectionReference<Map<String, dynamic>>();
    mockQuerySnapshot = MockQuerySnapshot<Map<String, dynamic>>();

    taskProvider = TaskProvider(firestore: mockFirestore);

    when(mockFirestore.collection('tickets'))
        .thenReturn(mockCollectionReference);

    when(mockCollectionReference.get())
        .thenAnswer((_) async => mockQuerySnapshot);
  });

  test('fetchTicket() fetches tickets of all users', () async {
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

    final mockQueryDoc = MockQueryDocumentSnapshot();

    when(mockQuerySnapshot.docs).thenReturn([mockQueryDoc]);

    when(mockQueryDoc.data()).thenReturn(ticketDoc);

    await taskProvider.fetchTicket();

    expect(taskProvider.tickets.length, 1);
  });

  test('fetchTickets() handles firebase exceptions', () async {
    when(mockCollectionReference.get()).thenThrow(Exception('Firebase error'));

    await taskProvider.fetchTicket();

    expect(taskProvider.tickets.length, 0);
  });

  test('getTicketById(id) correctly returns the ticket with the given id',
      () async {
    var uid = 'UlDDR9AyHBR8p8A9D9DpVM4ghUt1';
    taskProvider.tickets = [
      Ticket(
        id: uid,
        authId: uid,
        createdAt: Timestamp.fromDate(DateTime(2025, 4, 7, 9, 45, 27)),
        description: 'Buongiorno, sto riscontrando un problema',
        newMessageNotification: true,
        operNote:
            'Grazie per la segnalazione, stiamo effettuando le verifiche tecniche. Ti aggiorniamo quanto prima.',
        operNoteDate: Timestamp.fromDate(DateTime(2025, 4, 7, 10, 22, 49)),
        status: 'In Progress',
        title: 'Connessione instabile',
      ),
    ];
    var ticket = taskProvider.getTicketById(uid);

    expect(ticket?.id, 'UlDDR9AyHBR8p8A9D9DpVM4ghUt1');
  });
}
