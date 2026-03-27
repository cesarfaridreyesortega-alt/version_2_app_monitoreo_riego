import 'package:flutter/material.dart';
import 'package:version_2_app_monitoreo_riego/styles/app_text_styles.dart';

class HumidityIndicator extends StatelessWidget {
  final double percent;
  final String adcValue;

  const HumidityIndicator({
    super.key,
    required this.percent,
    required this.adcValue,
  });

  @override
  Widget build(BuildContext context) {
    final pct = percent.clamp(0.0, 100.0);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.green.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            "Humedad del Suelo",
            style: AppTextStyles.cardTitle,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),

          // CÍRCULO DE HUMEDAD (Animado)
          SizedBox(
            width: 140,
            height: 140,
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: pct / 100),
              duration: const Duration(milliseconds: 1500),
              curve: Curves.easeOutCubic,
              builder: (context, value, child) {
                return Stack(
                  fit: StackFit.expand,
                  children: [
                    CircularProgressIndicator(
                      value: value,
                      strokeWidth: 12,
                      backgroundColor: Colors.grey.shade200,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        _getHumidityColor(value * 100),
                      ),
                      strokeCap: StrokeCap.round,
                    ),
                    Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '${(value * 100).toStringAsFixed(0)}%',
                            style: AppTextStyles.bigValue.copyWith(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: _getHumidityColor(value * 100),
                            ),
                          ),
                          Icon(
                            Icons.water_drop,
                            color: _getHumidityColor(value * 100).withOpacity(0.7),
                            size: 20,
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Valor ADC: $adcValue',
             style: AppTextStyles.label.copyWith(
              color: Colors.grey[700],
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Color _getHumidityColor(double percentage) {
    if (percentage < 20) return Colors.redAccent;
    if (percentage < 40) return Colors.orange;
    if (percentage < 70) return Colors.green;
    return Colors.blue;
  }
}
