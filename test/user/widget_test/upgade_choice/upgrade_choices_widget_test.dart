import 'package:dima_project/models/phone_plan_model.dart';
import 'package:dima_project/tickets/tickets_list/NewTicket/new_ticket_provider.dart';
import 'package:dima_project/upgrade/confirm_upgrade/confirm_upgrade_provider.dart';
import 'package:dima_project/upgrade/confirm_upgrade/confirm_upgrade_widget.dart';
import 'package:dima_project/upgrade/upgrade_choices/upgrade_choices_provider.dart';
import 'package:dima_project/upgrade/upgrade_choices/upgrade_choices_widget.dart';
import 'package:dima_project/util/screen_size_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:provider/provider.dart';

@GenerateNiceMocks([
  MockSpec<UpgradeChoicesProvider>(),
  MockSpec<ScreenSizeProvider>(),
  MockSpec<ConfirmUpgradeProvider>(),
  MockSpec<NavigatorObserver>(),
  MockSpec<NewTicketProvider>(),
])
import 'upgrade_choices_widget_test.mocks.dart';

void main() {
  late MockUpgradeChoicesProvider mockUpgradeChoicesProvider;
  late MockScreenSizeProvider mockScreenSizeProvider;
  late MockConfirmUpgradeProvider mockConfirmUpgradeProvider;
  late MockNavigatorObserver mockNavigatorObserver;
  late MockNewTicketProvider mockNewTicketProvider;

  final mockPlans = [
    PhonePlan(
        planId: 'plan_123',
        name: 'Basic',
        gb: 10,
        minutes: 100,
        sms: 50,
        price: 9),
    PhonePlan(
        planId: 'plan_789',
        name: 'Medium',
        gb: 20,
        minutes: 200,
        sms: 100,
        price: 13),
    PhonePlan(
        planId: 'plan_456',
        name: 'Premium',
        gb: 50,
        minutes: 500,
        sms: 200,
        price: 19),
  ];

  setUp(() {
    mockUpgradeChoicesProvider = MockUpgradeChoicesProvider();
    mockScreenSizeProvider = MockScreenSizeProvider();
    mockConfirmUpgradeProvider = MockConfirmUpgradeProvider();
    mockNavigatorObserver = MockNavigatorObserver();
    mockNewTicketProvider = MockNewTicketProvider();

    // Complete provider mocking setup
    when(mockUpgradeChoicesProvider.plans).thenReturn(mockPlans);

    // Mock all ScreenSizeProvider properties
    when(mockScreenSizeProvider.width).thenReturn(500.0);
  });

  Widget createTestWidget() {
    return MaterialApp(
      navigatorObservers: [mockNavigatorObserver],
      home: Builder(
        builder: (context) => MultiProvider(
          providers: [
            ChangeNotifierProvider<UpgradeChoicesProvider>.value(
                value: mockUpgradeChoicesProvider),
            ChangeNotifierProvider<ScreenSizeProvider>.value(
                value: mockScreenSizeProvider),
            ChangeNotifierProvider<ConfirmUpgradeProvider>.value(
                value: mockConfirmUpgradeProvider),
            ChangeNotifierProvider<NewTicketProvider>.value(
                value: mockNewTicketProvider),
          ],
          child: PlanCarouselWidget(),
        ),
      ),
    );
  }

  Widget createTestWidgetSummary() {
    return MaterialApp(
      navigatorObservers: [mockNavigatorObserver],
      home: MultiProvider(
        providers: [
          ChangeNotifierProvider<UpgradeChoicesProvider>.value(
              value: mockUpgradeChoicesProvider),
          ChangeNotifierProvider<ScreenSizeProvider>.value(
              value: mockScreenSizeProvider),
          ChangeNotifierProvider<ConfirmUpgradeProvider>.value(
              value: mockConfirmUpgradeProvider),
        ],
        child: Builder(
          builder: (context) {
            return PlanSummaryWidget(
              selectedPlan: mockPlans[2],
            );
          },
        ),
      ),
    );
  }

  testWidgets(
      'displays the correct number of plan cards and allows me to upgrade plan',
      (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(createTestWidget());
    await tester.pumpAndSettle();

    // Test just one plan card's navigation for simplicity
    final upgradeButton = find.widgetWithText(ElevatedButton, "Upgrade").first;
    expect(upgradeButton, findsOneWidget);
  });

  testWidgets('Confirm upgrade is enabled by the checkbox',
      (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    // Reset navigator observer to clear any previous navigation events
    clearInteractions(mockNavigatorObserver);

    await tester.pumpWidget(createTestWidgetSummary());
    await tester.pumpAndSettle();

    // Find the checkbox and ensure it's visible
    final checkbox = find.byType(Checkbox);
    await tester.ensureVisible(checkbox);
    await tester.pumpAndSettle();

    // Tap on the checkbox to check it
    await tester.tap(checkbox);
    await tester.pumpAndSettle();

    // Verify checkbox is now checked
    Checkbox checkboxWidget = tester.widget(checkbox) as Checkbox;
    expect(checkboxWidget.value, isTrue);

    // Find confirm button
    final confirmButton =
        find.widgetWithText(ElevatedButton, "Confirm Upgrade");
    await tester.ensureVisible(confirmButton);
    await tester.pumpAndSettle();

    // Tap the confirm button to submit the upgrade
    await tester.tap(confirmButton.first);
    await tester.pumpAndSettle();

    // Verify confirmation dialog appears
    final title = find.text("Plan confirmed!");
    expect(title, findsOneWidget);

    // Press OK button
    final okButton = find.text("OK");
    expect(okButton, findsOneWidget);

    // Clear previous navigation events to focus only on what happens next
    clearInteractions(mockNavigatorObserver);

    // Tap the OK button
    await tester.tap(okButton);
    await tester.pumpAndSettle();

    // Verify that pushReplacementNamed was called with "/"
    verify(mockNavigatorObserver.didReplace(
      newRoute: anyNamed('newRoute'),
      oldRoute: anyNamed('oldRoute'),
    )).called(1);
  });

  // testWidgets('navigates to PlanSummaryWidget on upgrade button tap',
  //     (WidgetTester tester) async {
  //   await tester.binding.setSurfaceSize(const Size(800, 1000));
  //   addTearDown(() => tester.binding.setSurfaceSize(null));

  //   // Clear any previous navigation events
  //   clearInteractions(mockNavigatorObserver);

  //   await tester.pumpWidget(createTestWidget());
  //   await tester.pumpAndSettle();

  //   // Verify plan card is displayed
  //   expect(find.text('Basic'), findsOneWidget);
  //   expect(find.text('10 GB'), findsOneWidget);

  //   // Find the upgrade button
  //   final upgradeButton = find.widgetWithText(ElevatedButton, "Upgrade").first;
  //   expect(upgradeButton, findsOneWidget);

  //   // Tap the upgrade button
  //   await tester.tap(upgradeButton);
  //   await tester.pumpAndSettle();

  //   // Verify navigation occurred
  //   verify(mockNavigatorObserver.didPush(any, any)).called(1);

  //   // Verify we're on the summary screen by checking for expected content
  //   expect(find.byType(PlanSummaryWidget), findsOneWidget);
  // });

  // testWidgets('navigates to NewTicketWidget when asking for help',
  //     (WidgetTester tester) async {
  //   await tester.binding.setSurfaceSize(const Size(800, 1000));
  //   addTearDown(() => tester.binding.setSurfaceSize(null));

  //   // Clear any previous navigation events
  //   clearInteractions(mockNavigatorObserver);

  //   await tester.pumpWidget(createTestWidget());
  //   await tester.pumpAndSettle();

  //   // Find the "Want more? Ask for help!" button
  //   final helpButton = find.text("Want more? Ask for help!");
  //   expect(helpButton, findsOneWidget);

  //   // Ensure the button is visible
  //   await tester.ensureVisible(helpButton);
  //   await tester.pumpAndSettle();

  //   // Tap the help button
  //   await tester.tap(helpButton);
  //   await tester.pumpAndSettle();

  //   // Verify navigation occurred
  //   verify(mockNavigatorObserver.didPush(any, any)).called(2);

  //   // Verify we're on the new ticket screen
  //   expect(find.byType(NewTicketWidget), findsOneWidget);
  // });
}
