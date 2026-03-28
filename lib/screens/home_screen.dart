import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:version_2_app_monitoreo_riego/providers/plant_provider.dart';
import 'package:version_2_app_monitoreo_riego/widgets/humidity_indicator.dart';
import 'package:version_2_app_monitoreo_riego/widgets/water_tank_indicator.dart';
import 'package:version_2_app_monitoreo_riego/widgets/state_controls_card.dart';
import 'package:version_2_app_monitoreo_riego/widgets/humidity_chart.dart';
import 'package:version_2_app_monitoreo_riego/services/database_service.dart';
import 'package:version_2_app_monitoreo_riego/services/pdf_service.dart';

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
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () async {
                            final confirm = await showDialog<bool>(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: const Text('Descargar Reporte'),
                                content: const Text('¿Deseas generar y descargar el reporte mensual en PDF?'),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(context, false),
                                    child: const Text('Cancelar', style: TextStyle(color: Colors.grey)),
                                  ),
                                  ElevatedButton(
                                    onPressed: () => Navigator.pop(context, true),
                                    style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                                    child: const Text('Descargar', style: TextStyle(color: Colors.white)),
                                  ),
                                ],
                              ),
                            );

                            if (confirm != true) return;

                            // Buscar últimos 30 días
                            final start = DateTime.now().subtract(const Duration(days: 30));
                            final records = await DatabaseService.instance.getReadingsSince(start);
                            
                            if (records.isEmpty) {
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Aún no hay datos. Espera a que la tarjeta envíe la primera lectura.')),
                                );
                              }
                              return;
                            }
                            await PdfService.generateAndPrintReport(records);
                          },
                          icon: const Icon(Icons.picture_as_pdf, color: Colors.white),
                          label: const Text(
                            'Generar Reporte Mensual',
                            style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.redAccent,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      StateControlsCard(
                        state: state,
                        onModeChange: notifier.changeMode,
                        onPumpCommand: notifier.commandPump,
                      ),
                      const SizedBox(height: 24),
                      const HumidityChart(),
                      const SizedBox(height: 24),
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
