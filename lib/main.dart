import 'package:quanlychungcu/Auth/auth_page_optimized.dart';
import 'package:quanlychungcu/firebase_options.dart';
import 'package:quanlychungcu/utils/performance_logger.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

Future<void> main() async {
  // Ensure Flutter is initialized.
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase.
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Initialize performance monitoring.
  PerformanceLogger.initialize();
  // Enable frame monitoring to detect jank.
  PerformanceLogger.startFrameMonitoring();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData(
        useMaterial3: false,
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 10,
          iconTheme: IconThemeData(color: Colors.black),
          titleTextStyle: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.normal,
            fontSize: 19,
          ),
          backgroundColor: Colors.white,
        ),
      ),
      home: const AuthPageOptimized(),
      debugShowCheckedModeBanner: false,
    );
  }
}
