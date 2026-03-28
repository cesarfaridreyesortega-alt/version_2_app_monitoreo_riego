import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:version_2_app_monitoreo_riego/services/database_service.dart';
import 'package:intl/intl.dart';
import 'dart:math';

class HumidityChart extends StatefulWidget {
  const HumidityChart({super.key});

  @override
  State<HumidityChart> createState() => _HumidityChartState();
}

class _HumidityChartState extends State<HumidityChart> {
  List<FlSpot> _spots = [];
  bool _isLoading = true;
  double _minX = 0;
  double _maxX = 1;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() async {
    // Cargar las últimas 24 horas
    final start = DateTime.now().subtract(const Duration(hours: 24));
    final records = await DatabaseService.instance.getReadingsSince(start);

    if (records.isEmpty) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
      return;
    }

    List<FlSpot> spots = [];
    double minTime = double.infinity;
    double maxTime = 0;

    for (var r in records) {
      final time = DateTime.parse(r['timestamp']).millisecondsSinceEpoch.toDouble();
      final val = r['humidity_percent'] as double;
      spots.add(FlSpot(time, val));

      if (time < minTime) minTime = time;
      if (time > maxTime) maxTime = time;
    }

    if (minTime == maxTime) {
       maxTime = minTime + 3600000; // Si solo hay un punto, agregar 1 hr
    }

    if (mounted) {
      setState(() {
        _spots = spots;
        _minX = minTime;
        _maxX = maxTime;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 250,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Comportamiento de Humedad',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                icon: const Icon(Icons.refresh, size: 20, color: Colors.blue),
                onPressed: () {
                  setState(() => _isLoading = true);
                  _loadData();
                },
              )
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: _isLoading 
                ? const Center(child: CircularProgressIndicator())
                : _spots.isEmpty 
                    ? const Center(child: Text('Sin datos registrados aún.', style: TextStyle(color: Colors.grey)))
                    : LineChart(
                        LineChartData(
                          gridData: FlGridData(
                            show: true,
                            drawVerticalLine: false,
                            horizontalInterval: 20,
                            getDrawingHorizontalLine: (value) {
                              return FlLine(
                                color: Colors.grey.withOpacity(0.2),
                                strokeWidth: 1,
                              );
                            },
                          ),
                          titlesData: FlTitlesData(
                            show: true,
                            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                reservedSize: 22,
                                getTitlesWidget: (value, meta) {
                                  // Mostrar la hora
                                  final date = DateTime.fromMillisecondsSinceEpoch(value.toInt());
                                  // Solo mostramos algunas etiquetas (inicio med y fin aprox)
                                  if (value == _minX || value == _maxX) {
                                    return const SizedBox.shrink();
                                  }
                                  return Padding(
                                    padding: const EdgeInsets.only(top: 8.0),
                                    child: Text(
                                      DateFormat('HH:mm').format(date),
                                      style: const TextStyle(color: Colors.grey, fontSize: 10),
                                    ),
                                  );
                                },
                              ),
                            ),
                            leftTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                reservedSize: 40,
                                getTitlesWidget: (value, meta) {
                                  return Text(
                                    '${value.toInt()}%',
                                    style: const TextStyle(color: Colors.grey, fontSize: 10),
                                  );
                                },
                              ),
                            ),
                          ),
                          borderData: FlBorderData(show: false),
                          minX: _minX,
                          maxX: _maxX,
                          minY: 0,
                          maxY: 100,
                          lineBarsData: [
                            LineChartBarData(
                              spots: _spots,
                              isCurved: true,
                              color: Colors.blue,
                              barWidth: 3,
                              isStrokeCapRound: true,
                              dotData: const FlDotData(show: false),
                              belowBarData: BarAreaData(
                                show: true,
                                color: Colors.blue.withOpacity(0.1),
                              ),
                            ),
                          ],
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}
