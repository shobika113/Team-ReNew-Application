import 'package:flutter/material.dart';
import '../theme/renew_style.dart';

class LapTimerWidget extends StatelessWidget {
  final Duration timeRemaining;
  final bool raceStarted;
  final VoidCallback onStart;
  final VoidCallback onPause;
  final VoidCallback onReset;

  const LapTimerWidget({
    super.key,
    required this.timeRemaining,
    required this.raceStarted,
    required this.onStart,
    required this.onPause,
    required this.onReset,
  });

  @override
  Widget build(BuildContext context) {
    String mm = timeRemaining.inMinutes.toString().padLeft(2, "0");
    String ss =
        (timeRemaining.inSeconds % 60).toString().padLeft(2, "0");

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text("TIME LEFT",
            style: RenewStyle.label.copyWith(fontSize: 12)),
        const SizedBox(height: 4),
        Text(
          "$mm:$ss",
          style: RenewStyle.valueLarge.copyWith(fontSize: 22),
        ),
        const SizedBox(height: 8),

        // ---------------- BUTTONS ----------------
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              icon: Icon(
                raceStarted ? Icons.pause : Icons.play_arrow,
                color: Colors.green,
              ),
              onPressed: raceStarted ? onPause : onStart,
            ),
            const SizedBox(width: 8),
            IconButton(
              icon: const Icon(Icons.restart_alt, color: Colors.red),
              onPressed: onReset,
            ),
          ],
        ),
      ],
    );
  }
}
