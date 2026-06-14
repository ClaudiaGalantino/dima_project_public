import 'package:dima_project/home/balance_widget.dart';
import 'package:dima_project/home/basic_home_screen_widget.dart';
import 'package:dima_project/home/home_provider.dart';
import 'package:dima_project/home/my_profile_dIalog_widget.dart';
import 'package:dima_project/operator/map_manager/map_provider.dart';
import 'package:dima_project/operator/user_provider.dart';
import 'package:flutter/material.dart';
import 'package:dima_project/fault_map/fault_map_widget.dart';
import 'package:provider/provider.dart';
import '../util/pie_graph_widget.dart';
import '../util/semi_cirle_widget.dart';
import '../upgrade/upgrade_choices/upgrade_choices_widget.dart';
import '../util/screen_size_provider.dart';

class HomeWidget extends StatefulWidget {
  const HomeWidget({Key? key}) : super(key: key);

  @override
  _HomeState createState() => _HomeState();
}

class _HomeState extends State<HomeWidget> {
  late UserProvider userProvider;
  late HomeProvider homeProvider;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = context.read<UserProvider>().getFirebaseUser();
      if (user == null) {
        print(
            "No user logged in. But it's an error, it should not see this screen.");
      } else {
        final homeProvider = Provider.of<HomeProvider>(context, listen: false);
        homeProvider.fetchUserData(user.uid);
      }
      Provider.of<MapProvider>(context, listen: false).fetchCoordinates();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final screenSize = Provider.of<ScreenSizeProvider>(context);
    final textSize = screenSize.width > 1200 ? screenSize.width * 0.01 : null;
    final homeProvider = Provider.of<HomeProvider>(context);
    final coordinatesProvider = Provider.of<MapProvider>(context);

    return Consumer<HomeProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (provider.user == null) {
          return const Center(
            child: Text("Error loading user data"),
          );
        }

