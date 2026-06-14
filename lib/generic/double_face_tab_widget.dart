import 'package:dima_project/tickets/tickets_list/NewTicket/new_ticket_widget.dart';
import 'package:dima_project/util/screen_size_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class DoubleFaceTabWidget extends StatelessWidget {
  final Widget bodyForFace1;
  final Widget bodyForFace2;
  final String face1Title;
  final String face2Title;
  final bool inverseColor;
  final bool isFloatingButton;

  const DoubleFaceTabWidget({
    super.key,
    required this.bodyForFace1,
    required this.bodyForFace2,
    required this.face1Title,
    required this.face2Title,
    this.inverseColor = false,
    this.isFloatingButton = false,
  });

  @override
  Widget build(BuildContext context) {
    ThemeData theme = Theme.of(context);

    final Color primaryColor = theme.colorScheme.primary;
    final Color secondaryColor = theme.colorScheme.onPrimary;
    final Color textColor = theme.colorScheme.onPrimary;
    final ScreenSizeProvider screenSizeProvider =
        Provider.of<ScreenSizeProvider>(context);

    return ClipRRect(
      borderRadius: screenSizeProvider.width > 1200
          ? BorderRadius.circular(20)
          : BorderRadius.circular(0), // BorderRadius generale
      child: DefaultTabController(
        length: 2,
        child: Scaffold(
          backgroundColor: primaryColor,
          appBar: PreferredSize(
            preferredSize: const Size.fromHeight(100.0),
            child: ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
              child: AppBar(
                foregroundColor: textColor,
                backgroundColor: primaryColor,
                automaticallyImplyLeading: false,
                bottom: PreferredSize(
                  preferredSize: const Size.fromHeight(50.0),
                  child: TabBar(
                    dividerColor: Colors.transparent,
                    labelColor: textColor,
                    unselectedLabelColor: textColor.withAlpha(178),
                    indicatorColor: textColor,
                    tabs: <Widget>[
                      Tab(text: face1Title),
                      Tab(text: face2Title),
                    ],
                  ),
                ),
              ),
            ),
          ),
          body: ClipRRect(
            borderRadius: const BorderRadius.only(
              bottomLeft: Radius.circular(20),
              bottomRight: Radius.circular(20),
            ),
            child: TabBarView(
              children: <Widget>[
                Column(
                  children: [
                    Expanded(
                      child: Card(
                        margin: const EdgeInsets.all(20.0),
                        shape: RoundedRectangleBorder(
                          side: BorderSide(color: secondaryColor, width: 1.0),
                          borderRadius: BorderRadius.circular(10.0),
                        ),
                        child: Center(child: bodyForFace1),
                      ),
                    ),
                    if (isFloatingButton)
                      Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Align(
                          alignment: Alignment.bottomRight,
                          child: FloatingActionButton(
                            foregroundColor: primaryColor,
                            backgroundColor: textColor,
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const NewTicketWidget(),
                                ),
                              );
                            },
                            child: const Icon(Icons.add),
                          ),
                        ),
                      ),
                  ],
                ),
                Card(
                  margin: const EdgeInsets.all(16.0),
                  shape: RoundedRectangleBorder(
                    side: BorderSide(color: secondaryColor, width: 2.0),
                    borderRadius: BorderRadius.circular(10.0),
                  ),
                  child: Center(child: bodyForFace2),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
