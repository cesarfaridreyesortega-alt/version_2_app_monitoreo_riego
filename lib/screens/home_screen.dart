import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:version_2_app_monitoreo_riego/providers/plant_provider.dart';
import 'package:version_2_app_monitoreo_riego/widgets/humidity_indicator.dart';
import 'package:version_2_app_monitoreo_riego/widgets/water_tank_indicator.dart';
import 'package:version_2_app_monitoreo_riego/widgets/state_controls_card.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(plantStateProvider);
    final isMqttConnected = ref.watch(mqttConnectionProvider);
    final notifier = ref.read(plantStateProvider.notifier);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F7),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // -------- Encabezado ----------
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                   Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Sistema de Riego',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Cuidado Inteligente',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: isMqttConnected ? Colors.green.withOpacity(0.1) : Colors.redAccent.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          isMqttConnected
                              ? Icons.wifi
                              : Icons.wifi_off,
                          color: isMqttConnected
                              ? Colors.green
                              : Colors.redAccent,
                          size: 16,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          isMqttConnected
                              ? 'Conectado'
                              : 'Desconectado',
                          style: TextStyle(
                            color: isMqttConnected
                                ? Colors.green
                                : Colors.redAccent,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // -------- Contenido ----------
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: HumidityIndicator(
                              percent: state.humedadPorcentaje,
                              adcValue: state.humedadAdc,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: WaterTankIndicator(
                              percent: state.aguaPorcentaje,
                              liters: state.litrosStr,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      StateControlsCard(
                        state: state,
                        onModeChange: notifier.changeMode,
                        onPumpCommand: notifier.commandPump,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
