import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dima_project/fault_map/fault_map_widget.dart';
import 'package:dima_project/operator/map_manager/map_provider.dart';
import 'package:dima_project/operator/ope_home/to_do_widget.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../user_provider.dart';
import 'package:provider/provider.dart';
import '../../util/screen_size_provider.dart';

class HomeOpWidget extends StatefulWidget {
  FirebaseAuth auth;
  FirebaseFirestore firestore;

  HomeOpWidget({Key? key, FirebaseAuth? auth, FirebaseFirestore? firestore})
      : auth = auth ?? FirebaseAuth.instance,
        firestore = firestore ?? FirebaseFirestore.instance,
        super(key: key);

  @override
  _HomeOpWidgetState createState() => _HomeOpWidgetState();
}

class _HomeOpWidgetState extends State<HomeOpWidget> {
  late UserProvider operatorProvider;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final operator = context.read<UserProvider>().getFirebaseUser();
      if (operator == null) {
        print(
            "No user logged in. But it's an error, it should not see this screen.");
      } else {
        operatorProvider = Provider.of<UserProvider>(context, listen: false);
        operatorProvider.fetchOperator(operator.uid);
      }
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<MapProvider>(context, listen: false).fetchCoordinates();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final screenSize = Provider.of<ScreenSizeProvider>(context);
    final coordinatesProvider = Provider.of<MapProvider>(context);

    return Consumer<UserProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (provider.operator == null) {
          return const Center(
            child: Text('No user found'),
          );
        }

        return Scaffold(
          appBar: AppBar(
            automaticallyImplyLeading: false,
            backgroundColor: theme.colorScheme.onPrimary,
            elevation: 0,
            toolbarHeight: 80,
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
              child: Text(
                "Welcome, ${provider.operator!.name}",
                style: TextStyle(
                  color: theme.colorScheme.onPrimary,
                  fontSize: 18,
                ),
              ),
            ),
          ),
          body: screenSize.width > 1200
              ? Padding(
                  padding: const EdgeInsets.all(30.0),
                  child: SizedBox(
                    height: MediaQuery.of(context).size.height * 0.9,
                    child: Row(
                      children: [
                        Expanded(
                          flex: 4,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Align(
                                alignment: Alignment.topLeft,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 10, horizontal: 20),
                                  decoration: BoxDecoration(
                                    color:
                                        theme.colorScheme.primary.withAlpha(51),
                                    borderRadius: BorderRadius.circular(10.0),
                                  ),
                                  child: Text(
                                    "To do List",
                                    style: TextStyle(
                                        fontSize: screenSize.width * 0.014,
                                        fontWeight: FontWeight.bold,
                                        color: theme.colorScheme.primary),
                                  ),
                                ),
                              ),
                              SizedBox(height: 10),
                              Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(10.0),
                                ),
                                child: SizedBox(
                                  height: screenSize.height * 0.7,
                                  child: ToDoWidget(
                                    screenSize: screenSize,
                                    auth: widget.auth,
                                    firestore: widget.firestore,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 30),
                        SizedBox(
                            width: 2,
                            child: VerticalDivider(
                                color: theme.colorScheme.primary,
                                thickness: 2)),
                        const SizedBox(width: 30),
                        Expanded(
                          flex: 4,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              Column(
                                children: [
                                  Align(
                                    alignment: Alignment.topLeft,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 10, horizontal: 20),
                                      decoration: BoxDecoration(
                                        color: theme.colorScheme.primary
                                            .withAlpha(51),
                                        borderRadius:
                                            BorderRadius.circular(10.0),
                                      ),
                                      child: Text(
                                        "Fault Map",
                                        style: TextStyle(
                                            fontSize: screenSize.width * 0.014,
                                            fontWeight: FontWeight.bold,
                                            color: theme.colorScheme.primary),
                                      ),
                                    ),
                                  ),
                                  SizedBox(height: 10),
                                  Container(
                                      width: screenSize.width * 0.4,
                                      height: screenSize.height * 0.7,
                                      decoration: BoxDecoration(
                                        border: Border.all(
                                            color: theme.colorScheme.primary,
                                            width: 2.0),
                                        borderRadius:
                                            BorderRadius.circular(10.0),
                                        color: theme.colorScheme.primary
                                            .withAlpha(51),
                                      ),
                                      child: ClipRRect(
                                        borderRadius:
                                            BorderRadius.circular(10.0),
                                        child: FaultMap(
                                          damage:
                                              coordinatesProvider.coordinates,
                                        ),
                                      )),
                                ],
                              ),
                            ],
                          ),
                        )
                      ],
                    ),
                  ),
                )
              : Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Align(
                    alignment: Alignment.center,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          vertical: 10, horizontal: 20),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary.withAlpha(51),
                        borderRadius: BorderRadius.circular(10.0),
                      ),
                      child: Text(
                        "To do List",
                        style: TextStyle(
                            fontSize: screenSize.width * 0.040,
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.primary),
                      ),
                    ),
                  ),
                  SizedBox(height: 10),
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10.0),
                    ),
                    child: SizedBox(
                      height: screenSize.height * 0.66,
                      child: ToDoWidget(
                        screenSize: screenSize,
                        auth: widget.auth,
                        firestore: widget.firestore,
                      ),
                    ),
                  ),
                ]),
        );
      },
    );
  }
}
