import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:version_2_app_monitoreo_riego/screens/home_screen.dart';
import 'package:version_2_app_monitoreo_riego/services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService().init();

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