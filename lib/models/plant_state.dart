class PlantState {
  final String humedadAdc; 
  final String litrosStr;  
  final String modo;       
  final String bomba;       

  const PlantState({
    this.humedadAdc = '-',
    this.litrosStr = '-',
    this.modo = 'AUTO',
    this.bomba = 'OFF',
  });

  PlantState copyWith({
    String? humedadAdc,
    String? litrosStr,
    String? modo,
    String? bomba,
  }) {
    return PlantState(
      humedadAdc: humedadAdc ?? this.humedadAdc,
      litrosStr: litrosStr ?? this.litrosStr,
      modo: modo ?? this.modo,
      bomba: bomba ?? this.bomba,
    );
  }

  // ---------- CÁLCULO HUMEDAD ----------
  double get humedadPorcentaje {
    if (humedadAdc == '-' || humedadAdc.isEmpty) return 0;
    final adc = int.tryParse(humedadAdc) ?? 0;
    final adcClamped = adc.clamp(0, 4095);
    // sensor seco ~4095 => poca humedad
    final normalizado = 1.0 - (adcClamped / 4095.0);
    return (normalizado.clamp(0.0, 1.0) * 100);
  }

  // ---------- CÁLCULO AGUA ----------
  double get aguaPorcentaje {
    if (litrosStr == '-' || litrosStr.isEmpty) return 0;
    final litros = double.tryParse(litrosStr.replaceAll(',', '.')) ?? 0;
    const maxLitros = 4.0; 
    final normalizado = (litros / maxLitros).clamp(0.0, 1.0);
    return normalizado * 100;
  }

  // ---------- ESTADO DE LA PLANTA ----------
  String get estadoPlanta {
    final p = humedadPorcentaje;
    if (p == 0) return 'Sin datos';
    if (p < 20) return 'Muy seca';
    if (p < 40) return 'Seca';
    if (p < 70) return 'Óptima';
    return 'Muy húmeda';
  }
}
