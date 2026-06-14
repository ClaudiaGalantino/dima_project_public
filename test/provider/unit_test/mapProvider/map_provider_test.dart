import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dima_project/models/coordinates_model.dart';
import 'package:dima_project/models/user_model.dart';
import 'package:dima_project/operator/map_manager/map_provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

//Generate mocks
@GenerateNiceMocks([
  MockSpec<FirebaseFirestore>(),
  MockSpec<CollectionReference>(),
  MockSpec<QuerySnapshot>(),
  MockSpec<Query<Map<String, dynamic>>>(),
  MockSpec<QueryDocumentSnapshot<Map<String, dynamic>>>(),
  MockSpec<DocumentReference<UserModel>>(),
  MockSpec<DocumentReference<Map<String, dynamic>>>(
    as: #MockDocRef,
  ),
  MockSpec<User>(),
])
import 'map_provider_test.mocks.dart';

//getCoordinatesFromCity is an integration test, so it is not included in this test file

void main() {
  late MapProvider mapProvider;
  late MockFirebaseFirestore mockFirestore;
  late MockCollectionReference<Map<String, dynamic>> mockCollectionReference;
  late MockQuery mockQuery;
  late MockQuerySnapshot<Map<String, dynamic>> mockQuerySnapshot;

  setUp(() {
    mockFirestore = MockFirebaseFirestore();
    mockCollectionReference = MockCollectionReference<Map<String, dynamic>>();
    mockQuery = MockQuery();
    mockQuerySnapshot = MockQuerySnapshot<Map<String, dynamic>>();

    // Setup the class that contains the function
    mapProvider = MapProvider(firestore: mockFirestore);

    when(mockFirestore.collection('locations'))
        .thenReturn(mockCollectionReference);

    when(mockCollectionReference.get())
        .thenAnswer((_) async => mockQuerySnapshot);

    when(mockQuery.get()).thenAnswer((_) async => mockQuerySnapshot);
  });

  test('saveCoordinates(city, lat, long)', () async {
    final docId = '12345';
    final mockDocRef = MockDocRef();

    // Mock the doc method on the collection reference
    final coordinatesModel = CoordinatesModel(
        city: 'Rome',
        latitude: 0.0,
        longitude: 0.0,
        id: docId,
        timestamp: Timestamp.fromDate(DateTime(2025, 4, 7, 9, 45, 27)));

    // Mock the delete method on the document reference
    when(mockCollectionReference.add(any)).thenAnswer((_) async => mockDocRef);

    mapProvider.coordinatesModels = [coordinatesModel];

    // Call the method on the provider
    await mapProvider.saveCoordinates('Rome', 0.0, 0.0);
    expect(mapProvider.coordinatesModels.length, 1);
    expect(mapProvider.coordinatesModels[0].city, 'Rome');
  });

  test('saveCoordinates() handles firestore errors', () async {
    // Mock the Firestore instance to throw an error
    when(mockCollectionReference.add(any))
        .thenThrow(Exception('Firestore error'));

    // Call the method on the provider
    await mapProvider.saveCoordinates('Rome', 0.0, 0.0);

    expect(mapProvider.coordinatesModels.isEmpty, true);
  });

  test('removeCoordinates(docId)', () async {
    final docId = '12345';

    // Create a mock document reference
    final mockDocRef = MockDocRef();

    // Mock the doc method on the collection reference
    when(mockCollectionReference.doc(docId)).thenReturn(mockDocRef);

    // Mock the delete method on the document reference
    when(mockDocRef.delete()).thenAnswer((_) async => {});

    final coordinatesModel = CoordinatesModel(
        city: 'Rome',
        latitude: 0.0,
        longitude: 0.0,
        id: docId,
        timestamp: Timestamp.fromDate(DateTime(2025, 4, 7, 9, 45, 27)));

    mapProvider.coordinatesModels = [coordinatesModel];

    // Call the method on the provider
    await mapProvider.removeCoordinates(docId);

    expect(mapProvider.coordinatesModels.isEmpty, true);
  });

  test('removeCoordinates() handles firestore errors', () async {
    final docId = '12345';

    // Create a mock document reference
    final mockDocRef = MockDocRef();

    // Mock the doc method on the collection reference
    when(mockCollectionReference.doc(docId)).thenReturn(mockDocRef);

    // Mock the delete method on the document reference
    when(mockDocRef.delete()).thenThrow(Exception('Firestore error'));

    final coordinatesModel = CoordinatesModel(
        city: 'Rome',
        latitude: 0.0,
        longitude: 0.0,
        id: docId,
        timestamp: Timestamp.fromDate(DateTime(2025, 4, 7, 9, 45, 27)));

    mapProvider.coordinatesModels = [coordinatesModel];

    await mapProvider.removeCoordinates(docId);

    expect(mapProvider.coordinatesModels.isEmpty, false);
  });

  test('fetchCoordinates() fetches coordinates from Firestore', () async {
    // Mock the Firestore instance to return the mock collection reference
    when(mockCollectionReference.get())
        .thenAnswer((_) async => mockQuerySnapshot);

    // Mock the documents in the query snapshot
    final mockDoc = MockQueryDocumentSnapshot();
    when(mockDoc.data()).thenReturn({
      'city': 'Rome',
      'latitude': 41.9028,
      'longitude': 12.4964,
      'timestamp': Timestamp.fromDate(DateTime(2025, 4, 7, 9, 45, 27))
    });

    when(mockQuerySnapshot.docs).thenReturn([mockDoc]);

    // Call the method on the provider
    await mapProvider.fetchCoordinates();

    expect(mapProvider.coordinatesModels.length, 1);
    expect(mapProvider.coordinatesModels[0].city, 'Rome');
  });

  test('fetchCoordinates() handles firestore errors', () async {
    // Mock the Firestore instance to throw an error
    when(mockCollectionReference.get()).thenThrow(Exception('Firestore error'));

    // Call the method on the provider
    await mapProvider.fetchCoordinates();

    expect(mapProvider.coordinatesModels.isEmpty, true);
  });

  test('doesCityExist() returns true if city exists', () {
    mapProvider.coordinatesModels = [
      CoordinatesModel(
          city: 'Rome',
          latitude: 0.0,
          longitude: 0.0,
          id: '1',
          timestamp: Timestamp.fromDate(DateTime(2025, 4, 7, 9, 45, 27)))
    ];

    final exists = mapProvider.doesCityExist('Rome');
    expect(exists, true);
  });

  test('doesCityExist() returns false if city does not exist', () {
    mapProvider.coordinatesModels = [];

    final exists = mapProvider.doesCityExist('Milan');
    expect(exists, false);
  });

  test('capitalizeFirst() should capitalize the first letter of each word', () {
    final result = mapProvider.capitalizeFirst('hello world');
    expect(result, 'Hello World');
  });

  test('capitalizeFirst() should handle empty string', () {
    final result = mapProvider.capitalizeFirst('');
    expect(result, '');
  });

  group('isCityInList', () {
    test('returns true for Italian cities', () {
      // Test some known Italian cities
      expect(mapProvider.isCityInList('Roma'), true);
      expect(mapProvider.isCityInList('New York'), false);
    });

    test('handles case insensitivity correctly', () {
      // Test with different capitalizations
      expect(mapProvider.isCityInList('roma'), true);
      expect(mapProvider.isCityInList('MILANO'), true);
      expect(mapProvider.isCityInList('NaPoLi'), true);
    });

    test('returns false for empty string', () {
      expect(mapProvider.isCityInList(''), false);
    });
  });
}
