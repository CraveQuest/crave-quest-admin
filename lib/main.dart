import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'firebase_options.dart';
import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/orders_screen.dart';
import 'screens/order_detail_screen.dart';
import 'screens/store_control_screen.dart';
import 'screens/analytics_screen.dart';
import 'utils/colors.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const CraveQuestAdminApp());
}

class CraveQuestAdminApp extends StatelessWidget {
  const CraveQuestAdminApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Crave Quest Admin',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: creamColor,
      ),
      home: const SplashScreen(),
      routes: {
        '/login': (context) =>
        const LoginScreen(),
        '/dashboard': (context) =>
        const DashboardScreen(),
        '/orders': (context) =>
        const OrdersScreen(),
        '/store': (context) =>
        const StoreControlScreen(),
        '/analytics': (context) =>
        const AnalyticsScreen(),
      },
    );
  }
}