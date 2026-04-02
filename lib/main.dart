import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_core/firebase_core.dart';
import 'theme/app_theme.dart';
import 'screens/home/home_screen.dart';
import 'controllers/task_controller.dart';
import 'controllers/auth_controller.dart';
import 'data/sync/sync_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Try to initialize Firebase, if it fails gracefully fallback strictly to offline
  try {
    await Firebase.initializeApp();
    Get.put(SyncService());
    Get.put(AuthController());
  } catch (e) {
    print('Firebase initialization failed (Offline mode activated): \$e');
  }

  Get.put(TaskController());

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Task Planner',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system, // Let device switch automatically
      home: const HomeScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
