import 'package:fieldforce_offline_first_app/core/utils/app_theme.dart';
import 'package:fieldforce_offline_first_app/data/models/queue_model.dart';
import 'package:fieldforce_offline_first_app/data/models/task_model.dart';
import 'package:fieldforce_offline_first_app/firebase_options.dart';
import 'package:fieldforce_offline_first_app/presentation/controllers/auth_controller.dart';
import 'package:fieldforce_offline_first_app/presentation/controllers/theme_controller.dart';
import 'package:fieldforce_offline_first_app/presentation/screens/home_screen.dart';
import 'package:fieldforce_offline_first_app/presentation/screens/login_screen.dart';
import 'package:fieldforce_offline_first_app/presentation/screens/signup_screen.dart';
import 'package:fieldforce_offline_first_app/sync/services/auth_service.dart';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive_flutter/adapters.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive
  await Hive.initFlutter();

  // Register adapters BEFORE opening any boxes
  Hive.registerAdapter(TaskAdapter());
  Hive.registerAdapter(QueueItemAdapter());

  // Initialize Firebase
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  MyApp({super.key});

  final _themeController = Get.put(ThemeController());
  
  @override
  Widget build(BuildContext context) {
    // Initialize services
    Get.put(AuthService());
    Get.put(AuthController());
    
    return Obx(
      () => GetMaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'FieldForce Pro',
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: _themeController.themeMode.value,
        initialRoute: '/splash',
        getPages: [
          GetPage(name: '/splash', page: () => const SplashScreen()),
          GetPage(name: '/login', page: () => LoginScreen()),
          GetPage(name: '/signup', page: () => SignUpScreen()),
          GetPage(name: '/home', page: () => HomeScreen()),
        ],
      ),
    );
  }
}

// Add a Splash Screen to handle initial routing
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();
    
    // Check authentication state and redirect
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (authController.isLoggedIn()) {
        Get.offAllNamed('/home');
      } else {
        Get.offAllNamed('/login');
      }
    });
    
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppTheme.primaryColor,
              AppTheme.primaryColor.withOpacity(0.8),
            ],
          ),
        ),
        child: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.task_alt,
                size: 80,
                color: Colors.white,
              ),
              SizedBox(height: 24),
              CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
              SizedBox(height: 16),
              Text(
                'Loading...',
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),
            ],
          ),
        ),
      ),
    );
  }
}