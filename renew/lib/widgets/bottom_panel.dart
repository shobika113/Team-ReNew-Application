import 'package:flutter/material.dart';
import '../widgets/speed_gauge.dart';
import '../widgets/voltage_indicator.dart';


class BottomPanel extends StatelessWidget {
  final double speed;
  final bool accelerating;
  final double fuelVoltage;
  final double supercapVoltage;
  final bool isPortrait;
  final VoidCallback startRace;
  final bool raceStarted;
  const BottomPanel({
    super.key,
    required this.speed,
    required this.accelerating,
    required this.fuelVoltage,
    required this.supercapVoltage,
    required this.isPortrait,
    required this.raceStarted,
    required this.startRace,
  });

  @override
  Widget build(BuildContext context) {
    return isPortrait ? _portraitLayout(context) : _landscapeLayout(context);
  }

  // -------------------- PORTRAIT --------------------
  Widget _portraitLayout(BuildContext context) {
    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.18,
      child: Row(
        children: [
          
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: SpeedGaugeWidget(speed: speed, accelerating: accelerating),
            ),
          ),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: VoltageIndicatorWidget(
                voltage: fuelVoltage,
                title: "Acceleration (m/s²)",
              ),
            ),
          ),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: VoltageIndicatorWidget(
                voltage: supercapVoltage,
                title: "Slope (°)",
              ),
            ),
          ),
        ],
      ),
    );
  }

  // -------------------- LANDSCAPE --------------------
  Widget _landscapeLayout(BuildContext context) {
    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.35,
      child: Column(
        children: [
          
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: SpeedGaugeWidget(speed: speed, accelerating: accelerating),
            ),
          ),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: VoltageIndicatorWidget(
                voltage: fuelVoltage,
                title: "Acceleration (m/s²)",
              ),
            ),
          ),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: VoltageIndicatorWidget(
                voltage: supercapVoltage,
                title: "Slope (°)",
              ),
            ),
          ),
        ],
      ),
    );
  }
}
