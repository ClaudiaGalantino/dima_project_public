import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dima_project/invoices_area/invoice_list/invoice_list_widget.dart';
import 'package:dima_project/tickets/tickets_list/help_tickets_widget.dart'; // Ensure this path is correct
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:sidebarx/sidebarx.dart';
import 'package:provider/provider.dart';
import 'package:dima_project/util/screen_size_provider.dart';
import 'package:dima_project/home/home_widget.dart';
import '../login/auth_gate.dart';

class MainScreenWidget extends StatefulWidget {
  final bool inverseColor;
  final FirebaseAuth auth;
  final FirebaseFirestore firestore;

  MainScreenWidget({
    Key? key,
    required this.inverseColor,
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  })  : this.auth = auth ?? FirebaseAuth.instance,
        this.firestore = firestore ?? FirebaseFirestore.instance,
        super(key: key);

  @override
  _MainScreenWidgetState createState() => _MainScreenWidgetState();
}

class _MainScreenWidgetState extends State<MainScreenWidget> {
  final SidebarXController _sidebarController =
      SidebarXController(selectedIndex: 0, extended: true);
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();

  bool inverseColor = false;

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Logout Confirmation"),
        content: Text("Are you sure you want to logout?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text("Cancel"),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _logout();
            },
            child: Text("Exit"),
          ),
        ],
      ),
    );
  }

  Future<void> _logout() async {
    await widget.auth.signOut();

    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
          builder: (context) => AuthGate(
                auth: widget.auth,
                firestore: widget.firestore,
              )),
    );
  }

  void _onTabTapped(int index) {
    if (index == 3) {
      _showLogoutDialog();
      return;
    }

    setState(() {
      inverseColor = index == 1 ? true : widget.inverseColor;
    });

    // Usa il navigator interno per cambiare schermata senza perdere la sidebar
    _navigatorKey.currentState?.pushReplacementNamed(_getRouteName(index));

    _sidebarController.selectIndex(index);
  }

  String _getRouteName(int index) {
    switch (index) {
      case 0:
        return '/home';
      case 1:
        return '/invoice';
      case 2:
        return '/help';
      default:
        return '/home';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final screenSizeProvider = Provider.of<ScreenSizeProvider>(context);
    screenSizeProvider.updateSize(context, MediaQuery.of(context));
    final bool isDesktop = screenSizeProvider.screenType == ScreenType.desktop;
    final Color primary = theme.colorScheme.primary;
    final Color secondary = theme.colorScheme.onPrimary;

    return Scaffold(
      key: _scaffoldKey,
      body: LayoutBuilder(
        builder: (context, constraints) {
          double sidePadding = constraints.maxWidth > 1200 ? 20.0 : 0.0;

          return Row(
            children: [
              if (isDesktop)
                SidebarX(
                  controller: _sidebarController,
                  theme: SidebarXTheme(
                    decoration: BoxDecoration(color: primary),
                    hoverColor: secondary,
                    textStyle: TextStyle(color: secondary),
                    hoverTextStyle: TextStyle(color: secondary),
                    selectedTextStyle: TextStyle(color: secondary),
                    iconTheme: IconThemeData(color: secondary, size: 40),
                    selectedItemDecoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: theme.colorScheme.primary),
                        color: theme.colorScheme.secondary),
                    selectedIconTheme:
                        IconThemeData(color: secondary, size: 40),
                  ),
                  extendedTheme: SidebarXTheme(
                    width: screenSizeProvider.width * 0.25,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.only(
                          topRight: Radius.circular(20),
                          bottomRight: Radius.circular(20)),
                      color: primary,
                      border: Border(
                          right: BorderSide(color: secondary, width: 10)),
                    ),
                  ),
                  headerBuilder: (context, extended) {
                    return SizedBox(
                      height: 250,
                      child: Padding(
                        padding: const EdgeInsets.all(5.0),
                        child: Image.asset('assets/logo.png'),
                      ),
                    );
                  },
                  items: [
                    SidebarXItem(
                        icon: Icons.home,
                        label: '  Home',
                        onTap: () => _onTabTapped(0)),
                    SidebarXItem(
                        icon: Icons.edit_document,
                        label: '  Invoice',
                        onTap: () => _onTabTapped(1)),
                    SidebarXItem(
                        icon: Icons.help,
                        label: '  Help',
                        onTap: () => _onTabTapped(2)),
                    SidebarXItem(
                        icon: Icons.logout,
                        label: '  Logout',
                        onTap: () => _onTabTapped(3)),
                  ],
                ),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: sidePadding),
                  child: Navigator(
                    key: _navigatorKey,
                    initialRoute: '/home',
                    onGenerateRoute: (settings) {
                      switch (settings.name) {
                        case '/home':
                          return MaterialPageRoute(
                              builder: (_) => HomeWidget());
                        case '/invoice':
                          return MaterialPageRoute(
                              builder: (_) => InvoiceListWidget());
                        case '/help':
                          return MaterialPageRoute(
                              builder: (_) => HelpTicketWidget());
                        default:
                          return MaterialPageRoute(
                              builder: (_) => HomeWidget());
                      }
                    },
                  ),
                ),
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: isDesktop
          ? null
          : BottomNavigationBar(
              currentIndex: _sidebarController.selectedIndex,
              onTap: _onTabTapped,
              selectedItemColor: primary,
              unselectedItemColor: primary.withAlpha(178),
              backgroundColor: secondary,
              type: BottomNavigationBarType.fixed,
              items: const [
                BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
                BottomNavigationBarItem(
                    icon: Icon(Icons.edit_document), label: 'Invoice'),
                BottomNavigationBarItem(icon: Icon(Icons.help), label: 'Help'),
                BottomNavigationBarItem(
                    icon: Icon(Icons.logout), label: 'Logout'),
              ],
            ),
    );
  }
}
