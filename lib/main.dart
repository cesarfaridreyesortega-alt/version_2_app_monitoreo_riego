import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:version_2_app_monitoreo_riego/screens/home_screen.dart';
import 'package:version_2_app_monitoreo_riego/services/notification_service.dart';
import 'package:flutter/foundation.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    await NotificationService().init();
  } catch (e) {
    if (kDebugMode) {
      print('Error inicializando notificaciones: $e');
    }
  }

  runApp(
    const ProviderScope(
      child: AppRiego(),
    ),
  );
}

class AppRiego extends StatelessWidget {
  const AppRiego({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: HomeScreen(),
    );
  }
}