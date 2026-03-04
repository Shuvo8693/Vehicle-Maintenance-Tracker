import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import 'apps/controller/vehicle_controller.dart';
import 'apps/service/reminder_service.dart';
import 'apps/views/splash.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ReminderService().init();
  tz.initializeTimeZones();
  tz.setLocalLocation(tz.getLocation('Asia/Dhaka')); // change if needed// initialize local notifications
  runApp(const MyApp());
}

/// MAIN APP
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    Get.put(VehicleController()); // register controller globally

    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Maintenance Tracker',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF050816),
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      home: const SplashPage(),
    );
  }
}


















