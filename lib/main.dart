import 'package:flutter/material.dart';
import 'utils/constants.dart';
import 'components/app_theme.dart';
import 'pages/splash_page.dart';
import 'pages/login_page.dart';
import 'pages/home_page.dart';
import 'pages/admin_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // No need to reset users when app lifecycle changes
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppStrings.appName,
      theme: AppTheme.lightTheme,
      initialRoute: '/',
      onGenerateRoute: (settings) {
        if (settings.name == '/') {
          return MaterialPageRoute(builder: (context) => const SplashPage());
        }
        if (settings.name == '/login') {
          // Truyền arguments cho LoginPage nếu có
          return MaterialPageRoute(
            builder: (context) => LoginPage(),
            settings: settings, // Đảm bảo arguments được truyền vào LoginPage
          );
        }
        if (settings.name == '/home') {
          final email = settings.arguments as String;
          return MaterialPageRoute(
            builder: (context) => HomePage(email: email),
          );
        }
        if (settings.name == '/admin') {
          final email = settings.arguments as String;
          return MaterialPageRoute(
            builder: (context) => AdminPage(email: email),
          );
        }
        return null;
      },
      debugShowCheckedModeBanner: false,
    );
  }
}