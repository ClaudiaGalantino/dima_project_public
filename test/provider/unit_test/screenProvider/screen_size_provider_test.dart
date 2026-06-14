import 'package:dima_project/util/screen_size_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';

@GenerateNiceMocks([
  MockSpec<BuildContext>(),
  MockSpec<MediaQueryData>(),
])
import 'screen_size_provider_test.mocks.dart';

void main() {
  late MockBuildContext mockBuildContext;

  group('ScreenSizeProvider Tests', () {
    late ScreenSizeProvider screenSizeProvider;
    late MediaQueryData mediaQueryData;

    setUp(() {
      screenSizeProvider = ScreenSizeProvider();
      mockBuildContext = MockBuildContext();
      mediaQueryData =
          MediaQueryData(size: Size(800, 600)); // Fake width and height
    });

    test('updateSize updates width, height, and screenType', () {
      // Before update
      expect(screenSizeProvider.width, 0.0);
      expect(screenSizeProvider.height, 0.0);
      expect(screenSizeProvider.screenType, ScreenType.mobile);

      // Call updateSize
      screenSizeProvider.updateSize(mockBuildContext, mediaQueryData);

      // After update
      expect(screenSizeProvider.width, 800.0);
      expect(screenSizeProvider.height, 600.0);
      expect(screenSizeProvider.screenType, ScreenType.tablet);
    });

    test('textSmall, textMedium, textBig return correct values', () {
      // Set width to 800 and height to 600 for testing
      screenSizeProvider.updateSize(mockBuildContext, mediaQueryData);

      // Verify text size values
      expect(screenSizeProvider.textSmall, 800.0 * 0.035);
      expect(screenSizeProvider.textMedium, 800.0 * 0.045);
      expect(screenSizeProvider.textBig, 800.0 * 0.055);
    });

    test('setWidthForTest correctly sets width and height', () {
      // Test with different width and height
      screenSizeProvider.setWidthForTest(1200.0, 900.0);

      expect(screenSizeProvider.width, 1200.0);
      expect(screenSizeProvider.height, 900.0);
      expect(screenSizeProvider.screenType, ScreenType.desktop);
    });
  });
}
