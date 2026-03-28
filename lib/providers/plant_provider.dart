import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/widgets.dart';
import 'package:version_2_app_monitoreo_riego/services/mqtt_service.dart';
import 'package:version_2_app_monitoreo_riego/models/plant_state.dart';
import 'package:version_2_app_monitoreo_riego/services/notification_service.dart';
import 'package:version_2_app_monitoreo_riego/services/database_service.dart';

// Proveedor global para MqttService
final mqttServiceProvider = Provider<MqttService>((ref) {
  final service = MqttService(
    broker: 'broker.emqx.io',
    port: 1883,
    clientId: 'plant_app_cesar_v2_${DateTime.now().millisecondsSinceEpoch}', // Evitar colisiones clientId
  );

  // Intentamos conectar al levantar el provider
  service.connect();

  ref.onDispose(() {
    service.disconnect();
  });

  return service;
});

// Proveedor de estado de conexión MQTT
class MqttConnectionNotifier extends Notifier<bool> {
  @override
  bool build() => false;
  void setConnected(bool isConnected) => state = isConnected;
}

final mqttConnectionProvider = NotifierProvider<MqttConnectionNotifier, bool>(() {
  return MqttConnectionNotifier();
});

// Notifier principal para el estado de la planta
class PlantStateNotifier extends Notifier<PlantState> with WidgetsBindingObserver {
  // Variables para cooldown de notificaciones
  DateTime? _lastHumidityWarning;
  DateTime? _lastWaterWarning;
  DateTime? _lastDbSave;
  final Duration _cooldownDuration = const Duration(minutes: 30);

  @override
  PlantState build() {
    WidgetsBinding.instance.addObserver(this);
    ref.onDispose(() {
      WidgetsBinding.instance.removeObserver(this);
    });

    // Cuando el build se ejecuta, configuramos listeners asíncronamente
    Future.microtask(() => _initMqttListeners());
    return const PlantState();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState appState) {
    if (appState == AppLifecycleState.resumed) {
      final mqttService = ref.read(mqttServiceProvider);
      // Solo reconectamos si está desconectado
      if (!mqttService.isConnected) {
        mqttService.connect();
      }
    }
  }

  void _initMqttListeners() {
    final mqttService = ref.read(mqttServiceProvider);

    mqttService.onConnectionChanged = (connected) {
      ref.read(mqttConnectionProvider.notifier).setConnected(connected);
    };

    mqttService.onMessage = (topic, payload) {
      if (topic == 'plant/cesar/1/telemetry/soil') {
        state = state.copyWith(humedadAdc: payload);
        _checkHumidityLimits();
        _saveToDb();
      } else if (topic == 'plant/cesar/1/telemetry/tank_liters') {
        state = state.copyWith(litrosStr: payload);
        _checkWaterLimits();
      } else if (topic == 'plant/cesar/1/state/pump') {
        final bombaStr = payload == 'ON' ? 'ON' : 'OFF';
        
        // Evitar que sature el celular de notificaciones cada 3 segundos validando si realmente cambió
        if (state.bomba != bombaStr) {
          if (bombaStr == 'ON') {
             NotificationService().showWarningNotification(
              id: 3, 
              title: 'Riego Activado 💧', 
              body: 'La bomba de agua se ha encendido.'
            );
          } else {
             NotificationService().showWarningNotification(
              id: 4, 
              title: 'Riego Desactivado 🛑', 
              body: 'La bomba de agua se ha detenido.'
            );
          }
        }
        
        state = state.copyWith(bomba: bombaStr);
      }
    };
  }

  void _checkHumidityLimits() {
    final humidity = state.humedadPorcentaje;
    if (humidity > 0 && humidity < 20.0) {
      final now = DateTime.now();
      if (_lastHumidityWarning == null || now.difference(_lastHumidityWarning!) > _cooldownDuration) {
        _lastHumidityWarning = now;
        NotificationService().showWarningNotification(
          id: 1,
          title: 'Humedad Crítica! 🏜️',
          body: 'La humedad de tu planta está por debajo del 20%.',
        );
      }
    }
  }

  void _checkWaterLimits() {
    final water = state.aguaPorcentaje;
    if (water > 0 && water < 15.0) {
       final now = DateTime.now();
      if (_lastWaterWarning == null || now.difference(_lastWaterWarning!) > _cooldownDuration) {
        _lastWaterWarning = now;
        NotificationService().showWarningNotification(
          id: 2,
          title: 'Depósito de Agua Bajo ⚠️',
          body: 'Queda menos del 15% de agua en el contenedor. Rellénalo pronto.',
        );
      }
    }
  }

  void _saveToDb() {
    final now = DateTime.now();
    // Guardar registro histórico cada 5 minutos para la gráfica
    if (_lastDbSave == null || now.difference(_lastDbSave!).inMinutes >= 5) {
      _lastDbSave = now;
      final adc = int.tryParse(state.humedadAdc) ?? 0;
      DatabaseService.instance.insertReading(adc, state.humedadPorcentaje);
    }
  }

  void changeMode(String modo) {
    ref.read(mqttServiceProvider).publish('plant/cesar/1/cmd/mode', modo);
    state = state.copyWith(modo: modo);
  }

  void commandPump(String pumpCmd) {
    ref.read(mqttServiceProvider).publish('plant/cesar/1/cmd/pump', pumpCmd);
    state = state.copyWith(bomba: pumpCmd);
  }
}

final plantStateProvider = NotifierProvider<PlantStateNotifier, PlantState>(() {
  return PlantStateNotifier();
});
