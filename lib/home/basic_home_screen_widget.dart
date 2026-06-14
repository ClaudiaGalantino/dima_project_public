import 'package:dima_project/home/my_profile_dIalog_widget.dart';
import 'package:dima_project/util/screen_size_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:dima_project/home/home_provider.dart';

class BasicHomeScreenWidget extends StatelessWidget {
  final String title;
  final Widget body;

  const BasicHomeScreenWidget({
    Key? key,
    required this.title,
    required this.body,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    ThemeData theme = Theme.of(context);

    ScreenSizeProvider screenSizeProvider =
        Provider.of<ScreenSizeProvider>(context);
    HomeProvider provider = Provider.of<HomeProvider>(context);

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Card with user information
            screenSizeProvider.width < 1200
                ? Container(
                    constraints: BoxConstraints(
                      minHeight: screenSizeProvider.height * 0.12,
                    ),
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary,
                      borderRadius: const BorderRadius.only(
                        bottomLeft: Radius.circular(0),
                        bottomRight: Radius.circular(0),
                      ),
                    ),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 15, vertical: 10),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.end,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                title,
                                style: TextStyle(
                                  color: theme.colorScheme.onPrimary,
                                  fontSize: screenSizeProvider.textSmall,
                                  fontWeight: FontWeight.bold,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                "Number:  ${provider.user!.number}",
                                style: TextStyle(
                                  color: theme.colorScheme.onPrimary,
                                  fontSize: screenSizeProvider.textSmall,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        Flexible(
                          child: ElevatedButton(
                            onPressed: () {
                              showMyProfileDialog(context);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: theme.colorScheme.secondary,
                              foregroundColor: theme.colorScheme.onPrimary,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 12),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                CircleAvatar(
                                  radius: 15,
                                  backgroundImage: provider.user?.gender ==
                                              false ||
                                          provider.user?.gender == null
                                      ? AssetImage('assets/avatar.png')
                                      : AssetImage('assets/femaleavatar.png'),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  "My Profile",
                                  style: TextStyle(
                                    fontSize: screenSizeProvider.textSmall,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                : const SizedBox.shrink(),

            const SizedBox(height: 50),
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: body,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
