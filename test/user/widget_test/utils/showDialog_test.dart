import 'package:dima_project/util/show_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('showSimpleAlert displays title, message and closes on OK',
      (WidgetTester tester) async {
    bool onCloseCalled = false;

    // Create a simple app to provide a context
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (BuildContext context) {
            return Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () {
                    AlertHelper.showSimpleAlert(
                      context,
                      'Test Title',
                      'Test Message',
                      onClose: () {
                        onCloseCalled = true;
                      },
                    );
                  },
                  child: const Text('Show Alert'),
                ),
              ),
            );
          },
        ),
      ),
    );

    // Tap the button to show the alert
    await tester.tap(find.text('Show Alert'));
    await tester.pumpAndSettle(); // Wait for animations to complete

    // Check if the AlertDialog is displayed
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.text('Test Title'), findsOneWidget);
    expect(find.text('Test Message'), findsOneWidget);

    // Tap the OK button
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle(); // Wait for dialog to close

    // Confirm that the dialog is dismissed
    expect(find.byType(AlertDialog), findsNothing);

    // Confirm that onClose callback was called
    expect(onCloseCalled, isTrue);
  });
}
