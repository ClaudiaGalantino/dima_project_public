import 'package:dima_project/Generic/custom_appbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('CustomAppBar displays correct title',
      (WidgetTester tester) async {
    // Build our app with the CustomAppBar
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(
          colorScheme: ColorScheme.light(
            primary: Colors.blue,
            onPrimary: Colors.white,
          ),
        ),
        home: Scaffold(
          appBar: CustomAppBar(title: 'Test Title'),
          body: const Center(child: Text('Test Body')),
        ),
      ),
    );

    // Verify title is displayed correctly
    expect(find.text('Test Title'), findsOneWidget);
  });

  testWidgets('CustomAppBar has correct preferred size',
      (WidgetTester tester) async {
    final customAppBar = CustomAppBar(title: 'Test');

    expect(customAppBar.preferredSize,
        equals(const Size.fromHeight(kToolbarHeight)));
  });

  testWidgets('CustomAppBar has rounded corners', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          appBar: CustomAppBar(title: 'Test Title'),
          body: const SizedBox(),
        ),
      ),
    );

    final clipRRectFinder = find.byType(ClipRRect);
    expect(clipRRectFinder, findsOneWidget);

    final clipRRect = tester.widget<ClipRRect>(clipRRectFinder);
    final borderRadius = clipRRect.borderRadius as BorderRadius;

    expect(borderRadius.bottomLeft, equals(const Radius.circular(20)));
    expect(borderRadius.bottomRight, equals(const Radius.circular(20)));
    expect(borderRadius.topLeft, equals(Radius.zero));
    expect(borderRadius.topRight, equals(Radius.zero));
  });

  testWidgets('CustomAppBar applies theme colors correctly',
      (WidgetTester tester) async {
    const primaryColor = Color(0xFF0F9BB7);
    const onPrimaryColor = Color(0xFFFFFFFF);

    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(
          colorScheme: const ColorScheme.light(
            primary: primaryColor,
            onPrimary: onPrimaryColor,
          ),
        ),
        home: Scaffold(
          appBar: const CustomAppBar(title: 'Test Title'),
          body: const SizedBox(),
        ),
      ),
    );

    final appBarFinder = find.byType(AppBar);
    expect(appBarFinder, findsOneWidget);

    final appBar = tester.widget<AppBar>(appBarFinder);
    expect(appBar.backgroundColor, equals(primaryColor));
    expect(appBar.foregroundColor, equals(onPrimaryColor));
  });
}
