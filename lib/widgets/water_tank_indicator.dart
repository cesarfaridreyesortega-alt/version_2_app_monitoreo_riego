import 'dart:math';
import 'package:flutter/material.dart';
import 'package:version_2_app_monitoreo_riego/styles/app_text_styles.dart';
import 'package:version_2_app_monitoreo_riego/styles/app_colors.dart';

class WaterTankIndicator extends StatefulWidget {
  final double percent;
  final String liters;

  const WaterTankIndicator({
    super.key,
    required this.percent,
    required this.liters,
  });

  @override
  State<WaterTankIndicator> createState() => _WaterTankIndicatorState();
}

class _WaterTankIndicatorState extends State<WaterTankIndicator>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
       vsync: this,
       duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pct = widget.percent.clamp(0.0, 100.0);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            "Nivel del Contenedor",
            style: AppTextStyles.cardTitle,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: 100,
            height: 220,
            child: Stack(
              alignment: Alignment.bottomCenter,
              children: [
                // Tank Outline
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(40),
                    border: Border.all(color: Colors.grey.shade300, width: 4),
                    color: Colors.grey.shade50,
                  ),
                ),
                // Liquid Fill
                ClipRRect(
                  borderRadius: BorderRadius.circular(36), // A bit less than outline
                  child: AnimatedBuilder(
                    animation: _controller,
                    builder: (context, child) {
                      return CustomPaint(
                        painter: LiquidPainter(
                          value: _controller.value,
                          percent: pct,
                          color: AppColors.water,
                        ),
                        size: const Size(100, 220),
                      );
                    },
                  ),
                ),
                // Text Overlay
                Positioned.fill(
                  child: Center(
                    child: TweenAnimationBuilder<double>(
                      tween: Tween<double>(begin: 0, end: pct),
                      duration: const Duration(milliseconds: 1000),
                      builder: (context, value, child) {
                        return Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.7),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '${value.toStringAsFixed(0)}%',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Litros: ${widget.liters}',
            style: AppTextStyles.label.copyWith(
              color: Colors.grey[700],
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class LiquidPainter extends CustomPainter {
  final double value;
  final double percent;
  final Color color;

  LiquidPainter({
    required this.value,
    required this.percent,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (percent == 0) return;

    final paint = Paint()
      ..color = color.withOpacity(0.8)
      ..style = PaintingStyle.fill;

    final paintLight = Paint()
      ..color = color.withOpacity(0.4)
      ..style = PaintingStyle.fill;

    final double fillHeight = size.height * (1 - (percent / 100));

    final path1 = Path();
    final path2 = Path();

    path1.moveTo(0, size.height);
    path1.lineTo(0, fillHeight);

    path2.moveTo(0, size.height);
    path2.lineTo(0, fillHeight);

    // Wave parameters
    const amplitude = 5.0; // Height of the wave
    final frequency = 2.0;

    for (double i = 0; i <= size.width; i++) {
      final double wave1 = sin((i / size.width * frequency * pi * 2) + (value * pi * 2)) * amplitude;
      final double wave2 = sin((i / size.width * frequency * pi * 2) + (value * pi * 2) + pi) * amplitude;

      path1.lineTo(i, fillHeight + wave1);
      path2.lineTo(i, fillHeight + wave2);
    }

    path1.lineTo(size.width, size.height);
    path2.lineTo(size.width, size.height);
    
    path1.close();
    path2.close();

    canvas.drawPath(path2, paintLight);
    canvas.drawPath(path1, paint);
  }

  @override
  bool shouldRepaint(covariant LiquidPainter oldDelegate) {
     return oldDelegate.value != value || oldDelegate.percent != percent;
  }
}
