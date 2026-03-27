import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';

class MqttService {
  final String broker;
  final int port;
  final String clientId;

  MqttServerClient? _client;

  bool isConnected = false;

  /// Se llama cuando cambia el estado de conexión.
  Function(bool connected)? onConnectionChanged;

  /// Se llama cuando llega un mensaje (topic, payload).
  Function(String topic, String payload)? onMessage;

  MqttService({
    required this.broker,
    required this.port,
    required this.clientId,
  });

  Future<void> connect() async {
    final client = MqttServerClient(broker, clientId);
    _client = client;
    client.port = port;
    client.keepAlivePeriod = 30;
    client.logging(on: true); 

    client.onConnected = () {
      isConnected = true;
      onConnectionChanged?.call(true);

      // Suscribirse a todos los topics de telemetría y estado
      client.subscribe('plant/cesar/1/telemetry/#', MqttQos.atLeastOnce);
      client.subscribe('plant/cesar/1/state/#', MqttQos.atLeastOnce);
    };

    client.onDisconnected = () {
      isConnected = false;
      onConnectionChanged?.call(false);
    };

    final connMess = MqttConnectMessage()
        .withClientIdentifier(clientId)
        .startClean();
    client.connectionMessage = connMess;

    try {
      print('🔌 Conectando a MQTT $broker:$port con clientId $clientId');
      await client.connect();
      print('✅ Conectado a MQTT');
    } catch (e) {
      print('❌ Error conectando a MQTT: $e');
      client.disconnect();
      isConnected = false;
      onConnectionChanged?.call(false);
      return;
    }

    client.updates?.listen((events) {
      final rec = events.first;
      final msg = rec.payload as MqttPublishMessage;
      final payload =
          MqttPublishPayload.bytesToStringAsString(msg.payload.message);
      final topic = rec.topic;

      print('📩 MQTT <$topic> = $payload');
      onMessage?.call(topic, payload);
    });
  }

  void publish(String topic, String message) {
    final client = _client;
    if (client == null || !isConnected) return;

    final builder = MqttClientPayloadBuilder()..addString(message);
    client.publishMessage(topic, MqttQos.atLeastOnce, builder.payload!);
  }

  void disconnect() {
    final client = _client;
    if (client != null &&
        client.connectionStatus?.state ==
            MqttConnectionState.connected) {
      client.disconnect();
    }
  }
}
