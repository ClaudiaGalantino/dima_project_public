import 'dart:convert';
import 'package:dima_project/operator/map_manager/map_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test('getCoordinatesFromCity fetches and saves correctly', () async {
    // Arrange
    final firestore = FakeFirebaseFirestore();

    // Create mock client
    final mockClient = MockClient((request) async {
      expect(request.url.toString(),
          contains('https://nominatim.openstreetmap.org'));
      return http.Response(
          jsonEncode([
            {'lat': '41.8933203', 'lon': '12.4829321'} // Match actual values
          ]),
          200);
    });

    // Pass the mock client to the MapProvider
    final mapProvider =
        MapProvider(firestore: firestore, httpClient: mockClient);

    await mapProvider.getCoordinatesFromCity('Rome');

    final snapshot = await firestore.collection('locations').get();
    expect(snapshot.docs.length, 1);
    expect(snapshot.docs.first['city'], 'Rome');
    expect(snapshot.docs.first['latitude'], 41.8933203);
    expect(snapshot.docs.first['longitude'], 12.4829321);
  });

  test('getCoordinatesFromCity handles error correctly', () async {
    // Arrange
    final firestore = FakeFirebaseFirestore();

    // Create mock client that returns an error
    final mockClient = MockClient((request) async {
      return http.Response('Not Found', 404);
    });

    // Pass the mock client to the MapProvider
    final mapProvider =
        MapProvider(firestore: firestore, httpClient: mockClient);

    await mapProvider.getCoordinatesFromCity('InvalidCity');

    final snapshot = await firestore.collection('locations').get();
    expect(snapshot.docs.length, 0); // No documents should be saved
  });

  test('getCoordinates handles firestore error', () async {
    // Arrange
    final firestore = FakeFirebaseFirestore();

    // Create a MapProvider with the fake Firestore instance
    final mapProvider =
        MapProvider(firestore: firestore, httpClient: http.Client());

    // Simulate an error in Firestore by throwing an exception
    firestore
        .collection('locations')
        .add({'latitude': null, 'longitude': null});

    // Act
    await mapProvider.fetchCoordinates();

    // Assert
    expect(
        mapProvider.coordinates.length, 0); // No coordinates should be fetched
  });
  test('getCoordinates handles empty response', () async {
    // Arrange
    final firestore = FakeFirebaseFirestore();

    // Create mock client that returns an empty response
    final mockClient = MockClient((request) async {
      return http.Response('[]', 200);
    });

    // Pass the mock client to the MapProvider
    final mapProvider =
        MapProvider(firestore: firestore, httpClient: mockClient);

    await mapProvider.getCoordinatesFromCity('EmptyCity');

    final snapshot = await firestore.collection('locations').get();
    expect(snapshot.docs.length, 0); // No documents should be saved
  });
  test('getCoordinatesFromCity handles errors properly', () async {
    // Arrange
    final firestore = FakeFirebaseFirestore();

    // Create a mock client that throws an exception
    final mockClient = MockClient((request) async {
      // Throw exception to simulate network error
      throw Exception('Network error');
    });

    // Pass the mock client to the MapProvider
    final mapProvider =
        MapProvider(firestore: firestore, httpClient: mockClient);

    // Start by checking that isLoading is false
    expect(mapProvider.isLoading, false);

    // Act - Call the method which will trigger our mock error
    await mapProvider.getCoordinatesFromCity('Rome');

    // Assert
    // Verify that isLoading was reset to false after error
    expect(mapProvider.isLoading, false);

    // Verify that no data was added to Firestore
    final snapshot = await firestore.collection('locations').get();
    expect(snapshot.docs.isEmpty, true);

    // Verify coordinates list is empty
    expect(mapProvider.coordinates.isEmpty, true);
    expect(mapProvider.coordinatesModels.isEmpty, true);
  });
}
