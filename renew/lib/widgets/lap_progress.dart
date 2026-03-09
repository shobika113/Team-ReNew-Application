import 'package:flutter/material.dart';

class LapCounter extends StatelessWidget {
  final int completedLaps; // 0–4

  const LapCounter({super.key, required this.completedLaps});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          "LAPS",
          style: const TextStyle(fontSize: 12, color: Colors.black54),
        ),
        const SizedBox(height: 4),

        // The 4 Lap Boxes
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(4, (i) {
            bool filled = i < completedLaps;
            return Container(
              width: 14,
              height: 14,
              margin: EdgeInsets.symmetric(horizontal: 3),
              decoration: BoxDecoration(
                color: filled ? Colors.blue[900] : Colors.white,
                border: Border.all(color: Colors.blue.shade900),
                borderRadius: BorderRadius.circular(3),
              ),
            );
          }),
        ),
      ],
    );
  }
}
