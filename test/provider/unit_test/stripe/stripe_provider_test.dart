import 'package:dima_project/recharge/stripe_checkout_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';

import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

@GenerateNiceMocks([
  MockSpec<Dio>(),
  MockSpec<FirebaseFirestore>(),
  MockSpec<FirebaseAuth>(),
  MockSpec<CollectionReference>(),
  MockSpec<User>(),
])
import 'stripe_provider_test.mocks.dart';

void main() {
  late StripeCheckoutProvider provider;
  late MockDio mockDio;
  late MockFirebaseFirestore mockFirestore;
  late MockFirebaseAuth mockAuth;
  late MockCollectionReference<Map<String, dynamic>> mockCollectionReference;
  late MockUser mockUser;

  setUp(() {
    mockDio = MockDio();
    mockFirestore = MockFirebaseFirestore();
    mockAuth = MockFirebaseAuth();
    mockCollectionReference = MockCollectionReference();
    mockUser = MockUser();

    provider = StripeCheckoutProvider(
        dio: mockDio, firestore: mockFirestore, auth: mockAuth);
    provider.dio = mockDio;
    provider.firestore = mockFirestore;
    provider.auth = mockAuth;

    when(mockFirestore.collection('payments'))
        .thenReturn(mockCollectionReference);
    when(mockAuth.currentUser).thenReturn(mockUser);
    when(mockUser.uid).thenReturn('test-uid');
  });

  test('createCheckoutSession successfully sets checkoutUrl', () async {
    final fakeResponse = Response(
      data: {'url': 'https://stripe.com/checkout/session/test'},
      statusCode: 200,
      requestOptions: RequestOptions(path: ''),
    );

    when(mockDio.get(any, options: anyNamed('options')))
        .thenAnswer((_) async => fakeResponse);

    await provider.createCheckoutSession(100.0);

    expect(provider.checkoutUrl, 'https://stripe.com/checkout/session/test');
  });

  test('createCheckoutSession throws on Dio error', () async {
    when(mockDio.get(any, options: anyNamed('options'))).thenThrow(DioException(
      requestOptions: RequestOptions(path: ''),
      error: 'Failed request',
    ));

    expect(() => provider.createCheckoutSession(100.0), throwsException);
  });

  test('createCheckoutSession throws when response status code is not 200',
      () async {
    final fakeResponse = Response(
      data: {'message': 'Bad Request'},
      statusCode: 400, // Non-200 status code
      requestOptions: RequestOptions(path: ''),
    );

    when(mockDio.get(any, options: anyNamed('options')))
        .thenAnswer((_) async => fakeResponse);

    expect(() => provider.createCheckoutSession(100.0), throwsException);
  });

  test('createCheckoutSession throws when response data does not contain URL',
      () async {
    final fakeResponse = Response(
      data: {'status': 'success'}, // Missing 'url' field
      statusCode: 200,
      requestOptions: RequestOptions(path: ''),
    );

    when(mockDio.get(any, options: anyNamed('options')))
        .thenAnswer((_) async => fakeResponse);

    expect(() => provider.createCheckoutSession(100.0), throwsException);
  });

  test('createCheckoutSession throws when response data is not a Map',
      () async {
    final fakeResponse = Response(
      data: 'Invalid response format', // String instead of Map
      statusCode: 200,
      requestOptions: RequestOptions(path: ''),
    );

    when(mockDio.get(any, options: anyNamed('options')))
        .thenAnswer((_) async => fakeResponse);

    expect(() => provider.createCheckoutSession(100.0), throwsException);
  });
}
