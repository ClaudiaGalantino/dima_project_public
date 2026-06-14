import 'package:dima_project/recharge/recharge_widget.dart';
import 'package:dima_project/recharge/stripe_checkout_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:provider/provider.dart';

@GenerateNiceMocks([MockSpec<StripeCheckoutProvider>()])
import 'recharge_widget_test.mocks.dart';

// wrapper that captures URL launches
class RechargeWidgetTester {
  bool urlLaunched = false;
  String? launchedUrl;

  Future<bool> mockLaunchUrlFunction(String url) async {
    urlLaunched = true;
    launchedUrl = url;
    return true;
  }
}

void main() {
  late MockStripeCheckoutProvider mockStripeProvider;
  late RechargeWidgetTester tester;

  setUp(() {
    mockStripeProvider = MockStripeCheckoutProvider();
    tester = RechargeWidgetTester();

    // Mock the canLaunch and launch functions in the url_launcher package
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/url_launcher'),
      (MethodCall methodCall) async {
        if (methodCall.method == 'canLaunch') {
          return true;
        } else if (methodCall.method == 'launch') {
          return tester.mockLaunchUrlFunction(methodCall.arguments['url']);
        }
        return null;
      },
    );
  });

  testWidgets(
      'Tapping Pay button calls createCheckoutSession with correct amount',
      (WidgetTester widgetTester) async {
    // Setup
    when(mockStripeProvider.createCheckoutSession(10.0))
        .thenAnswer((_) async => null);
    when(mockStripeProvider.checkoutUrl)
        .thenReturn('https://stripe.com/checkout/test');

    await widgetTester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ChangeNotifierProvider<StripeCheckoutProvider>.value(
            value: mockStripeProvider,
            child: RechargeWidget(amount: '€10'),
          ),
        ),
      ),
    );

    // Find and tap the Pay button
    final payButton = find.text('Pay now');
    expect(payButton, findsOneWidget);
    await widgetTester.tap(payButton);
    await widgetTester.pumpAndSettle();

    // Verify provider was called with correct amount
    verify(mockStripeProvider.createCheckoutSession(10.0)).called(1);

    // The URL should have been "launched" via our mock handler
    expect(tester.urlLaunched, isTrue);
    expect(tester.launchedUrl, equals('https://stripe.com/checkout/test'));
  });

  testWidgets('Shows snackbar when URL is empty',
      (WidgetTester widgetTester) async {
    // Setup - return empty URL
    when(mockStripeProvider.createCheckoutSession(10.0))
        .thenAnswer((_) async => null);
    when(mockStripeProvider.checkoutUrl).thenReturn('');

    // Build widget
    await widgetTester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ChangeNotifierProvider<StripeCheckoutProvider>.value(
            value: mockStripeProvider,
            child: RechargeWidget(amount: '€10'),
          ),
        ),
      ),
    );

    // Find and tap the Pay button
    await widgetTester.tap(find.text('Pay now'));
    await widgetTester.pumpAndSettle();

    // Verify snackbar appears
    expect(find.text('Failed to create checkout session.'), findsOneWidget);
  });
}
