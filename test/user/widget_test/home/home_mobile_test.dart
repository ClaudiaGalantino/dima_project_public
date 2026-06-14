import 'package:dima_project/home/basic_home_screen_widget.dart';
import 'package:dima_project/fault_map/fault_map_widget.dart';
import 'package:dima_project/operator/map_manager/map_provider.dart';
import 'package:dima_project/util/semi_cirle_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:provider/provider.dart';
import 'package:dima_project/home/balance_widget.dart';
import 'package:dima_project/home/home_widget.dart';
import 'package:dima_project/home/home_provider.dart';
import 'package:dima_project/models/phone_plan_model.dart';
import 'package:dima_project/models/user_model.dart';
import 'package:dima_project/operator/user_provider.dart';
import 'package:dima_project/util/screen_size_provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'home_test.mocks.dart';

void main() {
  group('Home Screen Layout Tests', () {
    late MockFirebaseFirestore firestore;
    late MockHomeProvider homeProvider;
    late MockScreenSizeProvider screenSizeProvider;
    late MockMapProvider coordinatesProvider;
    late MockUserProvider userProvider;
    late MockUser user;
    late MockFirebaseAuth auth;

    setUp(() {
      // Initialize mocks
      firestore = MockFirebaseFirestore();
      homeProvider = MockHomeProvider();
      screenSizeProvider = MockScreenSizeProvider();
      coordinatesProvider = MockMapProvider();
      userProvider = MockUserProvider();
      user = MockUser();
      auth = MockFirebaseAuth();

      // Set up test data
      final testUser = UserModel(
        id: '1',
        name: 'Test',
        surname: 'User',
        number: '1234567890',
        email: 'test@example.com',
        notificationsEnabled: true,
        plan: 'planId',
        planId: 'planId',
        balance: 10,
        authId: '',
        isUser: true,
      );

      final testPlan = PhonePlan(
        name: 'Test Plan',
        gb: 100,
        sms: 200,
        minutes: 300,
        planId: 'planId',
        price: 20,
      );

      when(userProvider.user).thenReturn(testUser);
      when(homeProvider.user).thenReturn(testUser);
      when(homeProvider.plan).thenReturn(testPlan);
      when(coordinatesProvider.coordinates).thenReturn([]);
      when(screenSizeProvider.textSmall).thenReturn(14.0);
      when(auth.currentUser).thenReturn(user);
      when(user.uid).thenReturn('test-uid');
    });

    testWidgets('HomeWidget renders mobile layout when screen width <= 1200',
        (WidgetTester tester) async {
      // Set screen width to mobile/tablet size
      when(screenSizeProvider.width).thenReturn(1000);

      // Build the actual HomeWidget
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<HomeProvider>.value(value: homeProvider),
            ChangeNotifierProvider<ScreenSizeProvider>.value(
                value: screenSizeProvider),
            ChangeNotifierProvider<MapProvider>.value(
                value: coordinatesProvider),
            ChangeNotifierProvider<UserProvider>.value(value: userProvider),
            Provider<FirebaseFirestore>.value(value: firestore),
            Provider<FirebaseAuth>.value(value: auth),
          ],
          child: MaterialApp(
            theme: ThemeData(
              colorScheme: ColorScheme.light(primary: Colors.blue),
            ),
            home: HomeWidget(), // Use your actual HomeWidget
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Verify that a BasicHomeScreenWidget is present
      expect(find.byType(BasicHomeScreenWidget), findsOneWidget);

      // Verify that SemiCircleWidget is present
      expect(find.byType(SemiCircleWidget), findsOneWidget);

      // Verify that mobile layout components are present
      expect(find.text('Min'), findsOneWidget);
      expect(find.text('SMS'), findsOneWidget);
      expect(find.text('GB'), findsOneWidget);

      // Verify that BalanceWidget is present
      expect(find.byType(BalanceWidget), findsOneWidget);

      // Verify that we don't see desktop layout components
      expect(find.text('Fault Map'), findsNothing);
      expect(find.byType(FaultMap), findsNothing);
    });
  });
}
