import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dima_project/fault_map/fault_map_widget.dart';
import 'package:dima_project/models/coordinates_model.dart';
import 'package:dima_project/operator/map_manager/fault_button_widget.dart';
import 'package:dima_project/operator/map_manager/faults_list_widget.dart';
import 'package:dima_project/operator/map_manager/map_management.dart';
import 'package:dima_project/operator/map_manager/map_provider.dart';
import 'package:dima_project/util/screen_size_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'map_management_test.mocks.dart';
import 'package:provider/provider.dart';

@GenerateNiceMocks([
  MockSpec<MapProvider>(),
  MockSpec<ScreenSizeProvider>(),
  MockSpec<NavigatorObserver>(),
])
void main() {
  late MockMapProvider mockMapProvider;
  late MockScreenSizeProvider mockScreenSizeProvider;
  late MockNavigatorObserver mockObserver;

  setUp(() {
    mockMapProvider = MockMapProvider();
    mockScreenSizeProvider = MockScreenSizeProvider();
    mockObserver = MockNavigatorObserver();
  });

  Widget createTestWidget() {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<MapProvider>.value(value: mockMapProvider),
        ChangeNotifierProvider<ScreenSizeProvider>.value(
            value: mockScreenSizeProvider),
      ],
      child: MaterialApp(
        home: MapManagement(),
        navigatorObservers: [mockObserver],
      ),
    );
  }

  Widget createWidgetUnderTest() {
    return ChangeNotifierProvider<MapProvider>.value(
      value: mockMapProvider,
      child: MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              FaultsListWidget(),
            ],
          ),
        ),
      ),
    );
  }

  testWidgets('Tapping the SearchBar opens the suggestions view',
      (WidgetTester tester) async {
    // Set screen size to trigger mobile layout
    when(mockScreenSizeProvider.width).thenReturn(800);
    when(mockMapProvider.coordinates).thenReturn([]);
    when(mockMapProvider.isLoading).thenReturn(false);

    await tester.pumpWidget(createTestWidget());
    await tester.pumpAndSettle();

    final searchBarFinder = find.byType(SearchBar);
    expect(searchBarFinder, findsOneWidget);

    await tester.tap(searchBarFinder);
    await tester.pumpAndSettle();

    final textField = find.byType(TextField).first;
    await tester.enterText(textField, 'rom');
    await tester.pumpAndSettle();

    // Should show matching cities like Roma
    expect(find.byType(ListTile), findsWidgets);

    final firstSuggestion = find.byType(ListTile).first;

    await tester.tap(firstSuggestion, warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(find.byType(SearchAnchor), findsOneWidget);
  });

  testWidgets('MapManagement UI layout for large screens (width > 1200)', //ok
      (WidgetTester tester) async {
    when(mockScreenSizeProvider.width).thenReturn(1300);
    when(mockMapProvider.coordinates).thenReturn([]);
    when(mockMapProvider.isLoading).thenReturn(false);

    await tester.pumpWidget(createTestWidget());
    await tester.pumpAndSettle();

    expect(find.byType(FaultMap), findsOneWidget);
    expect(find.byType(FaultsListWidget), findsOneWidget);
    expect(find.byType(FaultButtonWidget), findsOneWidget);
    expect(find.byType(SearchAnchor), findsOneWidget);
  });

  testWidgets('Press FaultMap button and navigate to FaultMap', //ok
      (WidgetTester tester) async {
    when(mockScreenSizeProvider.width).thenReturn(500);
    when(mockMapProvider.coordinates).thenReturn([]);
    when(mockMapProvider.isLoading).thenReturn(false);

    await tester.pumpWidget(createTestWidget());
    await tester.pumpAndSettle();

    // Tap "Status map button" button
    final mapButton = find.text("Service status map");
    expect(mapButton, findsOneWidget);
    await tester.tap(mapButton);
    await tester.pumpAndSettle();
    expect(find.byType(FaultMapWidget), findsOneWidget);
  });

  testWidgets('FaultButtonWidget shows dialog when city already exists', //ok
      (WidgetTester tester) async {
    when(mockScreenSizeProvider.width).thenReturn(500);
    when(mockMapProvider.coordinates).thenReturn([]);
    when(mockMapProvider.isLoading).thenReturn(false);
    when(mockMapProvider.doesCityExist(any)).thenReturn(true);
    when(mockMapProvider.fetchCoordinates()).thenAnswer((_) async {});

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ChangeNotifierProvider<MapProvider>.value(
            value: mockMapProvider,
            child: FaultButtonWidget(
              searchController: SearchController()..text = "Test City",
              mapProvider: mockMapProvider,
            ),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    final button = find.byType(ElevatedButton);
    expect(button, findsOneWidget);

    await tester.tap(button, warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.text("City already exists"), findsOneWidget);
    expect(find.text('Ok'), findsOneWidget);
    await tester.tap(find.text('Ok'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets(
      'FaultButtonWidget shows dialog when city is correctly added', //ok
      (WidgetTester tester) async {
    when(mockScreenSizeProvider.width).thenReturn(500);
    when(mockMapProvider.coordinates).thenReturn([]);
    when(mockMapProvider.isLoading).thenReturn(false);
    when(mockMapProvider.doesCityExist(any)).thenReturn(false);
    when(mockMapProvider.fetchCoordinates()).thenAnswer((_) async {});
    when(mockMapProvider.capitalizeFirst(any)).thenReturn("Test City");
    when(mockMapProvider.isCityInList(any)).thenReturn(false);
    when(mockMapProvider.getCoordinatesFromCity(any))
        .thenAnswer((_) async => true);
    when(mockMapProvider.isCityInList(any)).thenReturn(true);
    when(mockMapProvider.getCoordinatesFromCity(any))
        .thenAnswer((_) async => true);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ChangeNotifierProvider<MapProvider>.value(
            value: mockMapProvider,
            child: FaultButtonWidget(
              searchController: SearchController()..text = "Test City",
              mapProvider: mockMapProvider,
            ),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Find and tap the button
    final button = find.byType(ElevatedButton);
    expect(button, findsOneWidget);

    await tester.tap(button, warnIfMissed: false);
    await tester.pumpAndSettle();

    // Check that the dialog appears
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.text("Coordinates succefully added"), findsOneWidget);
    expect(find.text('Ok'), findsOneWidget);
    await tester.tap(find.text('Ok'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('FaultButtonWidget shows dialog when city already exists', //ok
      (WidgetTester tester) async {
    // Setup mocks
    when(mockScreenSizeProvider.width).thenReturn(500);
    when(mockMapProvider.coordinates).thenReturn([]);
    when(mockMapProvider.isLoading).thenReturn(false);
    when(mockMapProvider.doesCityExist(any)).thenReturn(false);
    when(mockMapProvider.fetchCoordinates()).thenAnswer((_) async {});

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ChangeNotifierProvider<MapProvider>.value(
            value: mockMapProvider,
            child: FaultButtonWidget(
              searchController: SearchController()..text = "Test City",
              mapProvider: mockMapProvider,
            ),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    final button = find.byType(ElevatedButton);
    expect(button, findsOneWidget);

    await tester.tap(button, warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.text("City not found"), findsOneWidget);
    expect(find.text('Ok'), findsOneWidget);
    await tester.tap(find.text('Ok'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('displays coordinate cards and shows delete dialog on tap',
      (tester) async {
    final testCoordinates = [
      CoordinatesModel(
        id: '1',
        city: 'Rome',
        latitude: 41.9,
        longitude: 12.5,
        timestamp: Timestamp.now(),
      ),
      CoordinatesModel(
        id: '2',
        city: 'Milan',
        latitude: 45.4,
        longitude: 9.2,
        timestamp: Timestamp.now(),
      ),
    ];
    when(mockMapProvider.coordinatesModels).thenReturn(testCoordinates);

    await tester.pumpWidget(createWidgetUnderTest());
    await tester.pumpAndSettle();

    // Check both cities show up
    expect(find.text('Rome'), findsOneWidget);
    expect(find.text('Milan'), findsOneWidget);

    // Tap the delete icon of the first item
    await tester.tap(find.byIcon(Icons.delete).first);
    await tester.pumpAndSettle();

    // Dialog appears
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.textContaining('Are you sure'), findsOneWidget);
    expect(find.text('Delete'), findsOneWidget);

    // Tap delete
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    // Confirm that removeCoordinates is called
    verify(mockMapProvider.removeCoordinates('1')).called(1);
  });

  testWidgets('displays coordinate cards and shows delete dialog on tap',
      (tester) async {
    final testCoordinates = [
      CoordinatesModel(
        id: '1',
        city: 'Rome',
        latitude: 41.9,
        longitude: 12.5,
        timestamp: Timestamp.now(),
      ),
      CoordinatesModel(
        id: '2',
        city: 'Milan',
        latitude: 45.4,
        longitude: 9.2,
        timestamp: Timestamp.now(),
      ),
    ];
    when(mockMapProvider.coordinatesModels).thenReturn(testCoordinates);

    await tester.pumpWidget(createWidgetUnderTest());
    await tester.pumpAndSettle();

    // Check both cities show up
    expect(find.text('Rome'), findsOneWidget);
    expect(find.text('Milan'), findsOneWidget);

    // Tap the delete icon of the first item
    await tester.tap(find.byIcon(Icons.delete).first);
    await tester.pumpAndSettle();

    // Dialog appears
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.textContaining('Are you sure'), findsOneWidget);
    expect(find.text('Cancel'), findsOneWidget);

    // Tap delete
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    // Confirm that removeCoordinates is called
    verifyNever(mockMapProvider.removeCoordinates('1'));
  });
}
