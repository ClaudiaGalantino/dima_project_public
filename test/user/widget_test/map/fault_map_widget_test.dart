import 'package:dima_project/fault_map/fault_map_widget.dart';
import 'package:dima_project/operator/map_manager/map_provider.dart';
import 'package:dima_project/tickets/tickets_list/NewTicket/new_ticket_provider.dart';
import 'package:dima_project/tickets/tickets_list/NewTicket/new_ticket_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:provider/provider.dart';

@GenerateNiceMocks([
  MockSpec<MapProvider>(),
  MockSpec<NewTicketProvider>(),
])
import 'fault_map_widget_test.mocks.dart';

void main() {
  late MockMapProvider mockMapProvider;
  late MockNewTicketProvider mockNewTicketProvider;

  setUp(() {
    mockMapProvider = MockMapProvider();
    mockNewTicketProvider = MockNewTicketProvider();

    when(mockMapProvider.coordinates).thenReturn([
      LatLng(41.9028, 12.4964), // Rome
      LatLng(45.4642, 9.1900), // Milan
    ]);
  });

  Widget createFaultMapWidgetForTesting({
    required MapProvider mockMapProvider,
    required NewTicketProvider mockNewTicketProvider,
    required bool isOperator,
  }) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<MapProvider>.value(value: mockMapProvider),
        ChangeNotifierProvider<NewTicketProvider>.value(
            value: mockNewTicketProvider),
      ],
      child: MaterialApp(
        home: FaultMapWidget(isOperator: isOperator),
      ),
    );
  }

  group('FaultMapWidget tests', () {
    testWidgets(
        'Should render correctly and fetch coordinates on initialization',
        (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(createFaultMapWidgetForTesting(
          mockMapProvider: mockMapProvider,
          mockNewTicketProvider: mockNewTicketProvider,
          isOperator: false));
      // Verify that fetchCoordinates was called after frame rendering
      await tester.pumpAndSettle();
      verify(mockMapProvider.fetchCoordinates()).called(1);

      // Verify the map is rendered
      expect(find.byType(FlutterMap), findsOneWidget);
      expect(find.byType(TileLayer), findsOneWidget);
      expect(find.byType(MarkerLayer), findsOneWidget);
    });

    testWidgets('Should show help button for non-operator users',
        (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(createFaultMapWidgetForTesting(
          mockMapProvider: mockMapProvider,
          mockNewTicketProvider: mockNewTicketProvider,
          isOperator: false));
      await tester.pumpAndSettle();

      // Assert - Help button should be visible
      expect(find.text('No flag? Ask for help!'), findsOneWidget);
      expect(find.byType(ElevatedButton), findsOneWidget);
    });

    testWidgets(
        'Should navigate to NewTicketWidget when help button is pressed',
        (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(createFaultMapWidgetForTesting(
          mockMapProvider: mockMapProvider,
          mockNewTicketProvider: mockNewTicketProvider,
          isOperator: false));
      await tester.pumpAndSettle();

      // Act - Press the help button
      await tester.tap(find.byType(ElevatedButton));
      await tester.pumpAndSettle();

      // Assert - Should navigate to NewTicketWidget
      expect(find.byType(NewTicketWidget), findsOneWidget);
    });

    testWidgets('Map should display markers at the correct coordinates',
        (WidgetTester tester) async {
      await tester.pumpWidget(createFaultMapWidgetForTesting(
        mockMapProvider: mockMapProvider,
        mockNewTicketProvider: mockNewTicketProvider,
        isOperator: false,
      ));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.location_pin), findsNWidgets(2));
    });

    testWidgets('Map should have a border around it',
        (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(createFaultMapWidgetForTesting(
          mockMapProvider: mockMapProvider,
          mockNewTicketProvider: mockNewTicketProvider,
          isOperator: false));
      await tester.pumpAndSettle();

      // Assert - Container with border should exist
      final container = tester.widget<Container>(find.byType(Container).first);
      expect(container.decoration, isA<BoxDecoration>());
      final boxDecoration = container.decoration as BoxDecoration;
      expect(boxDecoration.border, isNotNull);
    });

    testWidgets('Should not show help button for operator users',
        (WidgetTester tester) async {
      // Arrange: set operator to true
      await tester.pumpWidget(createFaultMapWidgetForTesting(
        mockMapProvider: mockMapProvider,
        mockNewTicketProvider: mockNewTicketProvider,
        isOperator: true,
      ));
      await tester.pumpAndSettle();

      // Assert: No help button should be rendered
      expect(find.byType(ElevatedButton), findsNothing);
      expect(find.text('No flag? Ask for help!'), findsNothing);
    });
  });
}
