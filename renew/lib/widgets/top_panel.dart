import 'package:flutter/material.dart';
import '../widgets/lap_timer.dart';
import '../widgets/lap_progress.dart';
import '../widgets/voltage_indicator.dart';

class TopPanel extends StatelessWidget {
  final Duration timeRemaining;
  final int completedLaps;
  final double voltage;
  final bool isPortrait;

  // 🔥 NEW
  final bool raceStarted;
  final VoidCallback onStart;
  final VoidCallback onPause;
  final VoidCallback onReset;

  const TopPanel({
    super.key,
    required this.timeRemaining,
    required this.completedLaps,
    required this.voltage,
    required this.isPortrait,
    required this.raceStarted,
    required this.onStart,
    required this.onPause,
    required this.onReset,
  });
  

  @override
  Widget build(BuildContext context) {
    final double panelHeight = isPortrait
        ? MediaQuery.of(context).size.height * 0.12
        : MediaQuery.of(context).size.height * 0.18;

    return Container(
      height: panelHeight,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      color: Colors.white.withOpacity(0.95),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // ------------------ TEAM LOGO ------------------
          SizedBox(
            width: isPortrait ? 70 : 100,
            child: Image.asset(
              "assets/images/team_logo.png",
              fit: BoxFit.contain,
            ),
          ),

          // ------------------ TIMER + CONTROLS ------------------
          Expanded(
            flex: 2,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: LapTimerWidget(
                timeRemaining: timeRemaining,
                raceStarted: raceStarted,
                onStart: onStart,
                onPause: onPause,
                onReset: onReset,
              ),
            ),
          ),

          // ------------------ LAP COUNTER ------------------
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: LapCounter(completedLaps: completedLaps),
            ),
          ),

          // ------------------ VOLTAGE ------------------
          SizedBox(
            width: isPortrait ? 70 : 90,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: VoltageIndicatorWidget(
                voltage: voltage,
                showStateOnly: true,
                title: "VOLTAGE",
              ),
            ),
          ),
        ],
      ),
    );
  }
}
