import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/foundation.dart';
import 'dart:ui';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();

  factory NotificationService() {
    return _instance;
  }

  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  Future<void> init() async {
    // Si corre en la Web (Chrome/Edge), evitar inicializar las notificaciones 
    // locales, ya que este paquete y versión tienen stubs que crashean al compilar la web.
    if (kIsWeb) {
      _initialized = true;
      return;
    }

    if (_initialized) return;

    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings initializationSettingsIOS =
        DarwinInitializationSettings(
      requestSoundPermission: true,
      requestBadgePermission: true,
      requestAlertPermission: true,
    );

    const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsIOS,
    );

    // Usamos `dynamic` para saltar las inconsistencias estáticas de la API
    // entre las plataformas web y móvil y diferentes versiones del plugin.
    dynamic plugin = _flutterLocalNotificationsPlugin;

    // Solicitar permisos explícitamente en Android 13+
    final AndroidFlutterLocalNotificationsPlugin? androidImplementation =
        _flutterLocalNotificationsPlugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    await androidImplementation?.requestNotificationsPermission();

    await plugin.initialize(
      initializationSettings,
    );

    _initialized = true;
  }

  Future<void> showWarningNotification({
    required int id,
    required String title,
    required String body,
  }) async {
    if (kIsWeb) return;
    if (!_initialized) return;

    const AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
      'plant_warnings_channel',
      'Alertas de la Planta',
      channelDescription: 'Notificaciones sobre estados críticos de la planta o riego',
      importance: Importance.max,
      priority: Priority.high,
      ticker: 'ticker',
      color: Color(0xFF4CAF50), // Green color hint
    );

    const DarwinNotificationDetails iOSPlatformChannelSpecifics =
        DarwinNotificationDetails();

    const NotificationDetails platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
      iOS: iOSPlatformChannelSpecifics,
    );

    dynamic plugin = _flutterLocalNotificationsPlugin;
    
    // API posicional nativa
    await plugin.show(
      id,
      title,
      body,
      platformChannelSpecifics,
    );
  }
}
