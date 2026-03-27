import 'package:flutter/material.dart';
import 'package:version_2_app_monitoreo_riego/models/plant_state.dart';
import 'package:version_2_app_monitoreo_riego/styles/app_colors.dart';

class StateControlsCard extends StatelessWidget {
  final PlantState state;
  final void Function(String mode) onModeChange;
  final void Function(String pumpCmd) onPumpCommand;

  const StateControlsCard({
    super.key,
    required this.state,
    required this.onModeChange,
    required this.onPumpCommand,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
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
                'Estado de la planta:',
                style: TextStyle(fontSize: 14, color: Colors.black54),
              ),
              Container(
                 padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                 decoration: BoxDecoration(
                    color: _getStateColor(state.estadoPlanta).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(20),
                 ),
                 child: Text(
                   state.estadoPlanta,
                   style: TextStyle(
                     fontWeight: FontWeight.bold,
                     color: _getStateColor(state.estadoPlanta),
                   ),
                 ),
              )
            ],
          ),
          const SizedBox(height: 24),
          const Text(
            'Modo de operación',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildModeButton(
                  title: 'AUTOMÁTICO',
                  isSelected: state.modo == 'AUTO',
                  onTap: () => onModeChange('AUTO'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildModeButton(
                  title: 'MANUAL',
                  isSelected: state.modo == 'MANUAL',
                  onTap: () => onModeChange('MANUAL'),
                ),
              ),
            ],
          ),
          
          AnimatedSize(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            child: state.modo == 'MANUAL' 
                ? Column(
                    children: [
                      const Padding(
                        padding: EdgeInsets.only(top: 24, bottom: 16),
                        child: Divider(color: Colors.black12),
                      ),
                      const Text(
                        'Control manual de bomba',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Center(
                        child: GestureDetector(
                          onTap: () {
                            final isOn = state.bomba == 'ON';
                            onPumpCommand(isOn ? 'OFF' : 'ON');
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            width: 100,
                            height: 100,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                colors: state.bomba == 'ON'
                                    ? [Colors.blue, Colors.blueAccent]
                                    : [Colors.grey.shade300, Colors.grey.shade400],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: state.bomba == 'ON' 
                                      ? Colors.blue.withOpacity(0.4) 
                                      : Colors.black12,
                                  blurRadius: 12,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: Center(
                              child: Icon(
                                Icons.power_settings_new,
                                size: 48,
                                color: state.bomba == 'ON' ? Colors.white : Colors.white70,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                         state.bomba == 'ON' ? 'Bomba Activa' : 'Bomba Apagada',
                         style: TextStyle(
                           color: state.bomba == 'ON' ? Colors.blue : Colors.grey,
                           fontWeight: FontWeight.bold,
                         ),
                      )
                    ],
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  Color _getStateColor(String st) {
    switch (st) {
      case 'Óptima':
        return Colors.green;
      case 'Seca':
        return Colors.orange;
      case 'Muy seca':
        return Colors.redAccent;
      case 'Muy húmeda':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  Widget _buildModeButton({
    required String title,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(20),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  )
                ]
              : [],
        ),
        child: Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: isSelected ? Colors.white : Colors.black54,
            fontSize: 14,
          ),
        ),
      ),
    );
  }
}