        if (provider.isLoading ||
            provider.user == null ||
            provider.plan == null) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        return Scaffold(
          appBar: screenSize.width > 1200
              ? AppBar(
                  automaticallyImplyLeading: false,
                  backgroundColor: theme.colorScheme.onPrimary,
                  elevation: 0,
                  toolbarHeight: screenSize.height * 0.1,
                  flexibleSpace: Container(
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary,
                      borderRadius: const BorderRadius.only(
                        bottomLeft: Radius.circular(20),
                        bottomRight: Radius.circular(20),
                      ),
                    ),
                  ),
                  title: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              "Welcome, ${provider.user!.name} ${provider.user!.surname}",
                              style: TextStyle(
                                color: theme.colorScheme.onPrimary,
                                fontSize: 18,
                              ),
                            ),
                            Text(
                              "Number:  ${provider.user!.number}",
                              style: TextStyle(
                                color: theme.colorScheme.onPrimary,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(width: 10),
                        Padding(
                          padding: const EdgeInsets.all(15),
                          child: ElevatedButton(
                            onPressed: () {
                              showMyProfileDialog(context);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: theme.colorScheme.secondary,
                              padding: const EdgeInsets.symmetric(
                                  vertical: 15, horizontal: 15),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 20,
                                  backgroundImage:
                                  provider.user?.gender==false || provider.user?.gender==null ? AssetImage('assets/avatar.png') : AssetImage('assets/femaleavatar.png'),
                                ),
                                const SizedBox(width: 10),
                                Text("My Profile",
                                    style: TextStyle(
                                        color: theme.colorScheme.onPrimary)),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : null,
          body: screenSize.width > 1200
              ? BasicHomeScreenWidget(
                  title:
                      "Welcome, ${provider.user!.name} ${provider.user!.surname}",
                  body: Container(
                    height: MediaQuery.of(context).size.height * 0.78,
                    child: Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: SingleChildScrollView(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                SemiCircleWidget(
                                  remainingGB: 50,
                                  actualGB: homeProvider.plan!.gb.toDouble(),
                                  screenSize: screenSize,
                                ),
                                _currentPlanWidget(
                                    screenSize, provider, textSize, theme),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 50),
                        SizedBox(
                            width: 2,
                            child: VerticalDivider(
                                color: theme.colorScheme.primary,
                                thickness: 2)),
                        const SizedBox(width: 30),
                        Expanded(
                          flex: 5,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              Column(
                                children: [
                                  SizedBox(height: 10),
                                  BalanceWidget(),
                                ],
                              ),
                              Divider(
                                  thickness: 2,
                                  color: theme.colorScheme.primary),
                              Column(
                                children: [
                                  Align(
                                    alignment: Alignment.centerLeft,
                                    child: Text(
                                      "Fault Map",
                                      style: TextStyle(
                                          fontSize: screenSize.width * 0.014,
                                          fontWeight: FontWeight.w600,
                                          color: theme.colorScheme.primary),
                                    ),
                                  ),
                                  SizedBox(height: 10),
                                  Container(
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                          color: theme.colorScheme.primary,
                                          width: 2.0),
                                      borderRadius: BorderRadius.circular(10.0),
                                    ),
                                    child: SizedBox(
                                      height: screenSize.height * 0.28,
                                      child: ClipRRect(
                                        borderRadius:
                                            BorderRadius.circular(10.0),
                                        child: FaultMap(
                                            damage: coordinatesProvider
                                                .coordinates),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        )
                      ],
                    ),
                  ))
              : BasicHomeScreenWidget(
                  title:
                      "Welcome, ${provider.user!.name} ${provider.user!.surname}",
                  body: Column(
                    children: [
                      const SizedBox(height: 0),
                      SemiCircleWidget(
                        remainingGB: 50,
                        actualGB: homeProvider.plan!.gb.toDouble(),
                        screenSize: screenSize,
                      ),
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _infoCard(
                              "Min",
                              homeProvider.plan!.minutes.toString(),
                              screenSize,
                              screenSize.textSmall,
                              theme),
                          _infoCard("SMS", homeProvider.plan!.sms.toString(),
                              screenSize, screenSize.textSmall, theme),
                          _infoCard("GB", homeProvider.plan!.gb.toString(),
                              screenSize, screenSize.textSmall, theme),
                        ],
                      ),
                      const SizedBox(height: 30),
                      _currentPlanWidget(
                          screenSize, provider, screenSize.textSmall, theme),
                      const SizedBox(height: 30),
                      BalanceWidget(),
                      const SizedBox(height: 30),
                      _serviceStatusMapButton(
                          screenSize, screenSize.textSmall, theme),
                      const SizedBox(height: 30),
                    ],
                  ),
                ),
        );
      },
    );
  }

  Widget _infoCard(String title, String value, ScreenSizeProvider screenSize,
      double? textSize, ThemeData theme) {
    return Container(
      width: screenSize.width < 1200
          ? screenSize.width * 0.22
          : screenSize.width * 0.08,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: theme.colorScheme.onPrimary,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: theme.colorScheme.primary, width: 2),
        boxShadow: const [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 5,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            title,
            style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: textSize ?? screenSize.textSmall),
          ),
          const SizedBox(height: 5),
          Text(
            value,
            style: TextStyle(
                color: theme.colorScheme.primary,
                fontSize: textSize ?? screenSize.textSmall),
          ),
        ],
      ),
    );
  }

  Widget _currentPlanWidget(ScreenSizeProvider screenSize,
      HomeProvider provider, double? textSize, ThemeData theme) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: theme.colorScheme.onPrimary,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: theme.colorScheme.primary, width: 2),
        boxShadow: const [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 5,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
              child: screenSize.width > 1200
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      "Current Plan: ",
                                      style: TextStyle(
                                        fontSize: textSize =
                                            screenSize.width * 0.01,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 5),
                                  Flexible(
                                    child: Text(
                                      provider.plan!.name,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: textSize,
                                        fontWeight: FontWeight.bold,
                                        color: theme.colorScheme.primary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            ElevatedButton.icon(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => UpgradeChoicesWidget(
                                        userPlanId: provider.user!.planId),
                                  ),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: theme.colorScheme.primary,
                                textStyle: TextStyle(
                                    color: theme.colorScheme.onPrimary),
                                padding: const EdgeInsets.symmetric(
                                    vertical: 10, horizontal: 15),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              icon: Icon(Icons.double_arrow,
                                  color: theme.colorScheme.onPrimary),
                              label: Text(
                                "Upgrade",
                                style: TextStyle(
                                  fontSize: textSize,
                                  color: theme.colorScheme.onPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 13),
                        Divider(thickness: 1, color: theme.colorScheme.primary),
                        const SizedBox(height: 18),
                        SizedBox(
                          height: 200,
                          width: screenSize.width * 0.3,
                          child: BarChartWidget(),
                        ),
                      ],
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Current Plan: ",
                              style: TextStyle(
                                fontSize: screenSize.textSmall,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              provider.plan!.name,
                              style: TextStyle(
                                fontSize: screenSize.textSmall,
                                fontWeight: FontWeight.bold,
                                color: theme.colorScheme.primary,
                              ),
                            ),
                          ],
                        ),
                        ElevatedButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => UpgradeChoicesWidget(
                                    userPlanId: provider.user!.planId),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: theme.colorScheme.primary,
                            padding: const EdgeInsets.symmetric(
                                vertical: 10, horizontal: 10),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          icon: Icon(Icons.double_arrow,
                              color: theme.colorScheme.onPrimary),
                          label: Text(
                            "Upgrade",
                            style: TextStyle(
                              fontSize: screenSize.textSmall,
                              color: theme.colorScheme.onPrimary,
                            ),
                          ),
                        ),
                      ],
                    )),
        ],
      ),
    );
  }

  Widget _serviceStatusMapButton(
      ScreenSizeProvider screenSize, double? textSize, ThemeData theme) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
                builder: (context) => FaultMapWidget(
                      isOperator: false,
                    )),
          );
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: theme.colorScheme.primary,
          padding: const EdgeInsets.symmetric(vertical: 15),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        child: Text(
          "Service status map",
          style: TextStyle(
              fontSize: textSize ?? screenSize.textMedium,
              color: theme.colorScheme.onPrimary),
        ),
      ),
    );
  }
}
