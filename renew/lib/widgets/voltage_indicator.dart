import 'package:flutter/material.dart';
import '../theme/renew_style.dart';


class VoltageIndicatorWidget extends StatelessWidget {
  final double voltage;
  final String title;
  final bool showStateOnly; // for top panel ON/OFF icon mode

  const VoltageIndicatorWidget({
    super.key,
    required this.voltage,
    required this.title,
    this.showStateOnly = false,
  });

  @override
  Widget build(BuildContext context) {
    bool isOn = true; // Always on for fuel cell state

    // -------------------------------
    // MODE 1: ONLY SHOW ON / OFF ICON
    // -------------------------------
    if (showStateOnly) {
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 14,
            height: 14,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.green,
              border: Border.all(
                color: Colors.green,
                width: 2,
              ),
              boxShadow: isOn
                  ? [
                      BoxShadow(
                        color: Colors.green.withOpacity(0.6),
                        blurRadius: 8,
                        spreadRadius: 1,
                      )
                    ]
                  : [],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            isOn ? "FC ON" : "FC OFF",
            style: TextStyle(
              color: isOn ? Colors.green : Colors.red,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      );
    }

    // -------------------------------
    // MODE 2: TITLE + VOLTAGE VALUE ONLY
    // -------------------------------
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 4),
      color: Colors.transparent,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // title
          Text(
            title.toUpperCase(),
            style: RenewStyle.label.copyWith(fontSize: 13),
          ),

          const SizedBox(height: 2),

          // voltage value
          Text(
            voltage.toStringAsFixed(1),
            style: RenewStyle.valueLarge.copyWith(fontSize: 26),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
