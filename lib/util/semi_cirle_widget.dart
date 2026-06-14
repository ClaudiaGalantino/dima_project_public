import 'package:arc_progress_bar_new/arc_progress_bar_new.dart';
import 'package:dima_project/util/screen_size_provider.dart';
import 'package:flutter/material.dart';

class SemiCircleWidget extends StatelessWidget {
  final double remainingGB;
  final double actualGB;
  final ScreenSizeProvider screenSize;

  const SemiCircleWidget({
    Key? key,
    required this.remainingGB,
    required this.actualGB,
    required this.screenSize,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    ThemeData theme = Theme.of(context);

    return Container(
      width: screenSize.width > 1200
          ? screenSize.width * 0.2
          : screenSize.width * 0.70,
      child: ArcProgressBar(
        arcThickness: 15,
        handleColor: Color(0xFF0F9BB7),
        foregroundColor: Color(0xFF0F9BB7),
        backgroundColor: Colors.black12,
        percentage: ((actualGB - remainingGB) / actualGB) * 100,
        centerWidget: Center(
          child: TweenAnimationBuilder<double>(
            duration: Duration(seconds: 1),
            tween: Tween<double>(begin: 0, end: actualGB - remainingGB),
            builder: (context, value, child) {
              return Text(
                "\n${value.toInt()} GB / $actualGB GB",
                style: TextStyle(
                  fontSize: screenSize.width < 1200
                      ? screenSize.width * 0.04
                      : screenSize.width * 0.012,
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.primary,
                ),
                textAlign: TextAlign.center,
              );
            },
          ),
        ),
      ),
    );
  }
}
