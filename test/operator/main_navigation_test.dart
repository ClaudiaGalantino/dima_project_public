import 'package:dima_project/home/home_provider.dart';
import 'package:dima_project/invoices_area/invoice_list/invoice_provider.dart';
import 'package:dima_project/operator/main_screen_op_widget.dart';
import 'package:dima_project/operator/map_manager/map_provider.dart';
import 'package:dima_project/operator/task_manager/task_provider.dart';
import 'package:dima_project/operator/user_provider.dart';
import 'package:dima_project/tickets/tickets_list/tickets_provider.dart';
import 'package:dima_project/util/screen_size_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:provider/provider.dart';
import 'package:sidebarx/sidebarx.dart';

import 'main_screen_op_test.mocks.dart';

void main() {
  late MockFirebaseAuth mockAuth;
  late MockFirebaseFirestore mockFirestore;
  late MockUserProvider mockUserProvider;
  late MockHomeProvider mockHomeProvider;
  late MockMapProvider mockMapProvider;
  late MockUser mockUser;
  late MockScreenSizeProvider mockScreenSizeProvider;
  late MockInvoiceListProvider mockInvoiceListProvider;
  late MockTaskProvider mockTaskProvider;
  late MockTicketProvider mockTicketProvider;

  setUp(() {
    mockAuth = MockFirebaseAuth();
    mockFirestore = MockFirebaseFirestore();
    mockUserProvider = MockUserProvider();
    mockHomeProvider = MockHomeProvider();
    mockMapProvider = MockMapProvider();
    mockUser = MockUser();
    mockScreenSizeProvider = MockScreenSizeProvider();
    mockInvoiceListProvider = MockInvoiceListProvider();
    mockTaskProvider = MockTaskProvider();
    mockTicketProvider = MockTicketProvider();

    when(mockUserProvider.getFirebaseUser()).thenReturn(mockUser);
    when(mockHomeProvider.fetchUserData(any)).thenAnswer((_) => Future.value());
    when(mockMapProvider.fetchCoordinates()).thenAnswer((_) => Future.value());
  });

  group('Navigation tests', () {
    // testWidgets('Test tab navigation - Home tab (index 0)',
    //     (WidgetTester tester) async {
    //   // Desktop mode for sidebar
    //   when(mockScreenSizeProvider.screenType).thenReturn(ScreenType.desktop);
    //   when(mockScreenSizeProvider.width).thenReturn(1200.0);

    //   await tester.pumpWidget(
    //     MultiProvider(
    //       providers: [
    //         ChangeNotifierProvider<ScreenSizeProvider>.value(
    //             value: mockScreenSizeProvider),
    //         ChangeNotifierProvider<UserProvider>.value(value: mockUserProvider),
    //         ChangeNotifierProvider<HomeProvider>.value(value: mockHomeProvider),
    //         ChangeNotifierProvider<MapProvider>.value(value: mockMapProvider),
    //         ChangeNotifierProvider<InvoiceListProvider>.value(
    //             value: mockInvoiceListProvider),
    //       ],
    //       child: MaterialApp(
    //         home: MainScreenOpWidget(
    //           auth: mockAuth,
    //           firestore: mockFirestore,
    //           inverseColor: false,
    //         ),
    //       ),
    //     ),
    //   );

    //   await tester.pumpAndSettle();

    //   // Find and tap the home item
    //   final homeIcon = find.byIcon(Icons.home);
    //   expect(homeIcon, findsOneWidget);
    //   await tester.tap(homeIcon);
    //   await tester.pumpAndSettle();

    //   // Verify that the correct route is displayed (HomeOpWidget)
    //   expect(find.byType(Navigator), findsOneWidget);

    //   // We can't directly test private methods, but we can check the effects
    //   // Verify the SidebarController index is set to 0
    //   final sidebar = tester.widget<SidebarX>(find.byType(SidebarX));
    //   expect(sidebar.controller.selectedIndex, equals(0));
    // });

    // testWidgets('Test tab navigation - Clients tab (index 1)',
    //     (WidgetTester tester) async {
    //   // Desktop mode for sidebar
    //   when(mockScreenSizeProvider.screenType).thenReturn(ScreenType.desktop);
    //   when(mockScreenSizeProvider.width).thenReturn(1200.0);

    //   await tester.pumpWidget(
    //     MultiProvider(
    //       providers: [
    //         ChangeNotifierProvider<ScreenSizeProvider>.value(
    //             value: mockScreenSizeProvider),
    //         ChangeNotifierProvider<UserProvider>.value(value: mockUserProvider),
    //         ChangeNotifierProvider<HomeProvider>.value(value: mockHomeProvider),
    //         ChangeNotifierProvider<MapProvider>.value(value: mockMapProvider),
    //       ],
    //       child: MaterialApp(
    //         home: MainScreenOpWidget(
    //           auth: mockAuth,
    //           firestore: mockFirestore,
    //           inverseColor: false,
    //         ),
    //       ),
    //     ),
    //   );

    //   await tester.pumpAndSettle();

    //   // Find and tap the clients item
    //   final clientsIcon = find.byIcon(Icons.people_alt_outlined);
    //   expect(clientsIcon, findsOneWidget);
    //   await tester.tap(clientsIcon);
    //   await tester.pumpAndSettle();

    //   // Verify the SidebarController index is set to 1
    //   final sidebar = tester.widget<SidebarX>(find.byType(SidebarX));
    //   expect(sidebar.controller.selectedIndex, equals(1));

    //   // In a real app test, you could verify that ClientInfoWidget is shown
    //   // but in this test setup it's hard to verify without mocking the Navigator
    // });

    testWidgets('Test tab navigation - Map tab (index 2)',
        (WidgetTester tester) async {
      // Desktop mode for sidebar
      when(mockScreenSizeProvider.screenType).thenReturn(ScreenType.desktop);
      when(mockScreenSizeProvider.width).thenReturn(1200.0);

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<ScreenSizeProvider>.value(
                value: mockScreenSizeProvider),
            ChangeNotifierProvider<UserProvider>.value(value: mockUserProvider),
            ChangeNotifierProvider<HomeProvider>.value(value: mockHomeProvider),
            ChangeNotifierProvider<MapProvider>.value(value: mockMapProvider),
            ChangeNotifierProvider<InvoiceListProvider>.value(
                value: mockInvoiceListProvider),
            ChangeNotifierProvider<TaskProvider>.value(value: mockTaskProvider),
          ],
          child: MaterialApp(
            home: MainScreenOpWidget(
              auth: mockAuth,
              firestore: mockFirestore,
              inverseColor: false,
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Find and tap the map item
      final mapIcon = find.byIcon(Icons.map_sharp);
      expect(mapIcon, findsOneWidget);
      await tester.tap(mapIcon);
      await tester.pumpAndSettle();

      // Verify the SidebarController index is set to 2
      final sidebar = tester.widget<SidebarX>(find.byType(SidebarX));
      expect(sidebar.controller.selectedIndex, equals(2));
    });

    testWidgets('Test tab navigation - Ticket tab (index 3)',
        (WidgetTester tester) async {
      // Desktop mode for sidebar
      when(mockScreenSizeProvider.screenType).thenReturn(ScreenType.desktop);
      when(mockScreenSizeProvider.width).thenReturn(1200.0);

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<ScreenSizeProvider>.value(
                value: mockScreenSizeProvider),
            ChangeNotifierProvider<UserProvider>.value(value: mockUserProvider),
            ChangeNotifierProvider<HomeProvider>.value(value: mockHomeProvider),
            ChangeNotifierProvider<MapProvider>.value(value: mockMapProvider),
            ChangeNotifierProvider<InvoiceListProvider>.value(
                value: mockInvoiceListProvider),
            ChangeNotifierProvider<TaskProvider>.value(value: mockTaskProvider),
          ],
          child: MaterialApp(
            home: MainScreenOpWidget(
              auth: mockAuth,
              firestore: mockFirestore,
              inverseColor: false,
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Find and tap the ticket item
      final ticketIcon = find.byIcon(Icons.edit_document);
      expect(ticketIcon, findsOneWidget);
      await tester.tap(ticketIcon);
      await tester.pumpAndSettle();

      // Verify the SidebarController index is set to 3
      final sidebar = tester.widget<SidebarX>(find.byType(SidebarX));
      expect(sidebar.controller.selectedIndex, equals(3));
    });

    testWidgets('Test tab navigation in mobile mode with BottomNavigationBar',
        (WidgetTester tester) async {
      // Set up mobile mode
      when(mockScreenSizeProvider.screenType).thenReturn(ScreenType.mobile);
      when(mockScreenSizeProvider.width).thenReturn(400.0);

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<ScreenSizeProvider>.value(
                value: mockScreenSizeProvider),
            ChangeNotifierProvider<UserProvider>.value(value: mockUserProvider),
            ChangeNotifierProvider<HomeProvider>.value(value: mockHomeProvider),
            ChangeNotifierProvider<MapProvider>.value(value: mockMapProvider),
          ],
          child: MaterialApp(
            home: MainScreenOpWidget(
              auth: mockAuth,
              firestore: mockFirestore,
              inverseColor: false,
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Verify BottomNavigationBar is present
      expect(find.byType(BottomNavigationBar), findsOneWidget);

      // Test tapping map tab (index 2)
      final bottomNavBar =
          tester.widget<BottomNavigationBar>(find.byType(BottomNavigationBar));
      expect(bottomNavBar.currentIndex, equals(0)); // Initially at home

      // Find and tap the Map tab
      final mapNavItem = find.descendant(
        of: find.byType(BottomNavigationBar),
        matching: find.byIcon(Icons.map_sharp),
      );
      expect(mapNavItem, findsOneWidget);
      await tester.tap(mapNavItem);
      await tester.pumpAndSettle();

      // Rebuild the widget to get updated state
      await tester.pump();

      // Check that the current index has been updated
      // This is a different approach than checking the SidebarController
      final updatedBottomNavBar =
          tester.widget<BottomNavigationBar>(find.byType(BottomNavigationBar));
      expect(updatedBottomNavBar.currentIndex, equals(2));
    });

    testWidgets('Test navigation routes are correct',
        (WidgetTester tester) async {
      // Desktop mode for sidebar
      when(mockScreenSizeProvider.screenType).thenReturn(ScreenType.desktop);
      when(mockScreenSizeProvider.width).thenReturn(1200.0);

      // Build the widget with proper providers
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<ScreenSizeProvider>.value(
                value: mockScreenSizeProvider),
            ChangeNotifierProvider<UserProvider>.value(value: mockUserProvider),
            ChangeNotifierProvider<HomeProvider>.value(value: mockHomeProvider),
            ChangeNotifierProvider<MapProvider>.value(value: mockMapProvider),
            ChangeNotifierProvider<InvoiceListProvider>.value(
                value: mockInvoiceListProvider),
            ChangeNotifierProvider<TaskProvider>.value(value: mockTaskProvider),
            ChangeNotifierProvider<TicketProvider>.value(
                value: mockTicketProvider),
          ],
          child: MaterialApp(
            home: MainScreenOpWidget(
              auth: mockAuth,
              firestore: mockFirestore,
              inverseColor: false,
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Test home route (index 0)
      await tester.tap(find.byIcon(Icons.home));
      await tester.pumpAndSettle();

      // Find the sidebar after tapping
      final sidebar = tester.widget<SidebarX>(find.byType(SidebarX));
      expect(sidebar.controller.selectedIndex, equals(0));

      // Test users route (index 1)
      await tester.tap(find.byIcon(Icons.people_alt_outlined));
      await tester.pumpAndSettle();

      // Get updated sidebar after tapping
      final updatedSidebar = tester.widget<SidebarX>(find.byType(SidebarX));
      expect(updatedSidebar.controller.selectedIndex, equals(1));

      // Test users route (index 2)
      await tester.tap(find.byIcon(Icons.map_sharp));
      await tester.pumpAndSettle();

      // Get updated sidebar after tapping
      final secondSidebar = tester.widget<SidebarX>(find.byType(SidebarX));
      expect(secondSidebar.controller.selectedIndex, equals(2));

      // Test users route (index 3)
      await tester.tap(find.byIcon(Icons.edit_document));
      await tester.pumpAndSettle();

      // Get updated sidebar after tapping
      final thirdSidebar = tester.widget<SidebarX>(find.byType(SidebarX));
      expect(thirdSidebar.controller.selectedIndex, equals(3));
    });
  });
}
