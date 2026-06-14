import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dima_project/invoices_area/invoice_list/invoice_provider.dart';
import 'package:dima_project/models/invoice_model.dart';
import 'package:dima_project/models/user_model.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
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
  MockSpec<DocumentReference<Map<String, dynamic>>>(
      as: #MockDocumentReferenceMap),
  MockSpec<DocumentReference<Map<Object, Object?>>>(
      as: #MockDocumentReferenceObject),
  MockSpec<User>(),
  MockSpec<NavigatorObserver>()
])
import 'invoice_provider_test.mocks.dart';

void main() {
  late InvoiceListProvider invoiceProvider;
  late MockFirebaseFirestore mockFirestore;
  late MockFirebaseAuth mockAuth;
  late MockCollectionReference<Map<String, dynamic>> mockCollectionReference;
  late MockQuery mockQuery;
  late MockQuerySnapshot<Map<String, dynamic>> mockQuerySnapshot;
  late MockDocumentReferenceMap mockDocumentReference;
  late MockDocumentReferenceObject mockDocumentReferenceObject;
  late MockUser user;

  setUp(() {
    mockFirestore = MockFirebaseFirestore();
    mockAuth = MockFirebaseAuth();
    mockCollectionReference = MockCollectionReference<Map<String, dynamic>>();
    mockQuery = MockQuery();
    mockQuerySnapshot = MockQuerySnapshot<Map<String, dynamic>>();
    mockDocumentReference = MockDocumentReferenceMap();
    mockDocumentReferenceObject = MockDocumentReferenceObject();
    user = MockUser();

    // Setup the class that contains the function
    invoiceProvider =
        InvoiceListProvider(firestore: mockFirestore, auth: mockAuth);

    when(mockAuth.currentUser).thenReturn(user);

    when(mockFirestore.collection('invoices'))
        .thenReturn(mockCollectionReference);

    when(mockCollectionReference.doc(any)).thenReturn(mockDocumentReference);

    when(mockDocumentReference.update(any))
        .thenAnswer((_) async => mockDocumentReferenceObject);

    when(mockQuery.get()).thenAnswer((_) async => mockQuerySnapshot);
  });

  var invoiceDocPaid = {
    'authId': 'user123',
    'amount': 250.75,
    'issueDate': Timestamp.fromDate(DateTime(2023, 1, 1)),
    'dueDate': Timestamp.fromDate(DateTime(2023, 2, 1)),
    'payedDate': Timestamp.fromDate(DateTime(2023, 1, 15)),
    'status': 'Paid',
    'type': 1,
  };

  var invoiceDocPending = {
    "amount": 100,
    "authId": "0UmjqamoFsM6UTBFXToTE14X5ku1",
    "dueDate": Timestamp.fromDate(DateTime(2025, 3, 21, 0, 0, 0)),
    "issueDate": "2025-03-21T00:00:00+01:00",
    "payedDate": null,
    "status": "Pending",
    "type": 0
  };

  var invoiceDocOverdue = {
    "amount": 100,
    "authId": "0UmjqamoFsM6UTBFXToTE14X5ku1",
    "dueDate": Timestamp.fromDate(DateTime(2025, 3, 21, 0, 0, 0)),
    "issueDate": "2025-03-21T00:00:00+01:00",
    "payedDate": null,
    "status": "Overdue",
    "type": 0
  };
  var uid = "0UmjqamoFsM6UTBFXToTE14X5ku1";

  test(
      'fetchInvoices() should fetch invoices from Firestore and update the statud if overdued',
      () async {
    // Mock the user
    when(user.uid).thenReturn(uid);

    // Mock the query snapshot
    var mockDocSnapshot = MockQueryDocumentSnapshot();

    when(mockDocSnapshot.data()).thenReturnInOrder([
      invoiceDocPending,
      invoiceDocOverdue,
    ]);

    when(mockDocSnapshot.id).thenReturn("invoiceId");

    when(mockQuerySnapshot.docs).thenReturn([mockDocSnapshot]);

    when(mockCollectionReference.where("authId", isEqualTo: uid))
        .thenReturn(mockQuery);

    await invoiceProvider.fetchInvoices();

    // Verify that the invoices list is updated correctly
    expect(invoiceProvider.invoices.length, 1);
    expect(invoiceProvider.invoices[0].status, "Overdue");
  });

  test('fetchAllUsersInvoices(user) fetches all user invoices', () async {
    var mockUser = UserModel(
      balance: 0,
      email: 'test@example.com',
      id: 'user-id-123',
      authId: '0UmjqamoFsM6UTBFXToTE14X5ku1',
      plan: 'basic',
      planId: 'plan-123',
      number: '1234567890',
      name: 'John',
      surname: 'Doe',
      isUser: true,
      notificationsEnabled: true,
    );
    var userList = [mockUser];

    when(mockCollectionReference.where("status", isEqualTo: "Overdue"))
        .thenReturn(mockQuery);

    final mockQueryDoc = MockQueryDocumentSnapshot();

    when(mockQuerySnapshot.docs).thenReturn([mockQueryDoc]);

    when(mockQueryDoc.data()).thenReturn(invoiceDocOverdue);

    final result = await invoiceProvider.fetchAllUsersInvoices(userList);

    // Assert that the result map contains the expected count
    expect(result, containsPair(mockUser.authId, 1));
  });

  test(
      '_updateStatus error should catch exception when updating invoice status fails',
      () async {
    when(user.uid).thenReturn(uid);

    // Mock the query snapshot
    var mockDocSnapshot = MockQueryDocumentSnapshot();

    when(mockDocSnapshot.data()).thenReturn(invoiceDocPending);

    when(mockDocSnapshot.id).thenReturn("invoiceId");

    when(mockQuerySnapshot.docs).thenReturn([mockDocSnapshot]);

    when(mockCollectionReference.where("authId", isEqualTo: uid))
        .thenReturn(mockQuery);

// When update is called, throw an exception to trigger catch
    when(mockDocumentReference.update(any))
        .thenThrow(Exception('Firestore failed'));

    await invoiceProvider.fetchInvoices();

    // Verify that the invoices list is updated correctly
    expect(invoiceProvider.invoices.length, 1);
    expect(invoiceProvider.invoices[0].status, "Pending");

    await invoiceProvider.fetchInvoices();
  });

  test('fetchIncoices returns empty list when no user is found', () async {
    when(mockAuth.currentUser).thenReturn(null);

    await invoiceProvider.fetchInvoices();

    // Verify that the tickets were not fetched since user is not found
    expect(invoiceProvider.invoices.length, 0);
    expect(invoiceProvider.invoicesHistory.length, 0);
  });

  test('fetchInvoices() should handle firebase exceptions', () async {
    // Mock the user
    when(user.uid).thenReturn(uid);

    // Simulate an exception when fetching data
    when(mockCollectionReference.where("authId", isEqualTo: uid))
        .thenThrow(FirebaseException(
      plugin: 'firebase_firestore',
      message: 'An error occurred',
    ));

    // Call the method
    await invoiceProvider.fetchInvoices();

    // Verify that the invoices list remains empty
    expect(invoiceProvider.invoices.length, 0);
    expect(invoiceProvider.invoicesHistory.length, 0);
  });

  test(
      'fetchAllUsersInvoices(user) handles exception when Firestore throws an error',
      () async {
    var userList = <UserModel>[];

    when(mockCollectionReference.where("status", isEqualTo: "Overdue"))
        .thenThrow(FirebaseException(
      plugin: 'firebase_firestore',
      message: 'An error occurred',
    ));

    final result = await invoiceProvider.fetchAllUsersInvoices(userList);

    // Expect that result is an empty map
    expect(result, isEmpty);
  });

  test('setInvoiceForTest() should set the invoice for testing', () {
    var invoice = Invoice(
      id: 'testId',
      amount: 100,
      authId: 'testAuthId',
      dueDate: Timestamp.fromDate(DateTime(2025, 3, 21, 0, 0, 0)),
      issueDate: Timestamp.fromDate(DateTime(2025, 3, 21, 0, 0, 0)),
      payedDate: null,
      status: 'Pending',
      type: 0,
    );

    invoiceProvider.setInvoicesForTest([invoice], [invoice]);

    expect(invoiceProvider.invoices, [invoice]);
    expect(invoiceProvider.invoicesHistory, [invoice]);
  });

  test('Invoice.fromFirestore creates an Invoice from valid data', () {
    final invoice = Invoice.fromFirestore(invoiceDocPaid, 'invoice123');

    expect(invoice.id, 'invoice123');
    expect(invoice.authId, 'user123');
    expect(invoice.amount, 250);
    expect(invoice.issueDate.toDate(), DateTime(2023, 1, 1));
    expect(invoice.dueDate.toDate(), DateTime(2023, 2, 1));
    expect(invoice.payedDate?.toDate(), DateTime(2023, 1, 15));
    expect(invoice.status, 'Paid');
    expect(invoice.type, 1);
  });

  test('Invoice.fromFirestore handles missing fields', () {
    final Map<String, dynamic> mockData =
        {}; // Empty map to test default handling

    final invoice = Invoice.fromFirestore(mockData, 'invoice456');

    expect(invoice.id, 'invoice456');
    expect(invoice.authId, 'Unknown');
    expect(invoice.amount, 0);
    expect(invoice.issueDate, isA<Timestamp>());
    expect(invoice.dueDate, isA<Timestamp>());
    expect(invoice.payedDate, null);
    expect(invoice.status, 'Invalid');
    expect(invoice.type, 0);
  });
}
