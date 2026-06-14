import 'package:flutter/material.dart';

class ScreenSizeProvider with ChangeNotifier {
  double width = 0.0;
  double height = 0.0;
  ScreenType screenType = ScreenType.mobile;

  void updateSize(BuildContext context, MediaQueryData mediaQuery) {
    width = mediaQuery.size.width;
    height = mediaQuery.size.height;
    screenType = _getScreenType(width);
  }

  ScreenType _getScreenType(double width) {
    if (width < 600) {
      return ScreenType.mobile;
    } else if (width < 1200) {
      return ScreenType.tablet;
    } else {
      return ScreenType.desktop;
    }
  }

  double get textSmall => width * 0.035;
  double get textMedium => width * 0.045;
  double get textBig => width * 0.055;

  void setWidthForTest(double testWidth, [double testHeight = 800.0]) {
    width = testWidth;
    height = testHeight;
    screenType = _getScreenType(width);
    notifyListeners();
  }
}

enum ScreenType { mobile, tablet, desktop }
