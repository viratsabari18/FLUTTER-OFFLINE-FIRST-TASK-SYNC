import 'package:fieldforce_offline_first_app/core/utils/app_theme.dart';
import 'package:fieldforce_offline_first_app/data/models/queue_model.dart';
import 'package:fieldforce_offline_first_app/data/models/task_model.dart';
import 'package:fieldforce_offline_first_app/firebase_options.dart';
import 'package:fieldforce_offline_first_app/presentation/controllers/theme_controller.dart';
import 'package:fieldforce_offline_first_app/presentation/screens/home_screen.dart';
import 'package:fieldforce_offline_first_app/sync/services/sync_manager.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:hive_flutter/adapters.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();

  Hive.registerAdapter(TaskAdapter());
  await Hive.openBox<Task>('tasks');

  Hive.registerAdapter(QueueItemAdapter());
  await Hive.openBox<QueueItem>('queueBox');


  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  final syncManager = SyncManager();
  syncManager.start();

  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  MyApp({super.key});

  final _themeController = Get.put(ThemeController());

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => GetMaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'FieldForce Pro',

        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: _themeController.themeMode.value,

        home: HomeScreen(),
      ),
    );
  }
}
