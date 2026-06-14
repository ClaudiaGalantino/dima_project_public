import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dima_project/generic/double_face_tab_widget.dart';
import 'package:dima_project/home/home_provider.dart';
import 'package:dima_project/invoices_area/invoice_list/invoice_provider.dart';
import 'package:dima_project/login/auth_gate.dart';
import 'package:dima_project/operator/map_manager/map_provider.dart';
import 'package:dima_project/recharge/payment_processor.dart';
import 'package:dima_project/operator/user_provider.dart';
import 'package:dima_project/recharge/stripe_checkout_provider.dart';
import 'package:dima_project/upgrade/confirm_upgrade/confirm_upgrade_provider.dart';
import 'package:dima_project/upgrade/upgrade_choices/upgrade_choices_provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'tickets/tickets_list/NewTicket/new_ticket_provider.dart';
import 'tickets/tickets_list/tickets_provider.dart';
import 'operator/task_manager/task_provider.dart';
import 'util/screen_size_provider.dart';
import 'firebase_options.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

/*
ordina per data i ticket
*/
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");

  try {
    print("Firebase initialization...");
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    print("Firebase correctly initialized");
  } catch (e) {
    print("Error during Firebase initialization: $e");
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => InvoiceListProvider()),
        ChangeNotifierProvider(create: (_) => TicketProvider()),
        ChangeNotifierProvider(create: (_) => ScreenSizeProvider()),
        ChangeNotifierProvider(create: (_) => NewTicketProvider()),
        ChangeNotifierProvider(create: (_) => UpgradeChoicesProvider()),
        ChangeNotifierProvider(create: (_) => StripeCheckoutProvider()),
        ChangeNotifierProvider(create: (_) => ConfirmUpgradeProvider()),
        ChangeNotifierProvider(create: (_) => HomeProvider()),
        ChangeNotifierProvider(create: (_) => TaskProvider()),
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(create: (_) => MapProvider()),
      ],
      child: Builder(builder: (context) {
        return MaterialApp(
          title: 'DIMA Project',
          theme: ThemeData(
            colorScheme: ColorScheme.fromSwatch().copyWith(
              primary: const Color(0xFF0F9BB7),
              secondary: Colors.orange,
              tertiary: Colors.black,
              onPrimary: Colors.white,
            ),
          ),
          initialRoute: "/",
          onGenerateRoute: (settings) {
            switch (settings.name) {
              case '/':
                return MaterialPageRoute(
                    builder: (context) => AuthGate(
                          auth: FirebaseAuth.instance,
                          firestore: FirebaseFirestore.instance,
                        ));
              case '/stripesuccess':
                return MaterialPageRoute(
                    builder: (context) => PaymentSuccessScreen());
              case '/stripefailed':
                return MaterialPageRoute(
                    builder: (context) => const Text(
                          "Payment failed",
                          style: TextStyle(color: Colors.red),
                        ));
              default:
                return MaterialPageRoute(
                    builder: (context) => const DoubleFaceTabWidget(
                        bodyForFace1: Center(),
                        bodyForFace2: Center(),
                        face1Title: "face1Title",
                        face2Title: "face2Title"));
            }
          },
        );
      }),
    );
  }
}
